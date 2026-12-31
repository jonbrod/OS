{ config, lib, pkgs, ... }:
with lib; let cfg = config.drivers.intel; in {
  options.drivers.intel.enable = mkEnableOption "Intel GPU-Treiber";
  config = mkIf cfg.enable {
    hardware.graphics = {
      enable = mkDefault true;
      extraPackages = with pkgs; [
        intel-media-driver intel-vaapi-driver libva-vdpau-driver libvdpau-va-gl vpl-gpu-rt
      ];
    };
  };
}
