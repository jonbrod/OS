{ config, lib, ... }:
let cfg = config.os.nix;
in {
  options.os.nix = {
    enable = lib.mkEnableOption "Nix-Grundeinstellungen";
    allowUnfree = lib.mkOption { type = lib.types.bool; default = true; };
    nixLd = lib.mkOption { type = lib.types.bool; default = true; };
    autoOptimiseStore = lib.mkOption { type = lib.types.bool; default = true; };
  };

  config = lib.mkIf cfg.enable {
    nixpkgs.config.allowUnfree = cfg.allowUnfree;
    nix.settings = {
      experimental-features = [ "nix-command" "flakes" ];
      auto-optimise-store = cfg.autoOptimiseStore;
      download-buffer-size = 200000000;
    };
    programs.nix-ld.enable = cfg.nixLd;
  };
}
