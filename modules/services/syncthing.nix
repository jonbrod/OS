{ config, lib, ... }:
let cfg = config.os.services.syncthing;
in {
  options.os.services.syncthing = {
    enable = lib.mkEnableOption "Syncthing-Spiegelung über Tailscale";
    folderPath = lib.mkOption { type = lib.types.str; default = "/var/lib/nextcloud/data"; };
    folderId = lib.mkOption { type = lib.types.str; default = "nextcloud-data"; };
    folderLabel = lib.mkOption { type = lib.types.str; default = "Nextcloud-Daten"; };
    devices = lib.mkOption {
      type = lib.types.listOf (lib.types.submodule {
        options = {
          id = lib.mkOption { type = lib.types.str; };
          name = lib.mkOption { type = lib.types.str; };
          addresses = lib.mkOption { type = lib.types.listOf lib.types.str; default = [ "dynamic" ]; };
        };
      });
      default = [];
    };
    user = lib.mkOption { type = lib.types.str; default = "syncthing"; };
    guiAddress = lib.mkOption { type = lib.types.str; default = "127.0.0.1:8384"; };
    folderType = lib.mkOption { type = lib.types.enum [ "sendreceive" "sendonly" "receiveonly" ]; default = "sendreceive"; };
  };

  config = lib.mkIf cfg.enable {
    services.syncthing = {
      enable = true;
      user = cfg.user;
      openDefaultPorts = false;
      settings = {
        gui = { address = cfg.guiAddress; };
        options = {
          listenAddresses = [ "tcp://0.0.0.0:22000" ];
          globalAnnounceEnabled = true;
          relaysEnabled = true;
        };
        devices = lib.listToAttrs (map (d: lib.nameValuePair d.id {
          name = d.name;
          addresses = d.addresses;
        }) cfg.devices);
        folders.${cfg.folderId} = {
          path = cfg.folderPath;
          label = cfg.folderLabel;
          type = cfg.folderType;
          devices = map (d: d.id) cfg.devices;
        };
      };
    };
    networking.firewall.interfaces."tailscale0" = {
      allowedTCPPorts = [ 22000 ];
      allowedUDPPorts = [ 22000 21027 ];
    };
  };
}
