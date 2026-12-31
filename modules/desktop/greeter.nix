{ config, lib, pkgs, ... }:
let
  cfg = config.os.desktop.greeter;

  mkSessionPackage = s: let
    slug = lib.toLower (builtins.replaceStrings [ " " "/" ] [ "-" "-" ] s.name);
    pkg = pkgs.runCommand "greeter-session-${slug}" { } ''
      mkdir -p $out/share/wayland-sessions
      cat > $out/share/wayland-sessions/${slug}.desktop <<'EOF'
      [Desktop Entry]
      Name=${s.name}
      Comment=${s.comment}
      Exec=${s.command}
      Type=Application
      DesktopNames=${lib.concatStringsSep ";" s.desktopNames}
      EOF
    '';
  in lib.extendDerivation true { providedSessions = [ slug ]; } pkg;
in {
  options.os.desktop.greeter = {
    enable = lib.mkEnableOption "Greeter (greetd + tuigreet)";
    sessions = lib.mkOption {
      type = lib.types.listOf (lib.types.submodule {
        options = {
          name = lib.mkOption { type = lib.types.str; };
          command = lib.mkOption { type = lib.types.str; };
          comment = lib.mkOption { type = lib.types.str; default = ""; };
          desktopNames = lib.mkOption { type = lib.types.listOf lib.types.str; default = []; };
        };
      });
      default = [
        { name = "Hyprland"; command = "start-hyprland"; comment = "Hyprland Wayland Compositor"; desktopNames = [ "Hyprland" ]; }
        { name = "TTY"; command = "/run/current-system/sw/bin/bash --login"; comment = "Textkonsole"; }
      ];
      description = "Im Login-Menü auswählbare Sessions.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.greetd = {
      enable = true;
      useTextGreeter = true;
      settings.default_session = {
        user = "greeter";
        command = lib.concatStringsSep " " [
          "${pkgs.tuigreet}/bin/tuigreet"
          "--time"
          "--remember"
          "--background" "matrix"
          "--sessions" "${config.services.displayManager.sessionData.desktops}/share/wayland-sessions"
          "--xsessions" "${config.services.displayManager.sessionData.desktops}/share/xsessions"
          "--cmd" "start-hyprland"
        ];
      };
    };
    services.displayManager.sessionPackages = map mkSessionPackage cfg.sessions;
    services.seatd.enable = true;
    environment.systemPackages = [ pkgs.greetd pkgs.seatd pkgs.tuigreet ];
    systemd.services.greetd.environment = {
      XKB_DEFAULT_LAYOUT = config.os.keyboard.xkbLayout;
    } // lib.optionalAttrs (config.os.keyboard.xkbVariant != "") {
      XKB_DEFAULT_VARIANT = config.os.keyboard.xkbVariant;
    };
  };
}
