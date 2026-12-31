{ config, lib, pkgs, ... }:
let cfg = config.os.desktop.hotspot;
in {
  options.os.desktop.hotspot.enable = lib.mkEnableOption "WLAN-Hotspot-Werkzeuge";
  config = lib.mkIf cfg.enable {
    networking.networkmanager.enable = true;
    security.polkit.enable = true;
    networking.firewall = {
      allowedUDPPorts = [ 53 67 ];
      allowedTCPPorts = [ 53 ];
      trustedInterfaces = [ "ap0" ];
    };
    environment.systemPackages = with pkgs; [ iw iproute2 linux-wifi-hotspot ];
  };
}
