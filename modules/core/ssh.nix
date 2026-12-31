{ config, lib, ... }:
let cfg = config.os.ssh;
in {
  options.os.ssh = {
    enable = lib.mkEnableOption "OpenSSH-Server";
    openFirewall = lib.mkOption { type = lib.types.bool; default = true; };
    passwordAuthentication = lib.mkOption { type = lib.types.bool; default = false; };
    permitRootLogin = lib.mkOption { type = lib.types.str; default = "prohibit-password"; };
  };

  config = lib.mkIf cfg.enable {
    services.openssh = {
      enable = true;
      openFirewall = cfg.openFirewall;
      settings = {
        PermitRootLogin = cfg.permitRootLogin;
        PasswordAuthentication = cfg.passwordAuthentication;
      };
    };
  };
}
