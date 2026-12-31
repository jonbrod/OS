{ config, lib, pkgs, ... }:
let
  cfg = config.os.services.nextcloud;
in {
  options.os.services.nextcloud = {
    enable = lib.mkEnableOption "Nextcloud";
    package = lib.mkOption { type = lib.types.package; default = pkgs.nextcloud33; };
    hostName = lib.mkOption { type = lib.types.str; default = config.os.tsHost; };
    port = lib.mkOption { type = lib.types.port; default = 8000; };
    maxUploadSize = lib.mkOption { type = lib.types.str; default = "16G"; };
    trustedDomains = lib.mkOption { type = lib.types.listOf lib.types.str; default = [ cfg.hostName config.networking.hostName ]; };
    extraApps = lib.mkOption { type = lib.types.listOf lib.types.str; default = [ "calendar" "contacts" "tasks" "notes" "deck" ]; };
    dataDir = lib.mkOption { type = lib.types.str; default = "/var/lib/nextcloud/data"; };
  };

  config = lib.mkIf cfg.enable {
    services.nextcloud = {
      enable = true;
      package = cfg.package;
      hostName = cfg.hostName;
      https = false;
      database.createLocally = true;
      config = {
        dbtype = "pgsql";
      };
      configureRedis = true;
      maxUploadSize = cfg.maxUploadSize;
      settings = {
        trusted_domains = cfg.trustedDomains;
        default_phone_region = "DE";
        maintenance_window_start = 1;
      };
      extraApps = lib.genAttrs cfg.extraApps (name: cfg.package.packages.apps.${name});
      extraAppsEnable = true;
    };
    services.nginx.virtualHosts.${cfg.hostName} = {
      listen = [ { addr = "0.0.0.0"; port = cfg.port; ssl = false; } ];
    };
    networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ cfg.port ];
  };
}
