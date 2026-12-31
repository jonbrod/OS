{ config, lib, ... }:
let cfg = config.os.keyboard;
in {
  options.os.keyboard = {
    enable = lib.mkEnableOption "Tastaturlayout";
    consoleKeyMap = lib.mkOption { type = lib.types.str; default = "de-latin1"; };
    xkbLayout = lib.mkOption { type = lib.types.str; default = "de"; };
    xkbVariant = lib.mkOption { type = lib.types.str; default = ""; };
  };

  config = lib.mkIf cfg.enable {
    console.keyMap = cfg.consoleKeyMap;
    services.xserver.xkb = {
      layout = cfg.xkbLayout;
      variant = cfg.xkbVariant;
    };
    environment.sessionVariables.XKB_DEFAULT_LAYOUT = cfg.xkbLayout;
  };
}
