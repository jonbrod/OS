{ config, lib, pkgs, ... }:
let cfg = config.os.desktop.virtualisation;
in {
  options.os.desktop.virtualisation.enable = lib.mkEnableOption "Virtualisierung (libvirt/QEMU/SPICE)";
  config = lib.mkIf cfg.enable {
    programs.virt-manager.enable = true;
    virtualisation.libvirtd = {
      enable = true;
      qemu.vhostUserPackages = [ pkgs.virtiofsd ];
    };
    virtualisation.spiceUSBRedirection.enable = true;
    networking.firewall.trustedInterfaces = [ "virbr0" ];
  };
}
