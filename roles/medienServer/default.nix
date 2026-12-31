{ config, lib, ... }:
let cfg = config.roles.medienServer;
in {
  options.roles.medienServer = {
    enable = lib.mkEnableOption "Rolle medienServer (Nextcloud, EuroOffice, Spiegelung, RAID)";
    nextcloud = {
      enable = lib.mkOption { type = lib.types.bool; default = true; };
      hostName = lib.mkOption { type = lib.types.str; default = config.os.tsHost; };
      port = lib.mkOption { type = lib.types.port; default = 8000; };
      maxUploadSize = lib.mkOption { type = lib.types.str; default = "16G"; };
      extraApps = lib.mkOption { type = lib.types.listOf lib.types.str; default = [ "calendar" "contacts" "tasks" "notes" "deck" ]; };
      dataDir = lib.mkOption { type = lib.types.str; default = "/var/lib/nextcloud/data"; };
    };
    euroOffice.enable = lib.mkOption { type = lib.types.bool; default = true; };

    mirror = {
      enable = lib.mkOption { type = lib.types.bool; default = true; };
      folderPath = lib.mkOption { type = lib.types.str; default = "/var/lib/nextcloud/data"; };
      folderId = lib.mkOption { type = lib.types.str; default = "nextcloud-data"; };
      folderLabel = lib.mkOption { type = lib.types.str; default = "Nextcloud-Daten"; };
      folderType = lib.mkOption { type = lib.types.enum [ "sendreceive" "sendonly" "receiveonly" ]; default = "sendreceive"; };
      devices = lib.mkOption {
        type = lib.types.listOf (lib.types.submodule {
          options = {
            id = lib.mkOption { type = lib.types.str; };
            name = lib.mkOption { type = lib.types.str; };
            addresses = lib.mkOption { type = lib.types.listOf lib.types.str; default = [ "dynamic" ]; };
          };
        });
        default = [];
        description = "Weitere medienServer-Geräte (Syncthing-Device-ID); Dateien werden vollständig gespiegelt.";
      };
      raidMode = lib.mkOption {
        type = lib.types.enum [ "auto" "raid1" "raid5" ];
        default = "auto";
        description = "auto: bei 2 Geräten RAID1-ähnlich (1 Peer), ab 3 Geräten RAID5-ähnlich (>=2 Peers).";
      };
    };

    raid = {
      enable = lib.mkOption { type = lib.types.bool; default = false; };
      level = lib.mkOption { type = lib.types.enum [ "auto" "raid1" "raid5" ]; default = "auto"; };
      name = lib.mkOption { type = lib.types.str; default = "data"; };
      devices = lib.mkOption { type = lib.types.listOf lib.types.str; default = []; };
      mountPoint = lib.mkOption { type = lib.types.nullOr lib.types.str; default = null; };
      filesystem = lib.mkOption { type = lib.types.str; default = "ext4"; };
    };
  };

  config = lib.mkIf cfg.enable {
    os.services.nextcloud.enable = lib.mkDefault cfg.nextcloud.enable;
    os.services.nextcloud.hostName = lib.mkDefault cfg.nextcloud.hostName;
    os.services.nextcloud.port = lib.mkDefault cfg.nextcloud.port;
    os.services.nextcloud.maxUploadSize = lib.mkDefault cfg.nextcloud.maxUploadSize;
    os.services.nextcloud.extraApps = lib.mkDefault cfg.nextcloud.extraApps;
    os.services.nextcloud.dataDir = lib.mkDefault cfg.nextcloud.dataDir;

    os.euroOffice.enable = lib.mkDefault cfg.euroOffice.enable;

    os.services.syncthing.enable = lib.mkDefault cfg.mirror.enable;
    os.services.syncthing.folderPath = lib.mkDefault cfg.mirror.folderPath;
    os.services.syncthing.folderId = lib.mkDefault cfg.mirror.folderId;
    os.services.syncthing.folderLabel = lib.mkDefault cfg.mirror.folderLabel;
    os.services.syncthing.folderType = lib.mkDefault cfg.mirror.folderType;
    os.services.syncthing.devices = lib.mkDefault cfg.mirror.devices;

    os.services.raid.enable = lib.mkDefault cfg.raid.enable;
    os.services.raid.level = lib.mkDefault cfg.raid.level;
    os.services.raid.name = lib.mkDefault cfg.raid.name;
    os.services.raid.devices = lib.mkDefault cfg.raid.devices;
    os.services.raid.mountPoint = lib.mkDefault cfg.raid.mountPoint;
    os.services.raid.filesystem = lib.mkDefault cfg.raid.filesystem;
  };
}
