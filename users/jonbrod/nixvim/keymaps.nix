{...}: {
  programs.nixvim = {
    keymaps = [
      {
        mode = "n";
        key = "<leader>mr";
        action = "<cmd>RenderMarkdown toggle<CR>";
        options.desc = "Markdown-Rendering umschalten";
      }
      {
        mode = "n";
        key = "-";
        action = "<cmd>Oil<CR>";
        options.desc = "Übergeordnetes Verzeichnis mit Oil öffnen";
      }
      {
        mode = "n";
        key = "<leader>-";
        action = "<cmd>Oil --float<CR>";
        options.desc = "Oil im schwebenden Fenster öffnen";
      }
      # Standard-Neovim-Terminal im horizontalen Split öffnen
      {
        mode = "n";
        key = "<leader>th";
        action = "<cmd>split | term<CR>";
        options.desc = "Neovim-Terminal unten öffnen";
      }
      # Im vertikalen Split öffnen
      {
        mode = "n";
        key = "<leader>tv";
        action = "<cmd>vsplit | term<CR>";
        options.desc = "Neovim-Terminal rechts öffnen";
      }
      # Im Terminal-Modus leichter wieder in den Normal-Modus wechseln
      {
        mode = "t";
        key = "<Esc><Esc>";
        action = "<C-\\><C-n>";
        options.desc = "Terminal-Modus verlassen";
      }
      # Fenster & Suche löschen
      {
        mode = "n";
        key = "<Esc>";
        action = "<cmd>nohlsearch<CR>";
        options.desc = "Such-Highlighting entfernen";
      }
      {
        mode = "n";
        key = "<leader>h";
        action = "<C-w>h";
        options.desc = "Linkes Fenster";
      }
      {
        mode = "n";
        key = "<leader>j";
        action = "<C-w>j";
        options.desc = "Unteres Fenster";
      }
      {
        mode = "n";
        key = "<leader>k";
        action = "<C-w>k";
        options.desc = "Oberes Fenster";
      }
      {
        mode = "n";
        key = "<leader>l";
        action = "<C-w>l";
        options.desc = "Rechtes Fenster";
      }

      # Telescope
      {
        mode = "n";
        key = "<leader>ff";
        action = "<cmd>Telescope find_files<CR>";
        options.desc = "Dateien suchen";
      }
      {
        mode = "n";
        key = "<leader>fg";
        action = "<cmd>Telescope live_grep<CR>";
        options.desc = "Im Projekt suchen (grep)";
      }
      {
        mode = "n";
        key = "<leader>fb";
        action = "<cmd>Telescope buffers<CR>";
        options.desc = "Offene Buffer suchen";
      }
      {
        mode = "n";
        key = "<leader>fs";
        action = "<cmd>Telescope lsp_document_symbols<CR>";
        options.desc = "Symbole in Datei suchen";
      }

      # LSP & Diagnostics
      {
        mode = "n";
        key = "gd";
        action = "<cmd>lua vim.lsp.buf.definition()<CR>";
        options.desc = "Zur Definition springen";
      }
      {
        mode = "n";
        key = "gr";
        action = "<cmd>lua vim.lsp.buf.references()<CR>";
        options.desc = "Referenzen anzeigen";
      }
      {
        mode = "n";
        key = "K";
        action = "<cmd>lua vim.lsp.buf.hover()<CR>";
        options.desc = "Dokumentation / Hover";
      }
      {
        mode = "n";
        key = "<leader>rn";
        action = "<cmd>lua vim.lsp.buf.rename()<CR>";
        options.desc = "Symbol umbenennen";
      }
      {
        mode = "n";
        key = "<leader>ca";
        action = "<cmd>lua vim.lsp.buf.code_action()<CR>";
        options.desc = "Code Actions";
      }
      {
        mode = "n";
        key = "<leader>d";
        action = "<cmd>lua vim.diagnostic.open_float()<CR>";
        options.desc = "Diagnose-Details anzeigen";
      }

      # Rustaceanvim (Rust)
      {
        mode = "n";
        key = "<leader>rr";
        action = "<cmd>RustLsp runnables<CR>";
        options.desc = "Rust Runnables (main/tests)";
      }
      {
        mode = "n";
        key = "<leader>re";
        action = "<cmd>RustLsp expandMacro<CR>";
        options.desc = "Rust Macro expandieren";
      }

      # Gitsigns
      {
        mode = "n";
        key = "<leader>gp";
        action = "<cmd>Gitsigns preview_hunk<CR>";
        options.desc = "Git-Hunk Vorschau";
      }
      {
        mode = "n";
        key = "<leader>gs";
        action = "<cmd>Gitsigns stage_hunk<CR>";
        options.desc = "Git-Hunk stagen";
      }

      # REPL & Schnelle Projekt-Terminals
      {
        mode = "n";
        key = "<leader>ro";
        action = "<cmd>IronRepl<CR>";
        options.desc = "REPL für aktuellen Dateityp öffnen";
      }
      {
        mode = "n";
        key = "<leader>rf";
        action = "<cmd>IronFocus<CR>";
        options.desc = "Fokus auf REPL legen";
      }
      {
        mode = "n";
        key = "<leader>cr";
        action = "<cmd>TermExec cmd='cargo run'<CR>";
        options.desc = "cargo run im Terminal ausführen";
      }
      {
        mode = "n";
        key = "<leader>ct";
        action = "<cmd>TermExec cmd='cargo test'<CR>";
        options.desc = "cargo test im Terminal ausführen";
      }
    ];
  };
}
