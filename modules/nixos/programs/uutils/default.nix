{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.nixosSetup.programs.uutils.enable = lib.mkEnableOption "rust uutils coreutils replacement";

  config = lib.mkIf config.nixosSetup.programs.uutils.enable {
    environment.systemPackages = with pkgs; [
      (lib.hiPrio uutils-coreutils-noprefix)
      (lib.hiPrio uutils-diffutils)
      # uutils-findutils dropped: tests fail upstream (nixpkgs 2026-12-24), no cached build.
      # GNU findutils stays in the base system, so find/xargs still work.
    ];
  };
}
