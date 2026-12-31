{...}: {
  imports = [
    ./pyright.nix
    ./nixd.nix
  ];

  programs.nixvim.plugins.lsp = {
    enable = true;
    servers = {
      ruff.enable = true;
    };
  };
}
