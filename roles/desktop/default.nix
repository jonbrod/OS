{ config, lib, ... }:
let cfg = config.roles.desktop;
in {
  options.roles.desktop = {
    enable = lib.mkEnableOption "Rolle desktop (Hyprland/Home-Manager)";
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
      description = "Auswählbare Login-Sessions.";
    };
    audio.enable = lib.mkOption { type = lib.types.bool; default = true; };
    bluetooth.enable = lib.mkOption { type = lib.types.bool; default = true; };
    claudeCode.enable = lib.mkOption { type = lib.types.bool; default = false; };
    docker = {
      enable = lib.mkOption { type = lib.types.bool; default = true; };
      users = lib.mkOption { type = lib.types.listOf lib.types.str; default = [ "jonbrod" "NDRfragt" ]; };
    };
    graphics = {
      enable = lib.mkOption { type = lib.types.bool; default = true; };
      cudaSupport = lib.mkOption { type = lib.types.bool; default = false; };
    };
    greeter.enable = lib.mkOption { type = lib.types.bool; default = true; };
    hotspot.enable = lib.mkOption { type = lib.types.bool; default = true; };
    hyprland.enable = lib.mkOption { type = lib.types.bool; default = true; };
    power.enable = lib.mkOption { type = lib.types.bool; default = true; };
    session.enable = lib.mkOption { type = lib.types.bool; default = true; };
    tools.enable = lib.mkOption { type = lib.types.bool; default = true; };
    users = {
      enable = lib.mkOption { type = lib.types.bool; default = true; };
      enableJonbrod = lib.mkOption { type = lib.types.bool; default = true; };
      enableNDRfragt = lib.mkOption { type = lib.types.bool; default = true; };
    };
    virtualisation.enable = lib.mkOption { type = lib.types.bool; default = true; };
    euroOffice.enable = lib.mkOption { type = lib.types.bool; default = true; };

    # Optionale Module aus dem alten NixOS-Repo
    nixos = {
      firefox.enable = lib.mkOption { type = lib.types.bool; default = false; };
      onedrive.enable = lib.mkOption { type = lib.types.bool; default = false; };
      plasma.enable = lib.mkOption { type = lib.types.bool; default = false; };
      development = {
        git.enable = lib.mkOption { type = lib.types.bool; default = false; };
        docker.enable = lib.mkOption { type = lib.types.bool; default = false; };
        direnv.enable = lib.mkOption { type = lib.types.bool; default = false; };
        utils.enable = lib.mkOption { type = lib.types.bool; default = false; };
        vscode.enable = lib.mkOption { type = lib.types.bool; default = false; };
        claudeCode.enable = lib.mkOption { type = lib.types.bool; default = false; };
        latex.enable = lib.mkOption { type = lib.types.bool; default = false; };
      };
      gaming = {
        discord.enable = lib.mkOption { type = lib.types.bool; default = false; };
        steam.enable = lib.mkOption { type = lib.types.bool; default = false; };
      };
      remoteDesktop.enable = lib.mkOption { type = lib.types.bool; default = false; };
    };
  };

  config = lib.mkIf cfg.enable {
    os.desktop.audio.enable = lib.mkDefault cfg.audio.enable;
    os.desktop.bluetooth.enable = lib.mkDefault cfg.bluetooth.enable;
    os.desktop.claudeCode.enable = lib.mkDefault cfg.claudeCode.enable;
    os.desktop.docker.enable = lib.mkDefault cfg.docker.enable;
    os.desktop.docker.users = lib.mkDefault cfg.docker.users;
    os.desktop.graphics.enable = lib.mkDefault cfg.graphics.enable;
    os.desktop.graphics.cudaSupport = lib.mkDefault cfg.graphics.cudaSupport;
    os.desktop.greeter.enable = lib.mkDefault cfg.greeter.enable;
    os.desktop.greeter.sessions = lib.mkDefault cfg.sessions;
    os.desktop.hotspot.enable = lib.mkDefault cfg.hotspot.enable;
    os.desktop.hyprland.enable = lib.mkDefault cfg.hyprland.enable;
    os.desktop.power.enable = lib.mkDefault cfg.power.enable;
    os.desktop.session.enable = lib.mkDefault cfg.session.enable;
    os.desktop.tools.enable = lib.mkDefault cfg.tools.enable;
    os.users.jonbrod.enable = lib.mkDefault cfg.users.enableJonbrod;
    os.users.ndrfragt.enable = lib.mkDefault cfg.users.enableNDRfragt;
    os.desktop.virtualisation.enable = lib.mkDefault cfg.virtualisation.enable;
    os.euroOffice.enable = lib.mkDefault cfg.euroOffice.enable;

    os.nixos.firefox.enable = lib.mkDefault cfg.nixos.firefox.enable;
    os.nixos.onedrive.enable = lib.mkDefault cfg.nixos.onedrive.enable;
    os.nixos.desktop.plasma.enable = lib.mkDefault cfg.nixos.plasma.enable;
    os.nixos.development.git.enable = lib.mkDefault cfg.nixos.development.git.enable;
    os.nixos.development.docker.enable = lib.mkDefault cfg.nixos.development.docker.enable;
    os.nixos.development.direnv.enable = lib.mkDefault cfg.nixos.development.direnv.enable;
    os.nixos.development.utils.enable = lib.mkDefault cfg.nixos.development.utils.enable;
    os.nixos.development.vscode.enable = lib.mkDefault cfg.nixos.development.vscode.enable;
    os.nixos.development.claudeCode.enable = lib.mkDefault cfg.nixos.development.claudeCode.enable;
    os.nixos.development.latex.enable = lib.mkDefault cfg.nixos.development.latex.enable;
    os.nixos.gaming.discord.enable = lib.mkDefault cfg.nixos.gaming.discord.enable;
    os.nixos.gaming.steam.enable = lib.mkDefault cfg.nixos.gaming.steam.enable;
    os.nixos.remoteDesktop.enable = lib.mkDefault cfg.nixos.remoteDesktop.enable;
  };
}
