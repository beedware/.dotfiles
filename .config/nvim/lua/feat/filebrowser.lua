return {
  "stevearc/oil.nvim",
  lazy = false,
  keys = {
    {
      "<leader>.",
      function()
        local oil = require "oil"
        if vim.bo.filetype == "oil" then
          oil.close()
        else
          oil.open()
        end
      end,
      desc = "Toggle file explorer",
    },
  },
  opts = {
    delete_to_trash = true,
    view_options = { show_hidden = true },
    columns = { "permissions", "size", "mtime" },
    keymaps = {
      ["<leader>v"] = { "actions.select", opts = { vertical = true } },
      ["<leader>s"] = { "actions.select", opts = { horizontal = true } },
      ["<leader>ff"] = {
        callback = function()
          require("fzf-lua").files { cwd = require("oil").get_current_dir() }
        end,
        desc = "Find files in the current directory",
      },
    },
  },
}
