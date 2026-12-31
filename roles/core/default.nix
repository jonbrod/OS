{ config, lib, ... }:
let cfg = config.roles.core;
in {
  options.roles.core = {
    enable = lib.mkEnableOption "Rolle core (Nix-Grundsystem)";
    git = {
      enable = lib.mkOption { type = lib.types.bool; default = true; };
      userName = lib.mkOption { type = lib.types.str; default = "jonbrod"; };
      userEmail = lib.mkOption { type = lib.types.str; default = "jonathanbrodka@gmail.com"; };
    };
    yazi.enable = lib.mkOption { type = lib.types.bool; default = true; };
    tailscale = {
      enable = lib.mkOption { type = lib.types.bool; default = true; };
      authKeyFile = lib.mkOption { type = lib.types.nullOr lib.types.str; default = null; };
    };
    ssh.enable = lib.mkOption { type = lib.types.bool; default = true; };
    admin = {
      enable = lib.mkOption { type = lib.types.bool; default = true; };
      username = lib.mkOption { type = lib.types.str; default = "admin"; };
      authorizedKeys = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJVXttq9k1niasz022F62ipMWAcw/IW8DTllR6xQdvn2 jonbrod@laptop" ];
      };
    };
    locale = lib.mkOption { type = lib.types.str; default = "de_DE.UTF-8"; };
    timeZone = lib.mkOption { type = lib.types.str; default = "Europe/Berlin"; };
    consoleKeyMap = lib.mkOption { type = lib.types.str; default = "de-latin1"; };
    xkbLayout = lib.mkOption { type = lib.types.str; default = "de"; };
    tsHost = lib.mkOption { type = lib.types.nullOr lib.types.str; default = null; };
    extraPackages = lib.mkOption { type = lib.types.listOf lib.types.package; default = []; };
  };

  config = lib.mkIf cfg.enable {
    os.tsHost = lib.mkIf (cfg.tsHost != null) (lib.mkDefault cfg.tsHost);
    os.nix.enable = lib.mkDefault true;
    os.system.enable = lib.mkDefault true;
    os.network.enable = lib.mkDefault true;
    os.security.enable = lib.mkDefault true;
    os.basePackages.enable = lib.mkDefault true;
    os.basePackages.packages = lib.mkDefault cfg.extraPackages;

    os.git.enable = lib.mkDefault cfg.git.enable;
    os.git.userName = lib.mkDefault cfg.git.userName;
    os.git.userEmail = lib.mkDefault cfg.git.userEmail;
    os.yazi.enable = lib.mkDefault cfg.yazi.enable;

    os.localization.enable = lib.mkDefault true;
    os.localization.locale = lib.mkDefault cfg.locale;
    os.localization.timeZone = lib.mkDefault cfg.timeZone;

    os.keyboard.enable = lib.mkDefault true;
    os.keyboard.consoleKeyMap = lib.mkDefault cfg.consoleKeyMap;
    os.keyboard.xkbLayout = lib.mkDefault cfg.xkbLayout;

    os.tailscale.enable = lib.mkDefault cfg.tailscale.enable;
    os.tailscale.authKeyFile = lib.mkDefault cfg.tailscale.authKeyFile;
    os.ssh.enable = lib.mkDefault cfg.ssh.enable;

    os.users.admin.enable = lib.mkDefault cfg.admin.enable;
    os.users.admin.username = lib.mkDefault cfg.admin.username;
    os.users.admin.authorizedKeys = lib.mkDefault cfg.admin.authorizedKeys;
  };
}
