{
  pkgs,
  inputs,
  ...
}: {
  programs.nixvim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    colorscheme = "kanagawa";
    nixpkgs.source = inputs.nixpkgs;

    colorschemes.kanagawa = {
      enable = true;
      settings = {
        theme = "wave";
        transparent = false;
        commentStyle = {italic = true;};
        keywordStyle = {italic = true;};
        statementStyle = {bold = true;};
      };
    };

    clipboard = {
      register = "unnamedplus";
      providers.wl-copy.enable = true;
    };

    globals = {
      mapleader = " ";
      maplocalleader = ",";
    };
    # Externe Tools aus Nixpkgs bereitstellen
    extraPackages = with pkgs; [
      alejandra
      ruff
      pyright
      python3Packages.ipython
      ripgrep
      fd
    ];
  };
}
