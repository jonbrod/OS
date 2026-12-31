{ config, lib, pkgs, ... }:
let cfg = config.os.nixos.onedrive;
in {
  options.os.nixos.onedrive.enable = lib.mkEnableOption "OneDrive-Client";
  config = lib.mkIf cfg.enable {
    nixpkgs.config.allowUnfree = true;
    environment.systemPackages = [ pkgs.onedrive ];
    services.onedrive.enable = true;
  };
}
