{ pkgs, lib, ... }:
{
  # Pakete für Hyprland
  home.packages = with pkgs; [
    wl-clipboard
    ydotool
    hyprpolkitagent
    hyprshot
    hyprshutdown
    hyprpicker
    vanilla-dmz
  ];

  # Hyprland wird vom Greeter über den Session-Eintrag hyprland.desktop
  # gestartet (siehe modules/core/greeter.nix) — ein eigener
  # systemd-User-Service wäre doppelt. Die sessionbezogenen
  # Umgebungsvariablen (XDG_SESSION_TYPE, QT_QPA_PLATFORM, ...)
  # setzt der greetd-Service systemweit.

  # Hyprland-Konfiguration aus einer Lua-Datei einlesen
  # Annahme: Die Datei liegt in `./hyprland.lua` relativ zu dieser Nix-Datei
  xdg.configFile."hypr/hyprland.lua".text = lib.mkAfter (builtins.readFile ./hyprland.lua);
}
