{ config, lib, pkgs, ... }:
let
  cfg = config.os.nixos.searxng;
  settings = (pkgs.formats.yaml { }).generate "settings.yml" {
    use_default_settings = true;
    server = { secret_key = "empty-key"; image_proxy = true; };
    engines = [
      { name = "bing"; disabled = true; }
      { name = "duckduckgo"; disabled = true; }
      { name = "yahoo"; disabled = true; }
      { name = "qwant"; disabled = true; }
      { name = "brave"; disabled = true; }
      { name = "startpage"; disabled = true; }
      { name = "google"; disabled = false; }
    ];
    search.formats = [ "html" "json" ];
  };
  configDir = pkgs.runCommand "searxng-config" { } ''
    mkdir -p $out
    cp ${settings} $out/settings.yml
  '';
in {
  options.os.nixos.searxng = {
    enable = lib.mkEnableOption "SearXNG + Playwright";
    port = lib.mkOption { type = lib.types.port; default = 3030; };
    playwrightPort = lib.mkOption { type = lib.types.port; default = 3035; };
  };
  config = lib.mkIf cfg.enable {
    virtualisation.oci-containers.containers = {
      searxng = {
        image = "docker.io/searxng/searxng:latest";
        ports = [ "${toString cfg.port}:3030" ];
        environment.SEARXNG_PORT = "3030";
        volumes = [
          "${configDir}:/etc/searxng:ro"
          "searxng-core-data:/var/cache/searxng"
        ];
      };
      searxng-valkey = {
        image = "docker.io/valkey/valkey:9-alpine";
        cmd = [ "valkey-server" "--save" "30" "1" "--loglevel" "warning" ];
        volumes = [ "searxng-valkey-data:/data" ];
      };
      playwright = {
        image = "mcr.microsoft.com/playwright:v1.58.0-noble";
        ports = [ "${toString cfg.playwrightPort}:3035" ];
        cmd = [ "npx" "-y" "playwright@1.58.0" "run-server" "--port" "3035" "--host" "0.0.0.0" ];
      };
    };
    networking.firewall.allowedTCPPorts = [ cfg.port cfg.playwrightPort ];
  };
}
