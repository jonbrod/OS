{ config, lib, pkgs, ... }:
let
  cfg = config.os.nixos.minecraft;
  dataDir = cfg.dataDir;
  owner = cfg.owner;
in {
  options.os.nixos.minecraft = {
    enable = lib.mkEnableOption "Crafty-Controller (Minecraft-Server)";
    dataDir = lib.mkOption { type = lib.types.str; default = "/var/lib/Minecraft/docker"; };
    owner = lib.mkOption { type = lib.types.str; default = "root"; };
    webPort = lib.mkOption { type = lib.types.port; default = 2000; };
    gamePorts = lib.mkOption { type = lib.types.listOf lib.types.port; default = [ 25565 25566 25567 25568 25569 ]; };
  };
  config = lib.mkIf cfg.enable {
    systemd.tmpfiles.rules = [
      "d ${dataDir}         2775 ${owner} root - -"
      "d ${dataDir}/backups 2775 ${owner} root - -"
      "d ${dataDir}/logs    2775 ${owner} root - -"
      "d ${dataDir}/servers 2775 ${owner} root - -"
      "d ${dataDir}/config  2775 ${owner} root - -"
      "d ${dataDir}/import  2775 ${owner} root - -"
    ];
    systemd.services.crafty-permissions = {
      description = "Repair Crafty bind mount ownership";
      requiredBy = [ "docker-crafty.service" ];
      before = [ "docker-crafty.service" ];
      serviceConfig = { Type = "oneshot"; RemainAfterExit = true; };
      script = ''
        ${pkgs.coreutils}/bin/chown -R ${owner}:root ${dataDir}
        ${pkgs.findutils}/bin/find ${dataDir} -type d -exec ${pkgs.coreutils}/bin/chmod 2775 {} +
        ${pkgs.findutils}/bin/find ${dataDir} -type f -exec ${pkgs.coreutils}/bin/chmod g+rw {} +
      '';
    };
    virtualisation.oci-containers.containers.crafty = {
      image = "registry.gitlab.com/crafty-controller/crafty-4:latest";
      environment.TZ = "Etc/UTC";
      ports = [ "${toString cfg.webPort}:8443" ] ++ map (p: "${toString p}:${toString p}") cfg.gamePorts;
      volumes = [
        "${dataDir}/backups:/crafty/backups"
        "${dataDir}/logs:/crafty/logs"
        "${dataDir}/servers:/crafty/servers"
        "${dataDir}/config:/crafty/app/config"
        "${dataDir}/import:/crafty/import"
      ];
    };
    networking.firewall.allowedTCPPorts = [ cfg.webPort ] ++ cfg.gamePorts;
  };
}
