{ config, lib, ... }:
let cfg = config.os.localization;
in {
  options.os.localization = {
    enable = lib.mkEnableOption "Locale und Zeitzone";
    locale = lib.mkOption { type = lib.types.str; default = "de_DE.UTF-8"; };
    timeZone = lib.mkOption { type = lib.types.str; default = "Europe/Berlin"; };
    setExtraLocaleSettings = lib.mkOption { type = lib.types.bool; default = true; };
  };

  config = lib.mkIf cfg.enable {
    time.timeZone = cfg.timeZone;
    i18n.defaultLocale = cfg.locale;
    i18n.extraLocaleSettings = lib.optionalAttrs cfg.setExtraLocaleSettings {
      LC_ADDRESS = cfg.locale;
      LC_IDENTIFICATION = cfg.locale;
      LC_MEASUREMENT = cfg.locale;
      LC_MONETARY = cfg.locale;
      LC_NAME = cfg.locale;
      LC_NUMERIC = cfg.locale;
      LC_PAPER = cfg.locale;
      LC_TELEPHONE = cfg.locale;
      LC_TIME = cfg.locale;
    };
  };
}
