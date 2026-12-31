{ config, lib, pkgs, ... }:
let cfg = config.os.users.jonbrod;
in {
  options.os.users.jonbrod = {
    enable = lib.mkEnableOption "Benutzer jonbrod (System- und Home-Manager-Benutzer)";
    homeManager = lib.mkOption { type = lib.types.bool; default = true; };
    extraGroups = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ "docker" "dialout" "libvirtd" "kvm" "networkmanager" "wheel" ];
    };
    stateVersion = lib.mkOption { type = lib.types.str; default = config.os.stateVersion; };
  };

  config = lib.mkIf cfg.enable {
    users.mutableUsers = true;
    users.users.jonbrod = {
      isNormalUser = true;
      description = "jonbrod";
      extraGroups = cfg.extraGroups;
      shell = pkgs.fish;
      ignoreShellProgramCheck = true;
    };
    home-manager.users.jonbrod = lib.mkIf cfg.homeManager {
      imports = [ ../../users/jonbrod ];
      home = {
        username = "jonbrod";
        homeDirectory = "/home/jonbrod";
        stateVersion = cfg.stateVersion;
      };
    };
  };
}
