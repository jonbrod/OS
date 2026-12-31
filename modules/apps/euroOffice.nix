{ config, lib, pkgs, ... }:
let cfg = config.os.euroOffice;
in {
  options.os.euroOffice.enable = lib.mkEnableOption "EuroOffice Desktopeditors";
  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [ euro-office-desktopeditors liberation_ttf ];
  };
}
