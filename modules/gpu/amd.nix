{ config, lib, ... }:
with lib; let cfg = config.drivers.amdgpu; in {
  options.drivers.amdgpu.enable = mkEnableOption "AMD GPU-Treiber";
  config = mkIf cfg.enable {
    hardware.graphics.enable = mkDefault true;
    services.xserver.videoDrivers = [ "amdgpu" ];
  };
}
