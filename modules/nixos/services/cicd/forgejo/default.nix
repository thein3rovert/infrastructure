{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.nixosSetup.services.forgejo = {
    enable = lib.mkEnableOption "Forgejo git forge";

    database = lib.mkOption {
      description = "Database to use either sqlite or postgresql";
      default = "sqlite";
      type = lib.types.str;
    };
  };

  config = lib.mkIf config.nixosSetup.services.forgejo.enable {

    services.forgejo = {
      enable = true;
      database = lib.mkIf (config.nixosSetup.services.forgejo.database == "postgresql") {
        createDatabase = false;
        host = config.homelab.ipAddresses.emily.tailscaleIp;
        # INFO: Create database user in postgresql config
        name = "forgejo";
        passwordFile = config.age.secrets.postgres-forgejo.path;
        type = "postgres";
        user = "forgejo";
      };

      lfs.enable = true;
      package = pkgs.forgejo;

      settings = {
        actions = {
          ARTIFACT_RETENTION_DAYS = 15;
          DEFAULT_ACTIONS_URL = "https://github.com";
          ENABLED = true;
        };

        cron = {
          ENABLED = true;
          RUN_AT_START = false;
        };

        DEFAULT.APP_NAME = "Forĝejo";
        federation.ENABLED = true;
        indexer.REPO_INDEXER_ENABLED = true;

        log = {
          ENABLE_SSH_LOG = true;
          LEVEL = "Debug";
        };

        picture = {
          AVATAR_MAX_FILE_SIZE = 5242880;
          ENABLE_FEDERATED_AVATAR = true;
        };

        repository = {
          DEFAULT_BRANCH = "master";
          ENABLE_PUSH_CREATE_ORG = true;
          ENABLE_PUSH_CREATE_USER = true;
          PREFERRED_LICENSES = "GPL-3.0";
        };

        security.PASSWORD_CHECK_PWN = true;

        server = {
          DOMAIN = config.snippets.thein3rovert.networkMap.forgejo.vHost;
          HTTP_PORT = config.snippets.thein3rovert.networkMap.forgejo.port;
          LANDING_PAGE = "explore";
          LFS_START_SERVER = true;
          ROOT_URL = "https://${config.snippets.thein3rovert.networkMap.forgejo.vHost}/";
          SSH_DOMAIN = config.snippets.thein3rovert.networkMap.forgejo.sshVHost;
          SSH_LISTEN_PORT = config.homelab.servicePorts.ssh-forgejo;
          SSH_PORT = config.homelab.servicePorts.ssh-forgejo;
          START_SSH_SERVER = true;
        };

        # Single-user forge: no self sign-up. With registration open, bots
        # created 6 spam accounts (HML-079). Add users as admin instead
        # (Site Administration or `forgejo admin user create`).
        service.DISABLE_REGISTRATION = true;

        session.COOKIE_SECURE = true;

        # storage = {
        #   STORAGE_TYPE = "minio";
        #   MINIO_ENDPOINT = "s3.us-east-005.backblazeb2.com";
        #   MINIO_BUCKET_LOOKUP = "dns";
        #   MINIO_BUCKET = "aly-forgejo";
        #   MINIO_LOCATION = "us-east-005";
        #   MINIO_USE_SSL = true;
        #   MINIO_CHECKSUM_ALGORITHM = "md5";
        # };

        ui.DEFAULT_THEME = "forgejo-auto";

        "ui.meta" = {
          AUTHOR = "thein3rovert";
          DESCRIPTION = "Self-hosted git forge for projects + toys.";
          KEYWORDS = "git,source code,forge,forĝejo,thein3rovert";
        };
      };
    };

    # Remote Postgres is reached over Tailscale (HML-078). Ordering only after
    # network.target let Forgejo race tailscaled at boot: the pre-start
    # migration's DB ping hung until the start timeout killed it. Order after
    # Tailscale and wait (bounded) for the DB port before migrating.
    systemd.services.forgejo =
      lib.mkIf (config.nixosSetup.services.forgejo.database == "postgresql")
        (
          let
            db = config.services.forgejo.database;
            target = "${db.host}:${toString db.port}";
          in
          {
            wants = [
              "network-online.target"
              "tailscaled.service"
            ];
            after = [
              "network-online.target"
              "tailscaled.service"
            ];
            preStart = lib.mkBefore ''
              for i in $(${pkgs.coreutils}/bin/seq 1 90); do
                if ${pkgs.coreutils}/bin/timeout 2 ${pkgs.bash}/bin/bash -c '</dev/tcp/${db.host}/${toString db.port}' 2>/dev/null; then
                  break
                fi
                if [ "$i" -eq 90 ]; then
                  echo "forgejo: database ${target} still unreachable after 180s" >&2
                  exit 1
                fi
                ${pkgs.coreutils}/bin/sleep 2
              done
            '';
            # Covers the DB wait (<=180s) plus the migration.
            serviceConfig.TimeoutStartSec = "5min";
          }
        );

  };
}
