{ config, lib, pkgs, ... }:
let cfg = config.os.desktop.bluetooth;
in {
  options.os.desktop.bluetooth.enable = lib.mkEnableOption "Bluetooth";
  config = lib.mkIf cfg.enable {
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
      settings = {
        General = {
          Enable = "Source,Sink,Media,Socket";
          Experimental = true;
        };
        Policy.AutoEnable = true;
      };
    };
    environment.systemPackages = [ pkgs.blueman ];
    services.blueman.enable = true;
  };
}
