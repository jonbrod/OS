{ config, lib, ... }:
let cfg = config.os.nixos.development.git;
in {
  options.os.nixos.development.git.enable = lib.mkEnableOption "Git (NixOS-Modul)";
  config = lib.mkIf cfg.enable {
    nixpkgs.config.allowUnfree = true;
    programs.git = { enable = true; lfs.enable = true; };
  };
}
