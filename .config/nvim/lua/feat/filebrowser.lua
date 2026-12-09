local M = {}

function M.setup()
  local files = require "mini.files"
  files.setup {
    content = { prefix = function() end },
    options = { permanent_delete = false },
    mappings = { go_in_plus = "<CR>" },
  }

  vim.keymap.set("n", "-", function()
    if files.close() ~= nil then
      return
    end
    local path = vim.api.nvim_buf_get_name(0)
    local dir = vim.fs.dirname(path)
    if vim.uv.fs_stat(path) then
      files.open(path)
    else
      files.open(vim.fn.isdirectory(dir or "") == 1 and dir or nil)
    end
  end, { desc = "Open file explorer" })

  vim.api.nvim_create_autocmd("User", {
    pattern = "MiniFilesBufferCreate",
    callback = function(args)
      local buf = args.data.buf_id
      local function map_split(key, command, desc)
        vim.keymap.set("n", key, function()
          local entry = files.get_fs_entry()
          if not entry or entry.fs_type ~= "file" then
            return
          end
          local target = files.get_explorer_state().target_window
          local split = vim.api.nvim_win_call(target, function()
            vim.cmd(command)
            return vim.api.nvim_get_current_win()
          end)
          files.set_target_window(split)
          files.go_in { close_on_file = true }
        end, { buffer = buf, desc = desc })
      end

      map_split("<leader>v", "vsplit", "Open file in a vertical split")
      map_split("<leader>s", "split", "Open file in a horizontal split")
      vim.keymap.set("n", "<leader>ff", function()
        local state = files.get_explorer_state()
        local cwd = state.branch[state.depth_focus]
        if files.close() then
          require("feat.navigation").files(true, cwd)
        end
      end, { buffer = buf, desc = "Find files in the current directory" })
    end,
  })
end

return M
