{lib, ...}: {
  programs.nixvim.plugins.iron = {
    enable = true;
    settings = {
      config = {
        scratch_repl = true;
        repl_definition = {
          python = {
            command = lib.generators.mkLuaInline ''
              function()
                local venv = vim.env.VIRTUAL_ENV
                if venv and vim.fn.executable(venv .. "/bin/ipython") == 1 then
                  return { venv .. "/bin/ipython", "--no-autoindent" }
                elseif venv and vim.fn.executable(venv .. "/bin/python") == 1 then
                  return { venv .. "/bin/python" }
                end

                local local_venv = vim.fn.getcwd() .. "/.venv"
                if vim.fn.executable(local_venv .. "/bin/ipython") == 1 then
                  return { local_venv .. "/bin/ipython", "--no-autoindent" }
                elseif vim.fn.executable(local_venv .. "/bin/python") == 1 then
                  return { local_venv .. "/bin/python" }
                end

                return { "ipython", "--no-autoindent" }
              end
            '';
          };
          nix = {
            command = [
              "nix"
              "repl"
            ];
          };
        };
        repl_open_cmd = "vertical botright 80 split";
      };
      keymaps = {
        send_motion = "<leader>sc";
        visual_send = "<leader>sc";
        send_file = "<leader>sf";
        send_line = "<leader>sl";
        cr = "<leader>s<cr>";
        interrupt = "<leader>s<space>";
        exit = "<leader>sq";
        clear = "<leader>cl";
      };
    };
  };
}
