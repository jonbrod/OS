{ config, lib, pkgs, ... }:
let cfg = config.os.tailscale;
in {
  options.os.tailscale = {
    enable = lib.mkEnableOption "Tailscale";
    authKeyFile = lib.mkOption { type = lib.types.nullOr lib.types.str; default = null; };
    openFirewall = lib.mkOption { type = lib.types.bool; default = true; };
    trustedInterfaces = lib.mkOption { type = lib.types.listOf lib.types.str; default = [ "tailscale0" ]; };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ pkgs.tailscale ];
    services.tailscale = {
      enable = true;
      openFirewall = cfg.openFirewall;
    } // lib.optionalAttrs (cfg.authKeyFile != null) {
      authKeyFile = cfg.authKeyFile;
    };
    networking.firewall.trustedInterfaces = cfg.trustedInterfaces;
  };
}
