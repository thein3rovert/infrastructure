{
  config,
  lib,
  ...
}:
let
  if-kestra-enable = lib.mkIf config.nixosSetup.services.kestra.enable;

  imageName = "kestra/kestra:${imageTag}";
  imageTag = "latest";
  port = config.homelab.containerPorts.kestra;
  hostPorts = config.homelab.containerPorts;

  # Kestra volumes
  dataVolume = "/var/lib/kestra/data:/app/storage";
  dockerVolume = "/var/run/podman/podman.sock:/var/run/docker.sock";
  tmpVolume = "/tmp/kestra-wd:/tmp/kestra-wd";
  configVolume = "/var/lib/kestra/config.yaml:/app/config.yaml:ro";

  # Every Kestra component serves /health on 8081. A component that loses
  # Postgres can hang in graceful shutdown with the JVM still alive, and podman
  # keeps showing it as Up (2026-11-09 outage: scheduler hung for 46 days).
  # --restart=on-failure never acts on "unhealthy", so kill the container
  # instead; systemd Restart=always (profiles/systemd/kestra) starts a fresh one.
  #
  # Podman runs the first check the moment the container starts, before the JVM
  # is listening. That check exits 1, its transient systemd unit is marked
  # failed, and nixos switch-to-configuration reports "Activation failed"
  # (exit 4) on every deploy that restarts Kestra. A marker in the
  # container-local /tmp lets only that first failure pass; later failures
  # count as normal.
  healthCheck = [
    "--health-cmd=curl -sf -m 5 http://localhost:8081/health || { [ ! -e /tmp/.hc-first ] && touch /tmp/.hc-first; }"
    "--health-interval=30s"
    "--health-timeout=10s"
    "--health-retries=3"
    "--health-start-period=120s"
    "--health-on-failure=kill"
  ];
in
{
  options.nixosSetup.services.kestra = {
    enable = lib.mkEnableOption "Kestra Workflow Orchestration";
  };

  config = if-kestra-enable {
    virtualisation.oci-containers.containers = {
      kestra-controller = {
        image = imageName;
        ports = [
          "50051:50051"
          "${toString hostPorts.kestra-controller-health}:8081"
        ];
        volumes = [ dataVolume tmpVolume configVolume ];
        user = "root";
        cmd = [ "server" "controller" "--config" "/app/config.yaml" ];
        extraOptions = [
          "--memory=1024m"
          "--memory-swap=1024m"
          "--restart=on-failure"
        ] ++ healthCheck;
      };
      kestra-executor = {
        image = imageName;
        ports = [ "${toString hostPorts.kestra-executor-health}:8081" ];
        volumes = [ dataVolume dockerVolume tmpVolume configVolume ];
        user = "root";
        cmd = [ "server" "executor" "--config" "/app/config.yaml" ];
        extraOptions = [
          "--memory=1024m"
          "--memory-swap=1024m"
          "--restart=on-failure"
        ] ++ healthCheck;
      };
      kestra-scheduler = {
        image = imageName;
        ports = [ "${toString hostPorts.kestra-scheduler-health}:8081" ];
        volumes = [ dataVolume tmpVolume configVolume ];
        user = "root";
        cmd = [ "server" "scheduler" "--config" "/app/config.yaml" ];
        extraOptions = [
          "--memory=1024m"
          "--memory-swap=1024m"
          "--restart=on-failure"
        ] ++ healthCheck;
      };
      kestra-webserver = {
        image = imageName;
        ports = [
          "${toString port}:8080"
          "8081:8081"
        ];
        volumes = [ dataVolume tmpVolume configVolume ];
        user = "root";
        cmd = [ "server" "webserver" "--config" "/app/config.yaml" ];
        extraOptions = [
          "--memory=3072m"
          "--memory-swap=3072m"
          "--restart=on-failure"
        ] ++ healthCheck;
      };
    };
  };
}
