{ config, lib, ... }:
let cfg = config.os.nixos.desktop.sound;
in {
  options.os.nixos.desktop.sound.enable = lib.mkEnableOption "PipeWire (NixOS-Desktop-Modul)";
  config = lib.mkIf cfg.enable {
    services.pulseaudio.enable = false;
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true; alsa.enable = true; alsa.support32Bit = true;
      pulse.enable = true; jack.enable = true;
    };
  };
}
