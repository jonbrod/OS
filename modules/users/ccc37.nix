{ config, lib, pkgs, ... }:
let cfg = config.os.users.ccc37;
in {
  options.os.users.ccc37 = {
    enable = lib.mkEnableOption "Benutzer ccc37 (aus dem alten ccc37-Repo)";
    homeManager = lib.mkOption { type = lib.types.bool; default = true; };
    description = lib.mkOption { type = lib.types.str; default = "ccc37"; };
    extraGroups = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ "libvirtd" "kvm" "networkmanager" "wheel" ];
    };
    authorizedKeys = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKb3gMcds7RL8glHozVu+fl04yd+8Fu8jtXBNnD2EAph jonbrod@laptop"
      ];
    };
    stateVersion = lib.mkOption { type = lib.types.str; default = config.os.stateVersion; };
  };

  config = lib.mkIf cfg.enable {
    users.mutableUsers = true;
    users.users.ccc37 = {
      isNormalUser = true;
      description = cfg.description;
      extraGroups = cfg.extraGroups;
      openssh.authorizedKeys.keys = cfg.authorizedKeys;
      shell = pkgs.bash;
      ignoreShellProgramCheck = true;
    };
    home-manager.users.ccc37 = lib.mkIf cfg.homeManager {
      imports = [ ../../users/ccc37 ];
      home = {
        username = "ccc37";
        homeDirectory = "/home/ccc37";
        stateVersion = cfg.stateVersion;
      };
    };
  };
}
