{pkgs, ...}: {
  programs.fish = {
    enable = true;

    # Optional: Begrüßungstext deaktivieren
    interactiveShellInit = ''
      set fish_greeting
    '';

    # Deine gewohnten Aliase
    shellAliases = {
      ll = "ls -la";
      update = "sudo nixos-rebuild switch --flake ~/git/OS";
    };

    # Optional: Beliebte Plugins direkt aus nixpkgs
    plugins = [
      {
        name = "fzf-fish";
        src = pkgs.fishPlugins.fzf-fish.src;
      }
      {
        name = "autopair";
        src = pkgs.fishPlugins.autopair.src;
      }
    ];
  };

  # Tipp: Falls du Tools wie zoxide, starship oder direnv nutzt,
  # reicht bei allen jeweils: enableFishIntegration = true;
}
