{ config, lib, ... }:
let cfg = config.os.services.zigbee;
in {
  options.os.services.zigbee = {
    enable = lib.mkEnableOption "Zigbee2MQTT";
    serialPort = lib.mkOption { type = lib.types.str; default = "/dev/serial/by-id/usb-Itead_Sonoff_Zigbee_3.0_USB_Dongle_Plus_V2_5229ba8b24f1ef1184d3c50a6d9880ab-if00-port0"; };
    adapter = lib.mkOption { type = lib.types.str; default = "ember"; };
    frontendHost = lib.mkOption { type = lib.types.str; default = config.os.tsHost; };
    frontendPort = lib.mkOption { type = lib.types.port; default = 8080; };
    networkKey = lib.mkOption { type = lib.types.listOf lib.types.int; default = [ 1 3 5 7 9 11 13 15 0 2 4 6 8 10 12 13 ]; };
  };
  config = lib.mkIf cfg.enable {
    services.zigbee2mqtt = {
      enable = true;
      settings = {
        homeassistant.enabled = true;
        permit_join = false;
        serial.port = cfg.serialPort;
        serial.adapter = cfg.adapter;
        frontend = { port = cfg.frontendPort; host = cfg.frontendHost; };
        advanced.network_key = cfg.networkKey;
      };
    };
    networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ cfg.frontendPort ];
  };
}
