{ config, lib, ... }:
let cfg = config.os.security;
in {
  options.os.security = {
    enable = lib.mkEnableOption "Security-Grundeinstellungen";
    rtkit = lib.mkOption { type = lib.types.bool; default = true; };
    polkit = lib.mkOption { type = lib.types.bool; default = true; };
  };

  config = lib.mkIf cfg.enable {
    security.rtkit.enable = cfg.rtkit;
    security.polkit.enable = cfg.polkit;
  };
}
