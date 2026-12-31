{ config, lib, pkgs, ... }:
let cfg = config.os.yazi;
in {
  options.os.yazi = {
    enable = lib.mkEnableOption "Yazi Dateimanager";
    extraPackages = lib.mkOption { type = lib.types.listOf lib.types.package; default = with pkgs; [ ffmpeg unar p7zip jq fd ripgrep fzf zoxide ]; };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ pkgs.yazi ] ++ cfg.extraPackages;
  };
}
