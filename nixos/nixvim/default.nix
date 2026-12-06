{ pkgs, ... }:

{
  programs.nixvim = {
    enable = true;
    defaultEditor = true;
    vimAlias = true;
    viAlias = true;

    globals = {
      mapleader = " ";
      maplocalleader = " ";
      loaded_netrw = 1;
      loaded_netrwPlugin = 1;
    };

    opts = {
      number = true;
      relativenumber = true;

      mouse = "a";
      clipboard = "unnamedplus";

      expandtab = true;
      shiftwidth = 2;
      tabstop = 2;
      softtabstop = 2;
      smartindent = true;
      wrap = false;

      scrolloff = 8;
      sidescrolloff = 8;

      termguicolors = true;
      signcolumn = "yes";
      updatetime = 250;
      timeoutlen = 300;

      ignorecase = true;
      smartcase = true;
      hlsearch = true;
      incsearch = true;

      splitright = true;
      splitbelow = true;
      fileencoding = "utf-8";
    };

    colorscheme = "catppuccin";

    colorschemes.catppuccin = {
      enable = true;
      settings = {
        flavour = "frappe";
        transparent_background = true;
        default_integrations = true;
      };
    };

    diagnostic.settings = {
      virtual_text = true;
      signs = true;
      underline = true;
      update_in_insert = false;
      severity_sort = true;
      float.border = "rounded";
    };

    plugins = {
      web-devicons.enable = true;

      treesitter = {
        enable = true;
        highlight.enable = true;
        indent.enable = true;
        folding.enable = true;
      };

      telescope.enable = true;
      neo-tree.enable = true;
      lualine.enable = true;
      bufferline.enable = true;
      gitsigns.enable = true;
      which-key.enable = true;
      comment.enable = true;
      nvim-autopairs.enable = true;
      indent-blankline.enable = true;

      luasnip.enable = true;

      cmp = {
        enable = true;
        autoEnableSources = true;
        settings = {
          sources = [
            { name = "nvim_lsp"; }
            { name = "luasnip"; }
            { name = "buffer"; }
            { name = "path"; }
          ];
          mapping = {
            __raw = ''
              cmp.mapping.preset.insert({
                ["<C-Space>"] = cmp.mapping.complete(),
                ["<C-e>"] = cmp.mapping.abort(),
                ["<CR>"] = cmp.mapping.confirm({ select = true }),
                ["<Tab>"] = cmp.mapping.select_next_item(),
                ["<S-Tab>"] = cmp.mapping.select_prev_item(),
                ["<C-b>"] = cmp.mapping.scroll_docs(-4),
                ["<C-f>"] = cmp.mapping.scroll_docs(4),
              })
            '';
          };
        };
      };
    };

    plugins.lspconfig.enable = true;

    lsp = {
      servers = {
        nil_ls.enable = true;

        lua_ls = {
          enable = true;
          config.settings = {
            Lua = {
              diagnostics.globals = [ "vim" ];
              workspace.checkThirdParty = false;
              telemetry.enable = false;
            };
          };
        };

        ts_ls.enable = true;
        jdtls.enable = true;
        pyright.enable = true;
        html.enable = true;
        cssls.enable = true;
        tailwindcss.enable = true;
      };

      keymaps = [
        {
          key = "gd";
          lspBufAction = "definition";
          options.desc = "Перейти к определению";
        }
        {
          key = "gD";
          lspBufAction = "references";
          options.desc = "Найти ссылки";
        }
        {
          key = "gt";
          lspBufAction = "type_definition";
          options.desc = "Перейти к определению типа";
        }
        {
          key = "gi";
          lspBufAction = "implementation";
          options.desc = "Перейти к реализации";
        }
        {
          key = "K";
          lspBufAction = "hover";
          options.desc = "Документация";
        }
        {
          key = "<leader>rn";
          lspBufAction = "rename";
          options.desc = "Переименовать";
        }
        {
          key = "<leader>ca";
          lspBufAction = "code_action";
          options.desc = "Code action";
        }
        {
          key = "<leader>d";
          action = { __raw = "function() vim.diagnostic.open_float() end"; };
          options.desc = "Показать диагностику";
        }
        {
          key = "[d";
          action = { __raw = "function() vim.diagnostic.jump({ count = -1, float = true }) end"; };
          options.desc = "Предыдущая диагностика";
        }
        {
          key = "]d";
          action = { __raw = "function() vim.diagnostic.jump({ count = 1, float = true }) end"; };
          options.desc = "Следующая диагностика";
        }
      ];
    };

    keymaps = [
      {
        key = "<leader>ff";
        action = "<cmd>Telescope find_files<cr>";
        options.desc = "Найти файлы";
      }
      {
        key = "<leader>fg";
        action = "<cmd>Telescope live_grep<cr>";
        options.desc = "Поиск по содержимому";
      }
      {
        key = "<leader>fb";
        action = "<cmd>Telescope buffers<cr>";
        options.desc = "Открытые буферы";
      }
      {
        key = "<leader>fh";
        action = "<cmd>Telescope help_tags<cr>";
        options.desc = "Справка";
      }
      {
        key = "<leader>fr";
        action = "<cmd>Telescope oldfiles<cr>";
        options.desc = "Недавние файлы";
      }
      {
        key = "<leader>fd";
        action = "<cmd>Telescope diagnostics<cr>";
        options.desc = "Диагностика";
      }

      {
        key = "<leader>e";
        action = "<cmd>Neotree toggle<cr>";
        options.desc = "Дерево файлов";
      }
      {
        key = "<leader>E";
        action = "<cmd>Neotree focus<cr>";
        options.desc = "Фокус на дереве";
      }

      {
        key = "<S-h>";
        action = "<cmd>bprevious<cr>";
        options.desc = "Предыдущий буфер";
      }
      {
        key = "<S-l>";
        action = "<cmd>bnext<cr>";
        options.desc = "Следующий буфер";
      }
      {
        key = "<leader>bd";
        action = "<cmd>bdelete<cr>";
        options.desc = "Закрыть буфер";
      }

      {
        key = "<C-s>";
        action = "<cmd>w<cr>";
        mode = [ "n" "i" "v" ];
        options.desc = "Сохранить";
      }
      {
        key = "<leader>w";
        action = "<cmd>w<cr>";
        options.desc = "Сохранить";
      }
      {
        key = "<leader>q";
        action = "<cmd>q<cr>";
        options.desc = "Выйти";
      }
      {
        key = "<Esc>";
        action = "<cmd>nohlsearch<cr>";
        options.desc = "Убрать подсветку поиска";
      }
    ];

    extraPackages = with pkgs; [
      ripgrep
      fd
    ];
  };
}
