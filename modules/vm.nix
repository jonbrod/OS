{ config, lib, ... }:
let cfg = config.os.vm;
in {
  options.os.vm = {
    diskDir = lib.mkOption {
      type = lib.types.str;
      default = "/home/jonbrod/vms";
      description = "Verzeichnis für die persistenten VM-Disk-Images.";
    };
    diskImage = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = "${cfg.diskDir}/${config.networking.hostName}.qcow2";
      description = "Pfad zum Disk-Image der Test-VM (bleibt über Builds erhalten).";
    };
  };

  # Wird von `nixos-rebuild build-vm` über virtualisation.vmVariant angewendet.
  # Kein eigener VM-Host: jede reale Host-Konfiguration bleibt unverändert testbar.
  config = {
    virtualisation.vmVariant = {
      hardware.gpu.profile = lib.mkForce "vm";
      boot.loader.systemd-boot.enable = lib.mkForce false;
      boot.loader.grub.enable = lib.mkForce false;
      services.tailscale.enable = lib.mkForce false;
      hardware.nvidia-container-toolkit.enable = lib.mkForce false;
      virtualisation = {
        memorySize = 4096;
        diskSize = 20000;
        cores = 2;
        graphics = true;
        diskImage = lib.mkForce cfg.diskImage;
      };
    };
  };
}
