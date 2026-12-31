{
    pkgs,
    ...
}: {
    imports = [
        ./git.nix
        ./packages.nix
        ./hyprland
        ./services.nix
        ./ssh.nix
        ./kitty.nix
        ./claudeCode.nix
    ];

    home.activation.copyWallpaper = ''
        mkdir -p $HOME/Wallpaper
        ln -sfn ${../../assets/Wallpaper}/* $HOME/Wallpaper
    '';
}