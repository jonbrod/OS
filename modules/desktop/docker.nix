{ config, lib, pkgs, ... }:
let cfg = config.os.desktop.docker;
in {
  options.os.desktop.docker = {
    enable = lib.mkEnableOption "Docker";
    users = lib.mkOption { type = lib.types.listOf lib.types.str; default = []; };
    rootless = lib.mkOption { type = lib.types.bool; default = true; };
  };
  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [ docker docker-compose docker-buildx ];
    virtualisation.docker = {
      enable = true;
      enableOnBoot = true;
      autoPrune = { enable = true; dates = "weekly"; };
      rootless = { enable = cfg.rootless; setSocketVariable = true; };
    };
    users.users = lib.genAttrs cfg.users (_: { extraGroups = [ "docker" ]; });
  };
}
