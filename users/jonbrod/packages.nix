{pkgs, ...}: {
  home.packages = with pkgs; [
    vscode
    discord-ptb
    prismlauncher
    git
    steam

    firefox
    freecad

    kitty

    python3

    direnv
    nix-direnv

    cliamp

    whatsapp-electron
    vlc

    bespokesynth-with-vst2
  ];

  programs = {
    thunderbird.enable = true;
    direnv = {
      enable = true;
      enableFishIntegration = true; # see note on other shells below
      nix-direnv.enable = true;
    };
  };

  home = {
    sessionPath = ["/home/jonbrod/.bin"];
  };
}
