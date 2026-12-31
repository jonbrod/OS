{ config, lib, ... }:
let cfg = config.os.desktop.power;
in {
  options.os.desktop.power.enable = lib.mkEnableOption "Power-Management";
  config = lib.mkIf cfg.enable {
    services.power-profiles-daemon.enable = true;
    services.upower.enable = true;
  };
}
