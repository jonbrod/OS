{...}: {
  imports = [
    ./lsp
    ./iron.nix
    ./oil.nix
    ./treesitter.nix
    ./blink-cmp.nix
    ./conform-nvim.nix
    ./gitsigns.nix
    ./toggleterm.nix
    ./telescope.nix
  ];

  programs.nixvim.plugins = {
    which-key.enable = true;
    rustaceanvim.enable = true;
    direnv.enable = true;
    render-markdown.enable = true;
    friendly-snippets.enable = true;
  };
}
