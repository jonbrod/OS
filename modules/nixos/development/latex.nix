{ config, lib, pkgs, ... }:
let cfg = config.os.nixos.development.latex;
in {
  options.os.nixos.development.latex.enable = lib.mkEnableOption "LaTeX";
  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ pkgs.texliveFull pkgs.ltex-ls-plus ];
  };
}
