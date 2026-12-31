{ config, lib, pkgs, ... }:
let
  cfg = config.os.services.raid;
  level =
    if cfg.level == "auto" then
      (if lib.length cfg.devices >= 3 then "raid5" else "raid1")
    else cfg.level;
in {
  options.os.services.raid = {
    enable = lib.mkEnableOption "Lokaler Software-RAID (mdadm)";
    level = lib.mkOption {
      type = lib.types.enum [ "auto" "raid1" "raid5" ];
      default = "auto";
      description = "auto: RAID1 bei 2 Platten, RAID5 ab 3 Platten.";
    };
    name = lib.mkOption { type = lib.types.str; default = "data"; };
    devices = lib.mkOption { type = lib.types.listOf lib.types.str; default = []; example = [ "/dev/disk/by-id/..." ]; };
    mountPoint = lib.mkOption { type = lib.types.nullOr lib.types.str; default = null; example = "/mnt/media"; };
    filesystem = lib.mkOption { type = lib.types.str; default = "ext4"; };
  };

  config = lib.mkIf cfg.enable {
    assertions = [{
      assertion = cfg.devices != [];
      message = "os.services.raid: devices darf nicht leer sein.";
    } {
      assertion = level != "raid5" || lib.length cfg.devices >= 3;
      message = "os.services.raid: RAID5 benötigt mindestens 3 Geräte.";
    }];

    boot.swraid = {
      enable = true;
      mdadmConf = ''
        ARRAY /dev/md/${cfg.name} level=${level} devices=${lib.concatStringsSep "," cfg.devices}
      '';
    };
    environment.systemPackages = [ pkgs.mdadm ];

    fileSystems = lib.mkIf (cfg.mountPoint != null) {
      ${cfg.mountPoint} = {
        device = "/dev/md/${cfg.name}";
        fsType = cfg.filesystem;
        options = [ "defaults" "nofail" "noatime" ];
      };
    };

    # Array nur anlegen, wenn es noch nicht existiert; keine Formatierung.
    systemd.services."mdadm-create-${cfg.name}" = lib.mkIf (cfg.devices != []) {
      description = "Create mdadm array /dev/md/${cfg.name} if missing";
      wantedBy = [ "multi-user.target" ];
      before = [ "local-fs-pre.target" ];
      serviceConfig = { Type = "oneshot"; RemainAfterExit = true; };
      script = ''
        if [ ! -b /dev/md/${cfg.name} ]; then
          ${pkgs.mdadm}/bin/mdadm --create /dev/md/${cfg.name} --level=${level} --raid-devices=${toString (lib.length cfg.devices)} ${lib.concatStringsSep " " cfg.devices}
        fi
      '';
    };
  };
}
