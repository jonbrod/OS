{ config, lib, pkgs, ... }:
let cfg = config.os.desktop.session;
in {
  options.os.desktop.session.enable = lib.mkEnableOption "Wayland-Session / XDG-Portale";
  config = lib.mkIf cfg.enable {
    security.rtkit.enable = lib.mkDefault true;
    xdg.portal = {
      enable = true;
      extraPortals = [ pkgs.xdg-desktop-portal-hyprland ];
      config.hyprland.default = [ "hyprland" ];
    };
    nix.settings = {
      substituters = [ "https://hyprland.cachix.org" ];
      trusted-public-keys = [ "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc=" ];
    };
  };
}
