{
  config,
  lib,
  ...
}: let
  cfg = config.hardware.gpu;
  bus = cfg.busIds;

  # Hilfsfunktion: alle Treiber-Toggles sauber auf eine Priorität legen
  mkDriverFlags = {
    amdgpu ? false,
    nvidia ? false,
    nvidiaPrime ? false,
    nvidiaAmdHybrid ? false,
    intel ? false,
    vmGuest ? false,
  }: {
    drivers.amdgpu.enable = lib.mkOverride 900 amdgpu;
    drivers.nvidia.enable = lib.mkOverride 900 nvidia;
    drivers.nvidia-prime.enable = lib.mkOverride 900 nvidiaPrime;
    drivers.nvidia-amd-hybrid.enable = lib.mkOverride 900 nvidiaAmdHybrid;
    drivers.intel.enable = lib.mkOverride 900 intel;
    vm.guest-services.enable = lib.mkOverride 900 vmGuest;
  };
in {
  options.hardware.gpu = {
    profile = lib.mkOption {
      type = lib.types.enum [
        "none"
        "amd"
        "intel"
        "nvidia"
        "nvidia-prime"
        "nvidia-amd-hybrid"
        "vm"
      ];
      default = "none";
      description = "Aktives GPU-/Treiber-Profil für diesen Host.";
    };

    busIds = {
      amdgpu = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "PCI:5:0:0";
        description = "PCI-Bus-ID für AMD GPU (Hybrid-Offload).";
      };
      intel = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "PCI:0:2:0";
        description = "PCI-Bus-ID für Intel iGPU (PRIME).";
      };
      nvidia = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "PCI:1:0:0";
        description = "PCI-Bus-ID für NVIDIA GPU.";
      };
    };
  };

  config = lib.mkMerge [
    # Basis: alles aus, falls nichts gewählt
    (mkDriverFlags {})

    (lib.mkIf (cfg.profile == "amd") (mkDriverFlags {amdgpu = true;}))
    (lib.mkIf (cfg.profile == "intel") (mkDriverFlags {intel = true;}))
    (lib.mkIf (cfg.profile == "nvidia") (mkDriverFlags {nvidia = true;}))
    (lib.mkIf (cfg.profile == "vm") (mkDriverFlags {vmGuest = true;}))

    (lib.mkIf (cfg.profile == "nvidia-prime") (lib.mkMerge [
      (mkDriverFlags {
        nvidia = true;
        nvidiaPrime = true;
      })
      {
        drivers.nvidia-prime = {
          intelBusID = cfg.busIds.intel;
          nvidiaBusID = cfg.busIds.nvidia;
        };
      }
    ]))

    (lib.mkIf (cfg.profile == "nvidia-amd-hybrid") (lib.mkMerge [
      (mkDriverFlags {nvidiaAmdHybrid = true;})
      {
        drivers.nvidia-amd-hybrid = {
          amdgpuBusId = cfg.busIds.amdgpu;
          nvidiaBusId = cfg.busIds.nvidia;
        };
      }
    ]))

    {
      assertions = [
        {
          assertion = (cfg.profile != "nvidia-prime") || (bus.intel != null && bus.nvidia != null);
          message = "hardware.gpu.profile = \"nvidia-prime\" erfordert busIds.intel und busIds.nvidia.";
        }
        {
          assertion = (cfg.profile != "nvidia-amd-hybrid") || (bus.amdgpu != null && bus.nvidia != null);
          message = "hardware.gpu.profile = \"nvidia-amd-hybrid\" erfordert busIds.amdgpu und busIds.nvidia.";
        }
      ];
    }
  ];
}
