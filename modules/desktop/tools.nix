{ config, lib, pkgs, ... }:
let cfg = config.os.desktop.tools;
in {
  options.os.desktop.tools = {
    enable = lib.mkEnableOption "Desktop-Werkzeuge";
    extraPackages = lib.mkOption { type = lib.types.listOf lib.types.package; default = []; };
  };
  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [ btop git yazi ripgrep fd jq curl wget openssh ] ++ cfg.extraPackages;
  };
}
