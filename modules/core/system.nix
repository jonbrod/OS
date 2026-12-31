{ config, lib, pkgs, ... }:
let cfg = config.os.system;
in {
  options.os.system = {
    enable = lib.mkEnableOption "System-Grundeinstellungen";
    stateVersion = lib.mkOption { type = lib.types.str; default = config.os.stateVersion; };
  };

  config = lib.mkIf cfg.enable {
    system.stateVersion = cfg.stateVersion;
    services.libinput.enable = true;
    environment.variables = {
      NIXOS_OZONE_WL = "1";
    };
    environment.systemPackages = with pkgs; [ pciutils ];
  };
}
