{ config, lib, pkgs, ... }:
let cfg = config.os.network;
in {
  options.os.network = {
    enable = lib.mkEnableOption "Netzwerk-Grundeinstellungen";
    networkmanager = lib.mkOption { type = lib.types.bool; default = true; };
    firewall = lib.mkOption { type = lib.types.bool; default = true; };
    applet = lib.mkOption { type = lib.types.bool; default = false; };
  };

  config = lib.mkIf cfg.enable {
    networking = {
      networkmanager.enable = cfg.networkmanager;
      firewall.enable = cfg.firewall;
    };
    environment.systemPackages = lib.optionals cfg.applet [ pkgs.networkmanagerapplet ];
  };
}
