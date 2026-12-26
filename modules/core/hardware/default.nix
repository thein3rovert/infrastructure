{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.coreModules.hardware;
in
{
  options.coreModules.hardware.enable = lib.mkEnableOption "Enable my core hardware modules";

  # Can this config be any variable
  config = lib.mkIf cfg.enable {
    hardware.graphics = {
      # hardware.opengl has been renamed tp hardware.graphic
      enable = true;
      enable32Bit = true;
    };

    # Redistributable firmware covers this host's Realtek Wi-Fi/BT (linux-firmware).
    # enableAllFirmware only added unfree Broadcom/b43, Xbox dongle and MacBook
    # FaceTime firmware; the latter pulls unar -> gnustep-base (broken 2026-12).
    hardware.enableRedistributableFirmware = true;
    hardware.bluetooth.enable = true;
    hardware.bluetooth.powerOnBoot = true;
    hardware.bluetooth.settings = {
      General = {
        Enable = "Source,Sink,Media,Socket";
      };
    };
  };

}
