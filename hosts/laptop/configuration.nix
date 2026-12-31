{ config, lib, ... }: {
  roles.core.enable = true;
  roles.desktop.enable = true;

  hardware.gpu.profile = "nvidia-prime";
  hardware.gpu.busIds.intel = "PCI:1:0:0";
  hardware.gpu.busIds.nvidia = "PCI:1:0:0";
}
