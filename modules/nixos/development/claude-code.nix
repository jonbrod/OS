{ config, lib, pkgs, ... }:
let cfg = config.os.nixos.development.claudeCode;
in {
  options.os.nixos.development.claudeCode.enable = lib.mkEnableOption "Claude Code (NixOS-Paket)";
  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ pkgs.claude-code ];
  };
}
