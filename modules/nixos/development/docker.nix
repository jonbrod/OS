{ config, lib, pkgs, ... }:
let cfg = config.os.nixos.development.docker;
in {
  options.os.nixos.development.docker.enable = lib.mkEnableOption "Docker (NixOS-Modul)";
  config = lib.mkIf cfg.enable {
    nixpkgs.config.allowUnfree = true;
    environment.systemPackages = [ pkgs.docker ];
    virtualisation.docker.enable = true;
    virtualisation.oci-containers.backend = lib.mkDefault "docker";
    hardware.nvidia-container-toolkit.enable = true;
    networking.firewall.trustedInterfaces = [ "docker0" ];
  };
}
