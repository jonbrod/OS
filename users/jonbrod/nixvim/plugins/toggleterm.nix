{...}: {
  programs.nixvim.plugins.toggleterm = {
    enable = true;
    settings = {
      open_mapping = "[[<leader>tt]]";
      direction = "float";
      float_opts.border = "curved";
    };
  };
}
