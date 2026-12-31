{ config, lib, pkgs, ... }:
let
  cfg = config.os.desktop.claudeCode;
  claude-code = pkgs.writeShellScriptBin "claude" ''
    exec ${pkgs.nodejs_22}/bin/npx -y @anthropic-ai/claude-code@latest "$@"
  '';
in {
  options.os.desktop.claudeCode.enable = lib.mkEnableOption "Claude Code CLI";
  config = lib.mkIf cfg.enable {
    programs.nix-ld = {
      enable = true;
      libraries = with pkgs; [ stdenv.cc.cc.lib zlib ];
    };
    environment.systemPackages = [ claude-code pkgs.nodejs_22 pkgs.git pkgs.ripgrep pkgs.fd pkgs.curl pkgs.jq ];
  };
}
