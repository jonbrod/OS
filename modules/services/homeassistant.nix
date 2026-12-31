{ config, lib, ... }:
let cfg = config.os.services.homeassistant;
in {
  options.os.services.homeassistant = {
    enable = lib.mkEnableOption "Home Assistant (Podman)";
    image = lib.mkOption { type = lib.types.str; default = "ghcr.io/home-assistant/home-assistant:stable"; };
    port = lib.mkOption { type = lib.types.port; default = 8123; };
  };
  config = lib.mkIf cfg.enable {
    virtualisation.oci-containers = {
      backend = lib.mkDefault "podman";
      containers.homeassistant = {
        volumes = [ "home-assistant:/config" ];
        environment.TZ = config.time.timeZone;
        image = cfg.image;
        extraOptions = [ "--network=host" ];
      };
    };
    networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ cfg.port ];
  };
}
