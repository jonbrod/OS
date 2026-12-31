{ config, lib, ... }: {
  options.os = {
    tsHost = lib.mkOption {
      type = lib.types.str;
      default = config.networking.hostName;
      description = "Tailscale/MagicDNS-Hostname dieses Geräts (für Dienste/URLs).";
    };
    stateVersion = lib.mkOption {
      type = lib.types.str;
      default = "26.05";
      description = "NixOS stateVersion.";
    };
  };
}
