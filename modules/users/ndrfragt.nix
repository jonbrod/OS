{ config, lib, pkgs, ... }:
let cfg = config.os.users.ndrfragt;
in {
  options.os.users.ndrfragt = {
    enable = lib.mkEnableOption "Benutzer NDRfragt (aus homeos)";
    homeManager = lib.mkOption { type = lib.types.bool; default = true; };
    extraGroups = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ "networkmanager" "wheel" "video" "audio" "docker" ];
    };
    stateVersion = lib.mkOption { type = lib.types.str; default = config.os.stateVersion; };
  };

  config = lib.mkIf cfg.enable {
    users.mutableUsers = true;
    users.users.NDRfragt = {
      isNormalUser = true;
      description = "NDRfragt";
      extraGroups = cfg.extraGroups;
      shell = pkgs.bash;
      ignoreShellProgramCheck = true;
    };
    home-manager.users.NDRfragt = lib.mkIf cfg.homeManager {
      imports = [ ../../users/NDRfragt ];
      home = {
        username = "NDRfragt";
        homeDirectory = "/home/NDRfragt";
        stateVersion = cfg.stateVersion;
      };
    };
  };
}
