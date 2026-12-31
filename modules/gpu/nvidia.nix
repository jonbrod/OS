{ config, lib, ... }:
with lib; let cfg = config.drivers.nvidia; in {
  options.drivers.nvidia.enable = mkEnableOption "NVIDIA-Treiber";
  config = mkIf cfg.enable {
    hardware.graphics = { enable = mkDefault true; enable32Bit = mkDefault true; };
    services.xserver.videoDrivers = [ "nvidia" ];
    hardware.nvidia = {
      modesetting.enable = lib.mkDefault true;
      powerManagement.enable = lib.mkDefault false;
      powerManagement.finegrained = lib.mkDefault false;
      open = lib.mkDefault false;
      nvidiaSettings = lib.mkDefault true;
      package = lib.mkDefault config.boot.kernelPackages.nvidiaPackages.stable;
    };
  };
}
