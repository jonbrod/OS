{ 
    pkgs,
    host,
    ...
}: {
    home.packages = with pkgs; [
        vscode
        git
        kitty
        
        brave
        firefox

        python3

        direnv
        nix-direnv

        shotman
    ];
}