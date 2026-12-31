{ config, lib, pkgs, ... }:
let
  cfg = config.os.services.dashboard;
  linksHtml = lib.concatMapStrings (l: ''
    <a class="card" href="${l.url}" target="_blank" rel="noopener">
      <div class="title">${l.name}</div>
      <div class="url">${l.url}</div>
    </a>
  '') cfg.links;
  indexHtml = pkgs.writeText "dashboard-index.html" ''
    <!doctype html>
    <html lang="de">
    <head>
      <meta charset="utf-8" />
      <meta name="viewport" content="width=device-width, initial-scale=1" />
      <title>${cfg.title}</title>
      <style>
        body { font-family: system-ui, -apple-system, sans-serif; background: #111318; color: #eef1f6; margin: 0; padding: 2rem; }
        main { max-width: 720px; margin: 0 auto; }
        h1 { font-size: 1.5rem; margin-bottom: 1.5rem; }
        .grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(210px, 1fr)); gap: 1rem; }
        a.card { display: block; padding: 1rem 1.2rem; border-radius: 10px; background: #1b1f27; border: 1px solid #2c3240; color: inherit; text-decoration: none; }
        a.card:hover { border-color: #6ea8fe; }
        .title { font-weight: 600; font-size: 1.05rem; }
        .url { margin-top: 0.35rem; font-size: 0.9rem; color: #9aa4b2; }
      </style>
    </head>
    <body><main><h1>${cfg.title}</h1><div class="grid">${linksHtml}</div></main></body>
    </html>
  '';
  rootDir = pkgs.runCommand "dashboard-root" { } ''
    mkdir -p $out
    cp ${indexHtml} $out/index.html
  '';
in {
  options.os.services.dashboard = {
    enable = lib.mkEnableOption "Dienst-Dashboard (nginx, Tailscale-only)";
    port = lib.mkOption { type = lib.types.port; default = 80; };
    title = lib.mkOption { type = lib.types.str; default = "Alle Dienste"; };
    links = lib.mkOption {
      type = lib.types.listOf (lib.types.submodule {
        options = { name = lib.mkOption { type = lib.types.str; }; url = lib.mkOption { type = lib.types.str; }; };
      });
      default = [
        { name = "Nextcloud"; url = "http://${config.os.tsHost}:8000"; }
        { name = "Grafana"; url = "http://${config.os.tsHost}:3000"; }
        { name = "Home Assistant"; url = "http://${config.os.tsHost}:8123"; }
        { name = "Zigbee2MQTT"; url = "http://${config.os.tsHost}:8080"; }
      ];
    };
  };
  config = lib.mkIf cfg.enable {
    services.nginx = {
      enable = true;
      virtualHosts."os-dashboard" = {
        listen = [ { addr = "0.0.0.0"; port = cfg.port; ssl = false; } ];
        locations."/".root = rootDir;
      };
    };
    networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ cfg.port ];
  };
}
