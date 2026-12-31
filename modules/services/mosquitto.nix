{ config, lib, ... }:
let cfg = config.os.services.mosquitto;
in {
  options.os.services.mosquitto = {
    enable = lib.mkEnableOption "Mosquitto MQTT";
    port = lib.mkOption { type = lib.types.port; default = 1883; };
  };
  config = lib.mkIf cfg.enable {
    services.mosquitto = {
      enable = true;
      listeners = [{
        address = "127.0.0.1";
        port = cfg.port;
        omitPasswordAuth = true;
        acl = [ "pattern readwrite #" ];
        settings.allow_anonymous = true;
      }];
    };
  };
}
