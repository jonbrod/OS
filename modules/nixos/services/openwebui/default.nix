{ config, lib, pkgs, ... }:
let
  cfg = config.os.nixos.openwebui;
  dataDir = "/var/lib/openwebui";
  hostGateway = "host.docker.internal";
  mcpoConfig = (pkgs.formats.json { }).generate "mcpo-config.json" {
    mcpServers.sequential-thinking = {
      command = "npx";
      args = [ "-y" "@modelcontextprotocol/server-sequential-thinking" ];
    };
  };
in {
  options.os.nixos.openwebui = {
    enable = lib.mkEnableOption "OpenWebUI + MCPO + Open Terminal";
    port = lib.mkOption { type = lib.types.port; default = 3000; };
    mcpoPort = lib.mkOption { type = lib.types.port; default = 3060; };
    inferenceBaseUrl = lib.mkOption { type = lib.types.str; default = "http://${hostGateway}:8080"; };
    searxngQueryUrl = lib.mkOption { type = lib.types.str; default = "http://searxng:3030/search?q=<query>&format=json"; };
    playwrightWsUrl = lib.mkOption { type = lib.types.str; default = "ws://playwright:3035"; };
  };
  config = lib.mkIf cfg.enable {
    virtualisation.oci-containers.backend = lib.mkDefault "docker";
    systemd.services.init-openwebui-net = {
      description = "Create the OpenWebUI_net docker network";
      after = [ "docker.service" "docker.socket" ];
      requires = [ "docker.service" ];
      requiredBy = [
        "docker-openwebui.service"
        "docker-open-terminal.service"
        "docker-mcpo.service"
      ];
      before = [
        "docker-openwebui.service"
        "docker-open-terminal.service"
        "docker-mcpo.service"
      ];
      serviceConfig = { Type = "oneshot"; RemainAfterExit = true; };
      script = ''
        ${pkgs.docker}/bin/docker network inspect OpenWebUI_net >/dev/null 2>&1 \
          || ${pkgs.docker}/bin/docker network create OpenWebUI_net
      '';
    };
    systemd.tmpfiles.rules = [
      "d ${dataDir}          0755 root root - -"
      "d ${dataDir}/data     0755 root root - -"
      "d ${dataDir}/terminal 0755 root root - -"
    ];
    virtualisation.oci-containers.containers = {
      mcpo = {
        image = "ghcr.io/open-webui/mcpo:main";
        ports = [ "${toString cfg.mcpoPort}:8000" ];
        cmd = [ "--config" "/app/config.json" "--api-key" "empty-key" ];
        volumes = [ "${mcpoConfig}:/app/config.json:ro" ];
        extraOptions = [ "--network=OpenWebUI_net" ];
      };
      openwebui = {
        image = "ghcr.io/open-webui/open-webui:main";
        ports = [ "${toString cfg.port}:8080" ];
        environment = {
          WEBUI_SECRET_KEY = "empty-key";
          OPENAI_API_BASE = cfg.inferenceBaseUrl;
          OPENAI_API_KEY = "empty-key";
          ENABLE_WEB_SEARCH = "true";
          WEB_SEARCH_ENGINE = "searxng";
          SEARXNG_QUERY_URL = cfg.searxngQueryUrl;
          WEB_SEARCH_RESULT_COUNT = "10";
          WEB_SEARCH_CONCURRENT_REQUESTS = "3";
          WEB_LOADER_ENGINE = "playwright";
          PLAYWRIGHT_WS_URL = cfg.playwrightWsUrl;
        };
        volumes = [ "${dataDir}/data:/app/backend/data" ];
        dependsOn = [ "mcpo" "open-terminal" ];
        extraOptions = [
          "--network=OpenWebUI_net"
          "--add-host=host.docker.internal:host-gateway"
        ];
      };
      open-terminal = {
        image = "ghcr.io/open-webui/open-terminal";
        environment.OPEN_TERMINAL_API_KEY = "empty-key";
        volumes = [ "${dataDir}/terminal:/home/user" ];
        extraOptions = [
          "--network=OpenWebUI_net"
          "--network-alias=openterminal"
        ];
      };
    };
    networking.firewall.allowedTCPPorts = [ cfg.port cfg.mcpoPort ];
  };
}
