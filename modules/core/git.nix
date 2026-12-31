{ config, lib, ... }:
let cfg = config.os.git;
in {
  options.os.git = {
    enable = lib.mkEnableOption "Git-Systemkonfiguration";
    userName = lib.mkOption { type = lib.types.str; default = "jonbrod"; };
    userEmail = lib.mkOption { type = lib.types.str; default = "jonathanbrodka@gmail.com"; };
    lfs = lib.mkOption { type = lib.types.bool; default = false; };
  };

  config = lib.mkIf cfg.enable {
    programs.git = {
      enable = true;
      lfs.enable = cfg.lfs;
      config = {
        user = {
          name = cfg.userName;
          email = cfg.userEmail;
        };
      };
    };
  };
}
