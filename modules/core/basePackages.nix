{ config, lib, pkgs, ... }:
let cfg = config.os.basePackages;
in {
  options.os.basePackages = {
    enable = lib.mkEnableOption "Basis-Pakete";
    packages = lib.mkOption { type = lib.types.listOf lib.types.package; default = []; };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      zip unzip
      btop yazi
      ripgrep fd jq curl wget
      git lazygit openssh
      neovim
      parted gptfdisk
      brightnessctl
      grim slurp
    ] ++ cfg.packages;
  };
}
