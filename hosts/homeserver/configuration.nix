{ config, lib, pkgs, inputs, ... }:
{
  roles.core.enable = true;

  # SSH-Zugang wie im alten NixOS-Homeserver (jonbrod@laptop + karli@Karls-Surface)
  roles.core.admin.authorizedKeys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJVXttq9k1niasz022F62ipMWAcw/IW8DTllR6xQdvn2 jonbrod@laptop"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMH2S3ZA0agXgsNM8RWJ1JvJrfe2Bq00Zc2mQwmjhAjX karli@Karls-Surface"
  ];

  hardware.gpu.profile = "nvidia";
  hardware.nvidia.package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
  hardware.nvidia.open = false;
  nixpkgs.config.cudaSupport = true;
  _module.args.cudaPackages = pkgs.cudaPackages_12_9;

  imports = [
    ./hermes
    ./inference.nix
  ];

  # Module aus dem alten NixOS-Homeserver
  os.git.lfs = true;
  os.nixos.development.docker.enable = true;
  os.nixos.development.direnv.enable = true;
  os.nixos.development.utils.enable = true;

  os.nixos.minecraft.enable = true;
  os.nixos.minecraft.owner = "admin";

  services.pi-hole.enable = true;
  services.pi-hole.dataDir = "/mnt/pihole";
  services.pi-hole.revServers = [
    { subnet = "192.168.42.0/24"; router = "192.168.42.1"; }
  ];

  services.homelab-backup.enable = true;
}
