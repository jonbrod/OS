{...}: {
  imports = [
    ./hyprland
    ./nixvim
    ./fish.nix
    ./packages.nix
    ./git.nix
    ./ssh.nix
    ./kitty.nix
    #./claudeCode.nix
    ./devbox.nix
    ./noctalia.nix
    ./yazi.nix
    ./handy.nix
    ./bluetooth.nix
    #./hermes.nix
  ];
  home.activation.copyWallpaper = ''
    mkdir -p $HOME/Wallpaper
    ln -sfn ${../../assets/Wallpaper}/* $HOME/Wallpaper
  '';
  home.activation.copyShells = ''
    mkdir -p $HOME/shells
    cp -rf ${../../shells}/* $HOME/shells
    chmod -R u+w $HOME/shells
  '';
}
