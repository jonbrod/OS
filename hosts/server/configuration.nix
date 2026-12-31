{ config, lib, ... }: {
  roles.core.enable = true;
  roles.smartGrow.enable = true;
  roles.medienServer.enable = true;

  os.tsHost = lib.mkDefault "server.tailb8dd11.ts.net";
  hardware.gpu.profile = "none";

  # Aus dem alten NixOS-Repo übernommene Dienste, die auf dem Server laufen sollen
  roles.smartGrow.nixos.pi-hole.enable = lib.mkDefault true;
  roles.smartGrow.nixos.searxng.enable = lib.mkDefault true;
  roles.smartGrow.nixos.minecraft.enable = lib.mkDefault true;

  # Beispiel für die medienServer-Spiegelung: Syncthing-IDs der weiteren Geräte eintragen
  # roles.medienServer.mirror.devices = [
  #   { id = "AAAA-BBBB-..."; name = "server2"; addresses = [ "dynamic" ]; }
  # ];
  #
  # Optionales lokales RAID (2 Platten -> RAID1, ab 3 -> RAID5):
  # roles.medienServer.raid = {
  #   enable = true;
  #   devices = [ "/dev/disk/by-id/..." "/dev/disk/by-id/..." ];
  #   mountPoint = "/mnt/media";
  # };
}
