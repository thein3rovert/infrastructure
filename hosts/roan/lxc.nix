{
  lib,
  modulesPath,
  ...
}:
{
  imports = [
    "${toString modulesPath}/virtualisation/proxmox-lxc.nix"
  ];
  boot.loader.grub.enable = lib.mkForce false;
  boot.loader.systemd-boot.enable = lib.mkForce false;

  # No /share/doc on LXCs (man pages stay). python3's doc output fails to
  # build on nixpkgs 2026-12-24 and nothing here needs the HTML docs.
  documentation.doc.enable = false;
}
