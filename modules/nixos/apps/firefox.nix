{ config, lib, pkgs, ... }:
let cfg = config.os.nixos.firefox;
in {
  options.os.nixos.firefox.enable = lib.mkEnableOption "Firefox (NixOS-Modul)";
  config = lib.mkIf cfg.enable {
    nixpkgs.config.allowUnfree = true;
    environment.systemPackages = [ pkgs.firefox ];
    programs.firefox.enable = true;
  };
}
