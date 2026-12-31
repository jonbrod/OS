{ config, lib, pkgs, ... }:
let cfg = config.os.nixos.development.vscode;
in {
  options.os.nixos.development.vscode.enable = lib.mkEnableOption "VS Code";
  config = lib.mkIf cfg.enable {
    nixpkgs.config.allowUnfree = true;
    environment.systemPackages = [ pkgs.vscode ];
  };
}
