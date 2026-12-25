{...}: {
  boot.loader = {
    systemd-boot.enable = false;
    grub = {
      enable = true;
      efiSupport = true;
      device = "nodev"; # oder /dev/sda behalten, falls Legacy-MBR-Fallback nötig ist
    };
  };
}
