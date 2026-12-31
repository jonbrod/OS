{ config, lib, ... }:
with lib; let cfg = config.local.hardware-clock; in {
  options.local.hardware-clock.enable = mkEnableOption "Hardware-Uhr auf lokale Zeit";
  config = mkIf cfg.enable { time.hardwareClockInLocalTime = true; };
}
