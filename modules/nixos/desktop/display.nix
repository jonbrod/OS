{ config, lib, pkgs, ... }:
let cfg = config.os.nixos.desktop.plasma;
in {
  options.os.nixos.desktop.plasma.enable = lib.mkEnableOption "KDE Plasma 6 + SDDM";
  config = lib.mkIf cfg.enable {
    services.desktopManager.plasma6.enable = true;
    services.displayManager.sddm = { enable = true; wayland.enable = true; };
    services.xserver = { enable = true; xkb.layout = "de"; xkb.variant = ""; };
    environment.plasma6.excludePackages = with pkgs.kdePackages; [ qrca elisa ];
  };
}
