{
  pkgs,
  lib,
  inputs,
  ...
}: {
  # Pakete für Hyprland
  home.packages = with pkgs; [
    wl-clipboard
    ydotool
    hyprpolkitagent # zeigt Passwort anfragen von Programmen an
    hyprshot
    hyprshutdown
    hyprpicker
    vanilla-dmz
  ];
  # Mauszeiger-Theme systemweit für GTK, Qt und Hyprland setzen
  home.pointerCursor = {
    enable = true;
    package = pkgs.vanilla-dmz;
    name = "Vanilla-DMZ";
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };

  # Polkit-Agent als User-Service (oder alternativ via exec-once in hyprland.lua)
  services.hyprpolkitagent.enable = true;

  wayland.windowManager.hyprland = {
    enable = true;
    systemd.enable = false;
    plugins = [
      # Hyprspace gegen dieselbe nixpkgs-Hyprland bauen, die der Host auch
      # ausführt — das Plugin verlinkt gegen Hyprland und muss zur Version
      # des laufenden Compositors passen.
      (inputs.Hyprspace.packages.${pkgs.stdenv.hostPlatform.system}.Hyprspace.overrideAttrs (_: {
        nativeBuildInputs = pkgs.hyprland.nativeBuildInputs;
        buildInputs = [pkgs.hyprland] ++ pkgs.hyprland.buildInputs;
      }))
    ];
    # Verhindert die Warnung, weil Home Manager hier eine Config-Option sieht
  };

  # Hyprland-Konfiguration aus einer Lua-Datei einlesen
  xdg.configFile."hypr/hyprland.lua".text = lib.mkAfter (builtins.readFile ./hyprland.lua);
}
