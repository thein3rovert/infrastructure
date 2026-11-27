{ pkgs, ... }:
{
  services.openssh = {
    enable = true;
    settings.PermitRootLogin = "prohibit-password";
  };

  users.users.root.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIObli1unUWlbZaja5VMzTIvPBJOCI/E6vs/qhrVkSHLO"
  ];

  nixpkgs.hostPlatform = "x86_64-linux";
  users.users.thein3rovert = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIObli1unUWlbZaja5VMzTIvPBJOCI/E6vs/qhrVkSHLO thein3rovert"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEIyYYJN/Zy38lnIdx1C1I9kQOtgKQaTt7/bagchFrxN danielolaibi@gmail.com"
    ];
  };

  environment.systemPackages = with pkgs; [
    vim
    htop
    git
  ];

  security.sudo.extraRules = [
    {
      users = [
        "thein3rovert"
        "root"
      ];
      commands = [
        {
          command = "ALL";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];
  security.sudo.wheelNeedsPassword = false;

  nixosSetup = {
    programs = {
      podman.enable = true;
    };
    services = {
      tailscale.enable = true;
      n8n.enable = true;
      # Local postgres backs n8n (secret's DB_HOST=localhost works
      # because the container uses host networking).
      postgresql.enable = true;
    };
  };

  # LXC firewall: loose reverse-path filtering so container traffic
  # over Tailscale isn't dropped. Ports opened by service modules.
  networking.firewall = {
    enable = true;
    checkReversePath = "loose";
    trustedInterfaces = [ "tailscale0" ];
  };

  nix.settings = {
    sandbox = false;
    trusted-users = [
      "root"
      "thein3rovert"
    ];
  };

  programs.zsh.enable = true;
  system.stateVersion = "25.05";
}
