return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    opts = {
      flavour = "mocha",
      transparent_background = true,
      term_colors = true,
      float = {
        transparent = true,
        solid = false,
      },
      styles = {
        comments = { "italic" },
        conditionals = { "italic" },
        keywords = { "italic" },
        functions = { "bold" },
        types = { "bold" },
      },
      integrations = {
        blink_cmp = { style = "bordered" },
        diffview = true,
        gitsigns = true,
        neotree = true,
        noice = true,
        snacks = {
          enabled = true,
          indent_scope_color = "lavender",
        },
        which_key = true,
      },
      highlight_overrides = {
        all = function(colors)
          return {
            -- Crisp separators and floating windows on a transparent background
            WinSeparator = { fg = colors.surface1 },
            FloatBorder = { fg = colors.lavender, bg = "NONE" },
            FloatTitle = { fg = colors.mauve, bg = "NONE", style = { "bold" } },
            NormalFloat = { bg = "NONE" },

            -- Subtle focus on the current line and number
            CursorLine = { bg = colors.surface0 },
            CursorLineNr = { fg = colors.lavender, style = { "bold" } },
            LineNr = { fg = colors.overlay0 },

            -- Completion menu
            Pmenu = { bg = "NONE", fg = colors.subtext1 },
            PmenuSel = { bg = colors.surface1, fg = colors.text, style = { "bold" } },

            -- Dashboard
            SnacksDashboardHeader = { fg = colors.mauve },
            SnacksDashboardIcon = { fg = colors.lavender },
            SnacksDashboardKey = { fg = colors.peach, style = { "bold" } },
            SnacksDashboardDesc = { fg = colors.text },
            SnacksDashboardFooter = { fg = colors.overlay1, style = { "italic" } },

            -- Dual AI panel tabs (Claude / agy)
            AiDualBar = { bg = "NONE", fg = colors.overlay1 },
            AiDualTabActive = { bg = colors.mauve, fg = colors.crust, style = { "bold" } },
            AiDualTabActiveSep = { bg = "NONE", fg = colors.mauve },
            AiDualTabInactive = { bg = colors.surface0, fg = colors.subtext0 },
            AiDualTabInactiveSep = { bg = "NONE", fg = colors.surface0 },
            AiDualHint = { bg = "NONE", fg = colors.overlay1, style = { "italic" } },
          }
        end,
      },
    },
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "catppuccin-mocha",
    },
  },
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      opts.options = opts.options or {}
      opts.options.section_separators = { left = "", right = "" }
      opts.options.component_separators = { left = "│", right = "│" }
      opts.sections = opts.sections or {}
      opts.sections.lualine_a = {
        { "mode", icon = "", separator = { left = "", right = "" }, padding = { left = 1, right = 1 } },
      }
      opts.sections.lualine_z = {
        {
          function()
            return " " .. os.date("%R")
          end,
          separator = { left = "", right = "" },
          padding = { left = 1, right = 1 },
        },
      }
    end,
  },
  {
    "akinsho/bufferline.nvim",
    opts = {
      options = {
        separator_style = "thin",
        indicator = {
          icon = "▎",
          style = "icon",
        },
        modified_icon = "●",
        show_buffer_close_icons = false,
        show_close_icon = false,
      },
    },
  },
  {
    "folke/noice.nvim",
    opts = {
      presets = {
        bottom_search = true,
        command_palette = true,
        long_message_to_split = true,
        lsp_doc_border = true,
      },
    },
  },
  {
    "saghen/blink.cmp",
    opts = {
      completion = {
        menu = {
          border = "rounded",
          scrollbar = false,
        },
        documentation = {
          window = {
            border = "rounded",
          },
        },
      },
      signature = {
        window = {
          border = "rounded",
        },
      },
    },
  },
  {
    "folke/which-key.nvim",
    opts = {
      win = {
        border = "rounded",
      },
      spec = {
        { "<leader>a", group = "ai", icon = { icon = " ", color = "purple" } },
      },
    },
  },
  {
    -- No on_attach here: it would replace LazyVim's keymaps
    "lewis6991/gitsigns.nvim",
    opts = {
      numhl = true,
      linehl = true,
      word_diff = true,
      current_line_blame = true,
      current_line_blame_opts = { delay = 300 },
      current_line_blame_formatter = "  󰊢 <author>, <author_time:%R> · <summary>",
    },
    keys = {
      {
        "<leader>uv",
        function()
          local gs = require("gitsigns")
          local on = not require("gitsigns.config").config.linehl
          gs.toggle_linehl(on)
          gs.toggle_word_diff(on)
          vim.notify(
            on and "Git change highlighting on" or "Git change highlighting off",
            vim.log.levels.INFO,
            { title = "Gitsigns" }
          )
        end,
        desc = "Git change highlighting (on/off)",
      },
    },
  },
  {
    "folke/snacks.nvim",
    opts = function(_, opts)
      opts.indent = vim.tbl_deep_extend("force", opts.indent or {}, {
        indent = { char = "│" },
        scope = { char = "│" },
      })
      opts.notifier = vim.tbl_deep_extend("force", opts.notifier or {}, {
        style = "compact",
      })
      opts.lazygit = vim.tbl_deep_extend("force", opts.lazygit or {}, {
        theme = {
          activeBorderColor = { fg = "FloatTitle", bold = true },
          inactiveBorderColor = { fg = "WinSeparator" },
          selectedLineBgColor = { bg = "PmenuSel" },
          optionsTextColor = { fg = "FloatBorder" },
          unstagedChangesColor = { fg = "DiagnosticError" },
          defaultFgColor = { fg = "Normal" },
        },
        config = {
          os = { editPreset = "nvim-remote" },
          gui = {
            border = "rounded",
            nerdFontsVersion = "3",
            showBranchCommitHash = true,
            showRandomTip = false,
          },
          git = {
            log = {
              showGraph = "always",
            },
          },
        },
      })
      opts.styles = vim.tbl_deep_extend("force", opts.styles or {}, {
        lazygit = {
          width = 0.9,
          height = 0.9,
          border = "rounded",
          title = " 󰊢 Git (Lazygit) ",
          title_pos = "center",
          backdrop = 60,
          keys = {
            -- Pass Esc directly to Lazygit so repeated Esc dismisses popups instead of entering terminal-normal mode.
            term_normal = false,
          },
        },
      })
      opts.dashboard = opts.dashboard or {}
      opts.dashboard.preset = opts.dashboard.preset or {}
      opts.dashboard.preset.header = table.concat({
        "   ███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗",
        "   ████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║",
        "   ██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║",
        "   ██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║",
        "   ██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║",
        "   ╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝",
      }, "\n")
      opts.dashboard.preset.keys = opts.dashboard.preset.keys or {}
      for _, k in ipairs(opts.dashboard.preset.keys) do
        if k.key == "n" then
          k.action = "<leader>fn" -- same name prompt as the keymap
        end
      end
      table.insert(opts.dashboard.preset.keys, 1, {
        icon = " ",
        key = "a",
        desc = "Claude + agy (Dual AI)",
        action = function()
          require("config.ai_dual").toggle_both()
        end,
      })
    end,
  },
}
