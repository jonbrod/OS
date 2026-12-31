{ config, lib, ... }:
let
  cfg = config.hardware.gpu;
  bus = cfg.busIds;
  mkDriverFlags = priority: { amdgpu ? false, nvidia ? false, nvidiaPrime ? false, nvidiaAmdHybrid ? false, intel ? false, vmGuest ? false }: {
    drivers.amdgpu.enable = lib.mkOverride priority amdgpu;
    drivers.nvidia.enable = lib.mkOverride priority nvidia;
    drivers.nvidia-prime.enable = lib.mkOverride priority nvidiaPrime;
    drivers.nvidia-amd-hybrid.enable = lib.mkOverride priority nvidiaAmdHybrid;
    drivers.intel.enable = lib.mkOverride priority intel;
    vm.guest-services.enable = lib.mkOverride priority vmGuest;
  };
in {
  options.hardware.gpu = {
    profile = lib.mkOption {
      type = lib.types.enum [ "none" "amd" "intel" "nvidia" "nvidia-prime" "nvidia-amd-hybrid" "vm" ];
      default = "none";
      description = "GPU-/Treiber-Profil dieses Hosts.";
    };
    busIds = {
      amdgpu = lib.mkOption { type = lib.types.nullOr lib.types.str; default = null; example = "PCI:5:0:0"; };
      intel = lib.mkOption { type = lib.types.nullOr lib.types.str; default = null; example = "PCI:0:2:0"; };
      nvidia = lib.mkOption { type = lib.types.nullOr lib.types.str; default = null; example = "PCI:1:0:0"; };
    };
  };

  config = lib.mkMerge [
    (mkDriverFlags 1000 {})
    (lib.mkIf (cfg.profile == "amd") (mkDriverFlags 500 { amdgpu = true; }))
    (lib.mkIf (cfg.profile == "intel") (mkDriverFlags 500 { intel = true; }))
    (lib.mkIf (cfg.profile == "nvidia") (mkDriverFlags 500 { nvidia = true; }))
    (lib.mkIf (cfg.profile == "vm") (mkDriverFlags 500 { vmGuest = true; }))
    (lib.mkIf (cfg.profile == "nvidia-prime") (lib.mkMerge [
      (mkDriverFlags 500 { nvidia = true; nvidiaPrime = true; })
      { drivers.nvidia-prime = { intelBusID = bus.intel; nvidiaBusID = bus.nvidia; }; }
    ]))
    (lib.mkIf (cfg.profile == "nvidia-amd-hybrid") (lib.mkMerge [
      (mkDriverFlags 500 { nvidiaAmdHybrid = true; })
      { drivers.nvidia-amd-hybrid = { amdgpuBusId = bus.amdgpu; nvidiaBusId = bus.nvidia; }; }
    ]))
    {
      assertions = [
        { assertion = cfg.profile != "nvidia-prime" || (bus.intel != null && bus.nvidia != null);
          message = "hardware.gpu.profile = nvidia-prime erfordert busIds.intel und busIds.nvidia."; }
        { assertion = cfg.profile != "nvidia-amd-hybrid" || (bus.amdgpu != null && bus.nvidia != null);
          message = "hardware.gpu.profile = nvidia-amd-hybrid erfordert busIds.amdgpu und busIds.nvidia."; }
      ];
    }
  ];
}
