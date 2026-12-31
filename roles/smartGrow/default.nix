{ config, lib, ... }:
let cfg = config.roles.smartGrow;
in {
  options.roles.smartGrow = {
    enable = lib.mkEnableOption "Rolle smartGrow (ccc37-Dienste ohne Nextcloud)";
    dashboard = {
      enable = lib.mkOption { type = lib.types.bool; default = true; };
      port = lib.mkOption { type = lib.types.port; default = 80; };
      title = lib.mkOption { type = lib.types.str; default = "Alle Dienste"; };
    };
    grafana = {
      enable = lib.mkOption { type = lib.types.bool; default = true; };
      port = lib.mkOption { type = lib.types.port; default = 3000; };
      adminPasswordFile = lib.mkOption { type = lib.types.nullOr lib.types.path; default = null; };
    };
    homeassistant = {
      enable = lib.mkOption { type = lib.types.bool; default = true; };
      port = lib.mkOption { type = lib.types.port; default = 8123; };
    };
    mosquitto = {
      enable = lib.mkOption { type = lib.types.bool; default = true; };
      port = lib.mkOption { type = lib.types.port; default = 1883; };
    };
    telegraf = {
      enable = lib.mkOption { type = lib.types.bool; default = true; };
      routerIp = lib.mkOption { type = lib.types.str; default = "192.168.42.1"; };
      environmentFiles = lib.mkOption { type = lib.types.listOf lib.types.str; default = [ "/var/lib/secrets/telegraf.env" ]; };
    };
    victoriametrics = {
      enable = lib.mkOption { type = lib.types.bool; default = true; };
      listenAddress = lib.mkOption { type = lib.types.str; default = "127.0.0.1:8428"; };
      retentionPeriod = lib.mkOption { type = lib.types.str; default = "5y"; };
    };
    zigbee = {
      enable = lib.mkOption { type = lib.types.bool; default = true; };
      serialPort = lib.mkOption { type = lib.types.str; default = "/dev/serial/by-id/usb-Itead_Sonoff_Zigbee_3.0_USB_Dongle_Plus_V2_5229ba8b24f1ef1184d3c50a6d9880ab-if00-port0"; };
      adapter = lib.mkOption { type = lib.types.str; default = "ember"; };
      frontendPort = lib.mkOption { type = lib.types.port; default = 8080; };
    };
    # Systembestandteile aus dem alten ccc37-Repo
    users.ccc37.enable = lib.mkOption { type = lib.types.bool; default = true; };
    audio.enable = lib.mkOption { type = lib.types.bool; default = true; };
    power.enable = lib.mkOption { type = lib.types.bool; default = true; };
    tools.enable = lib.mkOption { type = lib.types.bool; default = true; };
    # Überführte NixOS-Dienste (standardmäßig aus, vom Host aktivierbar)
    nixos = {
      pi-hole = {
        enable = lib.mkOption { type = lib.types.bool; default = false; };
        webPort = lib.mkOption { type = lib.types.port; default = 4000; };
        revServers = lib.mkOption { type = lib.types.listOf lib.types.attrs; default = []; };
      };
      searxng = {
        enable = lib.mkOption { type = lib.types.bool; default = false; };
        port = lib.mkOption { type = lib.types.port; default = 3030; };
      };
      minecraft = {
        enable = lib.mkOption { type = lib.types.bool; default = false; };
        webPort = lib.mkOption { type = lib.types.port; default = 2000; };
      };
      openwebui = {
        enable = lib.mkOption { type = lib.types.bool; default = false; };
        port = lib.mkOption { type = lib.types.port; default = 3000; };
      };
      backup.enable = lib.mkOption { type = lib.types.bool; default = false; };
    };
  };

  config = lib.mkIf cfg.enable {
    os.services.dashboard.enable = lib.mkDefault cfg.dashboard.enable;
    os.services.dashboard.port = lib.mkDefault cfg.dashboard.port;
    os.services.dashboard.title = lib.mkDefault cfg.dashboard.title;

    os.services.grafana.enable = lib.mkDefault cfg.grafana.enable;
    os.services.grafana.port = lib.mkDefault cfg.grafana.port;
    os.services.grafana.adminPasswordFile = lib.mkDefault cfg.grafana.adminPasswordFile;

    os.services.homeassistant.enable = lib.mkDefault cfg.homeassistant.enable;
    os.services.homeassistant.port = lib.mkDefault cfg.homeassistant.port;

    os.services.mosquitto.enable = lib.mkDefault cfg.mosquitto.enable;
    os.services.mosquitto.port = lib.mkDefault cfg.mosquitto.port;

    os.services.telegraf.enable = lib.mkDefault cfg.telegraf.enable;
    os.services.telegraf.routerIp = lib.mkDefault cfg.telegraf.routerIp;
    os.services.telegraf.environmentFiles = lib.mkDefault cfg.telegraf.environmentFiles;

    os.services.victoriametrics.enable = lib.mkDefault cfg.victoriametrics.enable;
    os.services.victoriametrics.listenAddress = lib.mkDefault cfg.victoriametrics.listenAddress;
    os.services.victoriametrics.retentionPeriod = lib.mkDefault cfg.victoriametrics.retentionPeriod;

    os.services.zigbee.enable = lib.mkDefault cfg.zigbee.enable;
    os.services.zigbee.serialPort = lib.mkDefault cfg.zigbee.serialPort;
    os.services.zigbee.adapter = lib.mkDefault cfg.zigbee.adapter;
    os.services.zigbee.frontendPort = lib.mkDefault cfg.zigbee.frontendPort;

    os.users.ccc37.enable = lib.mkDefault cfg.users.ccc37.enable;
    os.desktop.audio.enable = lib.mkDefault cfg.audio.enable;
    os.desktop.power.enable = lib.mkDefault cfg.power.enable;
    os.desktop.tools.enable = lib.mkDefault cfg.tools.enable;

    services.pi-hole.enable = lib.mkDefault cfg.nixos.pi-hole.enable;
    services.pi-hole.port.web = lib.mkDefault cfg.nixos.pi-hole.webPort;
    services.pi-hole.revServers = lib.mkDefault cfg.nixos.pi-hole.revServers;

    os.nixos.searxng.enable = lib.mkDefault cfg.nixos.searxng.enable;
    os.nixos.searxng.port = lib.mkDefault cfg.nixos.searxng.port;
    os.nixos.minecraft.enable = lib.mkDefault cfg.nixos.minecraft.enable;
    os.nixos.minecraft.webPort = lib.mkDefault cfg.nixos.minecraft.webPort;
    os.nixos.openwebui.enable = lib.mkDefault cfg.nixos.openwebui.enable;
    os.nixos.openwebui.port = lib.mkDefault cfg.nixos.openwebui.port;
    services.homelab-backup.enable = lib.mkDefault cfg.nixos.backup.enable;
  };
}
