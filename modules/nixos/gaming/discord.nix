{ config, lib, pkgs, ... }:
let cfg = config.os.nixos.gaming.discord;
in {
  options.os.nixos.gaming.discord.enable = lib.mkEnableOption "Discord";
  config = lib.mkIf cfg.enable {
    nixpkgs.config.allowUnfree = true;
    environment.systemPackages = [ pkgs.discord ];
  };
}
