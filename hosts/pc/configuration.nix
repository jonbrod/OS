{ config, lib, ... }: {
  roles.core.enable = true;
  roles.desktop.enable = true;

  hardware.gpu.profile = "intel";
}
