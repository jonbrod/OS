{ config, lib, inputs, ... }:
let cfg = config.os.nixos.development.direnv;
in {
  options.os.nixos.development.direnv.enable = lib.mkEnableOption "direnv (NixOS-Modul)";
  config = lib.mkIf cfg.enable {
    programs.direnv = { enable = true; nix-direnv.enable = true; };
    nix = {
      registry.nixpkgs.flake = inputs.nixpkgs;
      nixPath = [ "nixpkgs=${inputs.nixpkgs}" ];
    };
  };
}
