{ config, lib, pkgs, ... }:
{
  # Minimaler Live-Stick: gleiche Basis wie alle anderen Hosts über die core-Rolle.
  roles.core.enable = true;

  # ISO-Dateiname (früher isoImage.isoName)
  image.fileName = "nixos-minimal.iso";

  # Live-System soll direkt per SSH/Colmena erreichbar sein.
  # admin-Benutzer, SSH-Key, passwortloses sudo, OpenSSH, NetworkManager,
  # Tailscale, Locale/Keymap, Git und Yazi kommen aus roles.core.

  # Zusätzliche Werkzeuge für Installation/Partitionierung im Live-System
  environment.systemPackages = with pkgs; [
    parted
    gptfdisk
    btop
    git
    yazi
  ];
}
