{ config, lib, ... }:
let cfg = config.os.users.admin;
in {
  options.os.users.admin = {
    enable = lib.mkEnableOption "Admin-Benutzer (Systembenutzer)";
    username = lib.mkOption { type = lib.types.str; default = "admin"; };
    description = lib.mkOption { type = lib.types.str; default = "Admin"; };
    extraGroups = lib.mkOption { type = lib.types.listOf lib.types.str; default = [ "wheel" "networkmanager" ]; };
    authorizedKeys = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJVXttq9k1niasz022F62ipMWAcw/IW8DTllR6xQdvn2 jonbrod@laptop"
      ];
    };
    passwordlessSudo = lib.mkOption { type = lib.types.bool; default = true; };
  };

  config = lib.mkIf cfg.enable {
    users.mutableUsers = true;
    security.sudo.wheelNeedsPassword = !cfg.passwordlessSudo;
    users.users.${cfg.username} = {
      isNormalUser = true;
      description = cfg.description;
      extraGroups = cfg.extraGroups;
      openssh.authorizedKeys.keys = cfg.authorizedKeys;
    };
    users.users.root.openssh.authorizedKeys.keys = cfg.authorizedKeys;
  };
}
