{ config, lib, ... }:
let cfg = config.os.nixos.remoteDesktop;
in {
  options.os.nixos.remoteDesktop.enable = lib.mkEnableOption "XRDP Remote Desktop";
  config = lib.mkIf cfg.enable {
    services.xrdp = { enable = true; openFirewall = true; defaultWindowManager = "startplasma-x11"; };
  };
}
