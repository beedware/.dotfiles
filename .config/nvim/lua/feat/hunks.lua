local M = {}

function M.setup()
  local diff = require "mini.diff"
  require("mini.git").setup()
  diff.setup {
    view = { style = "sign", signs = { add = "+", change = "~", delete = "-" } },
    mappings = {
      apply = "",
      reset = "",
      textobject = "ih",
      goto_prev = "",
      goto_next = "",
    },
  }

  for key, direction in pairs { ["]c"] = "next", ["[c"] = "prev" } do
    vim.keymap.set("n", key, function()
      if vim.wo.diff then
        vim.cmd.normal { vim.v.count1 .. key, bang = true }
      elseif diff.get_buf_data() then
        diff.goto_hunk(direction)
      end
    end, { desc = "Git: " .. direction .. " hunk" })
  end

  for key, action in pairs { s = "apply", r = "reset" } do
    vim.keymap.set("n", "<leader>h" .. key, function()
      local line = vim.fn.line "."
      diff.do_hunks(0, action, { line_start = line, line_end = line })
    end, { desc = "Git: " .. action .. " hunk" })
    vim.keymap.set("x", "<leader>h" .. key, function()
      return diff.operator(action)
    end, { expr = true, desc = "Git: " .. action .. " selected hunks" })
    vim.keymap.set("n", "<leader>h" .. key:upper(), function()
      diff.do_hunks(0, action)
    end, { desc = "Git: " .. action .. " all hunks in buffer" })
  end

  vim.keymap.set("n", "<leader>hp", diff.toggle_overlay, { desc = "Git: toggle hunk preview" })
  vim.keymap.set("n", "<leader>hi", diff.toggle_overlay, { desc = "Git: toggle inline hunk preview" })
  vim.keymap.set("n", "<leader>hb", function()
    local line = vim.fn.line "."
    vim.cmd(("Git blame -L %d,%d -- %%"):format(line, line))
  end, { desc = "Git: blame line" })
  vim.keymap.set("n", "<leader>hd", "<cmd>Git diff -- %<cr>", { desc = "Git: diff against index" })
  vim.keymap.set("n", "<leader>hD", "<cmd>Git diff HEAD~ -- %<cr>", { desc = "Git: diff against previous commit" })

  for key, scope in pairs { q = "current", Q = "all" } do
    vim.keymap.set("n", "<leader>h" .. key, function()
      vim.fn.setqflist({}, " ", { title = "Git hunks (" .. scope .. ")", items = diff.export("qf", { scope = scope }) })
      vim.cmd.copen()
    end, { desc = "Git: hunks to quickfix (" .. scope .. ")" })
  end
end

return M
