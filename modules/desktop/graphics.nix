{ config, lib, ... }:
let cfg = config.os.desktop.graphics;
in {
  options.os.desktop.graphics = {
    enable = lib.mkEnableOption "Grafik-Grundeinstellungen";
    cudaSupport = lib.mkOption { type = lib.types.bool; default = false; };
  };
  config = lib.mkIf cfg.enable {
    hardware.graphics = {
      enable = true;
      enable32Bit = true;
    };
    programs.xwayland.enable = true;
    nixpkgs.config.cudaSupport = cfg.cudaSupport;
  };
}
