{...}: {
  programs.nixvim = {
    opts = {
      number = true;
      relativenumber = true;
      termguicolors = true;
      expandtab = true;
      shiftwidth = 2;
      tabstop = 2;
      smartindent = true;
      ignorecase = true;
      smartcase = true;
      updatetime = 250;
      signcolumn = "yes";
      splitright = true;
      splitbelow = true;
      scrolloff = 8;
      undofile = true;
    };
  };
}
