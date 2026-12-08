return {
  {
    -- Free normal-mode <C-b> from LazyVim's noice.nvim doc-scroll mapping so Neo-tree owns it.
    "folke/noice.nvim",
    keys = {
      { "<c-b>", false, mode = "n" },
    },
  },
  {
    "nvim-neo-tree/neo-tree.nvim",
    keys = {
      -- Match VS Code's sidebar toggle in normal mode; keep terminal mode untouched for shell/CLI cursor movement.
      {
        "<c-b>",
        function()
          require("neo-tree.command").execute({ toggle = true, dir = LazyVim.root() })
        end,
        mode = "n",
        desc = "Toggle File Explorer (Root Dir)",
      },
    },
    opts = function(_, opts)
      opts.source_selector = vim.tbl_deep_extend("force", opts.source_selector or {}, {
        winbar = true,
        statusline = false,
      })

      opts.window = vim.tbl_deep_extend("force", opts.window or {}, {
        width = 30,
        mappings = {
          -- Unmap Neo-tree's built-in preview scroll on <C-b> so <C-b> toggles closed even when focused in Neo-tree.
          ["<C-b>"] = "none",
        },
      })

      opts.filesystem = vim.tbl_deep_extend("force", opts.filesystem or {}, {
        filtered_items = {
          hide_dotfiles = false,
          hide_gitignored = false,
          hide_by_name = {
            ".git",
          },
        },
      })

      local events = require("neo-tree.events")
      opts.event_handlers = opts.event_handlers or {}
      table.insert(opts.event_handlers, {
        event = events.FILE_ADDED,
        handler = function(path)
          if type(path) ~= "string" then
            return
          end
          local stat = vim.uv.fs_stat(path)
          if not stat or stat.type ~= "file" then
            return
          end
          -- Defer until Neo-tree finishes refreshing the tree so focus lands in the new buffer.
          vim.schedule(function()
            local state = require("neo-tree.sources.manager").get_state("filesystem")
            if state then
              require("neo-tree.utils").open_file(state, path)
            end
          end)
        end,
      })
    end,
  },
}
