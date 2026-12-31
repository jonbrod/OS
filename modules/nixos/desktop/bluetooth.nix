{ config, lib, pkgs, ... }:
let cfg = config.os.nixos.desktop.bluetooth;
in {
  options.os.nixos.desktop.bluetooth.enable = lib.mkEnableOption "Bluetooth (NixOS-Desktop-Modul)";
  config = lib.mkIf cfg.enable {
    hardware.bluetooth = { enable = true; powerOnBoot = false; };
    environment.systemPackages = [ pkgs.blueman ];
    services.blueman.enable = true;
  };
}
