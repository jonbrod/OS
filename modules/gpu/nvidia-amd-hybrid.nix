{ config, lib, ... }:
with lib; let cfg = config.drivers.nvidia-amd-hybrid; in {
  options.drivers.nvidia-amd-hybrid = {
    enable = mkEnableOption "AMD iGPU + NVIDIA dGPU (PRIME Offload)";
    amdgpuBusId = mkOption { type = types.str; default = "PCI:5:0:0"; };
    nvidiaBusId = mkOption { type = types.str; default = "PCI:1:0:0"; };
  };
  config = mkIf cfg.enable {
    hardware.graphics = { enable = mkDefault true; enable32Bit = mkDefault true; };
    services.xserver.videoDrivers = [ "nvidia" ];
    hardware.nvidia = {
      modesetting.enable = true;
      open = true;
      nvidiaSettings = true;
      package = config.boot.kernelPackages.nvidiaPackages.production;
      powerManagement.enable = true;
      powerManagement.finegrained = true;
      prime = {
        offload = { enable = true; enableOffloadCmd = true; };
        amdgpuBusId = cfg.amdgpuBusId;
        nvidiaBusId = cfg.nvidiaBusId;
      };
    };
  };
}
