return {
  {
    "NeogitOrg/neogit",
    cmd = { "Neogit", "NeogitResetState", "NeogitLogCurrent", "NeogitCommit" },
    dependencies = {
      {
        "sindrets/diffview.nvim",
        cmd = {
          "DiffviewOpen",
          "DiffviewFileHistory",
          "DiffviewClose",
          "DiffviewFocusFiles",
          "DiffviewToggleFiles",
          "DiffviewRefresh",
          "DiffviewLog",
        },
        opts = {
          use_icons = false,
        },
      },
    },
    keys = {
      { "<leader>gg", "<cmd>Neogit<cr>", desc = "Open Neogit" },
      {
        "<leader>gf",
        function()
          local file = vim.api.nvim_buf_get_name(0)
          if file == "" then
            vim.notify("Current buffer has no file", vim.log.levels.WARN)
            return
          end

          local root = vim.fs.root(file, ".git")
          if not root then
            vim.notify("Current file is not inside a git repository", vim.log.levels.WARN)
            return
          end

          local relative_file = vim.fs.relpath(root, file)
          if not relative_file then
            vim.notify("Current file is not inside the git repository", vim.log.levels.WARN)
            return
          end

          vim.cmd("NeogitLogCurrent " .. vim.fn.fnameescape(relative_file))
        end,
        desc = "Git history for current file",
      },
    },
    opts = {
      disable_hint = true,
    },
  },
}
