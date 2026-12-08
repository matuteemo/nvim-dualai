return {
  {
    -- IDE bridge only: Claude runs inside sidekick; type /ide in Claude to connect.
    -- Its edits arrive here as diffs to accept or reject.
    "coder/claudecode.nvim",
    event = "VeryLazy", -- the server must be up before /ide
    opts = {
      log_level = "warn",
      terminal = { provider = "none" },
    },
    keys = {
      { "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Claude: accept diff" },
      { "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Claude: reject diff" },
    },
  },
  {
    "folke/sidekick.nvim",
    opts = {
      nes = { enabled = false },
      cli = {
        watch = true,
        win = {
          layout = "right",
          split = { width = 0.38 },
          wo = {
            scrolloff = 0,
            winbar = "%{%v:lua.require'config.ai_dual'.winbar()%}",
          },
          keys = {
            switch = {
              "<a-t>",
              function()
                require("config.ai_dual").switch()
              end,
              mode = "nt",
              desc = "Switch Claude <-> agy",
            },
            refresh = {
              "<a-r>",
              function()
                require("config.ai_dual").refresh()
              end,
              mode = "nt",
              desc = "Redraw AI panel",
            },
          },
        },
        tools = {
          claude = {
            cmd = { "claude" },
          },
          agy = {
            cmd = { "agy" },
            is_proc = "\\<agy\\>",
            url = "https://antigravity.google",
            continue = { "--continue" },
          },
        },
      },
    },
    keys = {
      -- Keep the LazyVim extra from overriding claudecode.nvim's diff keymaps
      { "<leader>aa", false },
      { "<leader>ad", false },
      { "<leader>at", false, mode = "x" },
      {
        "<leader>aq",
        function()
          require("sidekick.cli").close()
        end,
        desc = "Close CLI session (Sidekick)",
      },
      {
        "<leader>ab",
        function()
          require("config.ai_dual").toggle_both()
        end,
        desc = "Claude + agy (right panel)",
      },
      {
        "<leader>at",
        function()
          require("config.ai_dual").switch()
        end,
        desc = "Switch Claude <-> agy",
      },
      {
        "<leader>ac",
        function()
          require("sidekick.cli").toggle({ name = "claude" })
        end,
        desc = "Toggle Claude",
      },
      {
        "<leader>ag",
        function()
          require("sidekick.cli").toggle({ name = "agy" })
        end,
        desc = "Toggle agy",
      },
      {
        "<leader>aC",
        function()
          require("sidekick.cli").send({ name = "claude", msg = "{this}" })
        end,
        mode = { "n", "x" },
        desc = "Send to Claude",
      },
      {
        "<leader>aG",
        function()
          require("sidekick.cli").send({ name = "agy", msg = "{this}" })
        end,
        mode = { "n", "x" },
        desc = "Send to agy",
      },
      {
        "<leader>aB",
        function()
          require("config.ai_dual").send_both()
        end,
        mode = { "n", "x" },
        desc = "Send to both (Claude + agy)",
      },
    },
  },
}
