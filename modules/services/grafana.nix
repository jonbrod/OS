{ config, lib, pkgs, ... }:
let cfg = config.os.services.grafana;
in {
  options.os.services.grafana = {
    enable = lib.mkEnableOption "Grafana";
    port = lib.mkOption { type = lib.types.port; default = 3000; };
    adminUser = lib.mkOption { type = lib.types.str; default = "admin"; };
    adminPasswordFile = lib.mkOption { type = lib.types.nullOr lib.types.path; default = null; };
    domain = lib.mkOption { type = lib.types.str; default = config.os.tsHost; };
  };
  config = lib.mkIf cfg.enable {
    services.grafana = {
      enable = true;
      settings = {
        server = {
          http_addr = "0.0.0.0";
          http_port = cfg.port;
          domain = cfg.domain;
          root_url = "http://${cfg.domain}:${toString cfg.port}/";
        };
        security = if cfg.adminPasswordFile != null then {
          admin_user = cfg.adminUser;
          admin_password = "$__file{/run/credentials/grafana.service/admin_pass}";
          secret_key = "$__file{/run/credentials/grafana.service/secret_key}";
        } else {
          admin_user = cfg.adminUser;
          admin_password = "admin";
          secret_key = "placeholder-secret-key";
        };
        analytics.reporting_enabled = false;
      };
      provision = {
        enable = true;
        datasources.settings.datasources = [{
          name = "VictoriaMetrics";
          type = "prometheus";
          url = "http://127.0.0.1:8428";
          isDefault = true;
        }];
      };
    };
    systemd.services.grafana = lib.mkMerge [
      { after = [ "victoriametrics.service" ]; wants = [ "victoriametrics.service" ]; }
      (lib.mkIf (cfg.adminPasswordFile != null) {
        serviceConfig.LoadCredential = [
          "admin_pass:${cfg.adminPasswordFile}"
          "secret_key:/var/lib/secrets/grafana-secret-key"
        ];
      })
    ];
    networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ cfg.port ];
  };
}
