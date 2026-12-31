{ config, lib, pkgs, ... }:
let cfg = config.os.desktop.hyprland;
in {
  options.os.desktop.hyprland = {
    enable = lib.mkEnableOption "Hyprland + Wayland-Werkzeuge";
    extraPackages = lib.mkOption { type = lib.types.listOf lib.types.package; default = []; };
  };
  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      hyprland
      hyprshutdown
      hyprpolkitagent
      hyprshot
      hyprpicker
      wl-clipboard
      ydotool
      vanilla-dmz
      grim
      slurp
      brightnessctl
    ] ++ cfg.extraPackages;
  };
}
