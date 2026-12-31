{ config, lib, pkgs, ... }:
let cfg = config.os.nixos.development.utils;
in {
  options.os.nixos.development.utils.enable = lib.mkEnableOption "Entwickler-Werkzeuge";
  config = lib.mkIf cfg.enable {
    nixpkgs.config.allowUnfree = true;
    environment.systemPackages = with pkgs; [
      pciutils iputils uv nodejs tmux gdu
      yazi
    ];
  };
}
