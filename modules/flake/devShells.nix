{ inputs, ... }:
{
  perSystem =
    {
      config,
      lib,
      pkgs,
      /*
        Since this is persystem we use
        the system specific version of
        inputs and self.

        This means inputs'.foo.packages.default
        resolves to inputs.foo.packages.${system}.default
      */
      system,
      inputs',
      self',
      ...
    }:
    {
      # ==============================
      #     Development Shells
      # ==============================

      _module.args.pkgs = import inputs.nixpkgs {

        inherit system;
        config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [ "vault" ];
      };

      devShells = {
        # Default development shell with all required tools
        default = pkgs.mkShell {
          packages =
            (with pkgs; [
              # Code formatting and linting
              alejandra
              nixd
              nil
              bash-language-server
              prettier

              # Shell script tools
              shellcheck
              shfmt

              # General utilities
              nix-update
              git
              ripgrep
              sd
              fd
              pv
              fzf
              bat
              # Clipboard (opencode image paste needs wl-paste in devShell PATH)
              wl-clipboard
              xclip

              # Networking tools
              nmap

              # Cache building requirements
              python3
              python3Packages.wcwidth

              # Secret Management
              vault
            ])
            ++ [
              # Age secret management
              #     inputs'.agenix.packages.default
              # Clan CLI (NEW)
              inputs'.clan-core.packages.clan-cli
              # Colmena CLI pinned to the locked flake input so the CLI
              # and the hive library stay in sync
              inputs'.colmena.packages.colmena
            ];

          shellHook = ''
            echo "👋 Welcome to the nixos-config devShell!"
            export VAULT_ADDR=http://vault.l.thein3rovert.com
            if vault token lookup >/dev/null 2>&1; then
              export GOOGLE_CREDENTIALS="$(vault kv get -field=infra-sa-main secret/gcp/service-account)"
            else
              echo "vault not logged in — run: vault login -method=userpass username=thein3rovert"
            fi
          '';
        };
      };

    };
}
