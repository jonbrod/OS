{ config, lib, ... }:
with lib; let cfg = config.vm.guest-services; in {
  options.vm.guest-services.enable = mkEnableOption "VM-Gast-Dienste (QEMU Guest, SPICE)";
  config = mkIf cfg.enable {
    services.qemuGuest.enable = true;
    services.spice-vdagentd.enable = true;
    services.spice-webdavd.enable = false;
  };
}
