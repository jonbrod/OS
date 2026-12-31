{ config, lib, pkgs, ... }:
let cfg = config.os.nixos.gaming.steam;
in {
  options.os.nixos.gaming.steam.enable = lib.mkEnableOption "Steam + Gamescope + Gamemode";
  config = lib.mkIf cfg.enable {
    programs.steam = {
      enable = true;
      remotePlay.openFirewall = true;
      localNetworkGameTransfers.openFirewall = true;
      dedicatedServer.openFirewall = false;
      extraCompatPackages = [ pkgs.proton-ge-bin ];
      gamescopeSession.enable = true;
    };
    programs.gamescope = { enable = true; capSysNice = true; };
    programs.gamemode.enable = true;
    hardware.steam-hardware.enable = true;
    environment.systemPackages = with pkgs; [ mangohud protonup-qt ];
  };
}
