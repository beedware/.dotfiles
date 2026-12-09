local M = {}

function M.files(hidden, cwd)
  local pick = require "mini.pick"
  local opts = { source = { cwd = cwd } }
  if hidden and vim.fn.executable "rg" == 1 then
    opts.source.name = "Files (including hidden)"
    return pick.builtin.cli({
      command = { "rg", "--files", "--hidden", "--glob", "!.git" },
    }, opts)
  end
  return pick.builtin.files({}, opts)
end

function M.setup()
  local pick = require "mini.pick"
  local extra = require "mini.extra"
  pick.setup {
    mappings = {
      choose_in_split = "<C-x>",
      mark = "<C-s>",
      quickfix = {
        char = "<C-q>",
        func = function()
          local matches = pick.get_picker_matches()
          if #matches.all == 0 then
            return
          end
          local choose = pick.get_picker_opts().source.choose_marked
          choose(matches.all)
          return true
        end,
      },
    },
    source = { show = pick.default_show },
    window = {
      config = function()
        return {
          anchor = "SW",
          row = vim.o.lines - vim.o.cmdheight,
          col = 0,
          width = vim.o.columns,
          height = math.min(14, vim.o.lines - vim.o.cmdheight - 2),
          border = { "", "-", "", "", "", "-", "", "" },
        }
      end,
      prompt_caret = "█",
    },
  }
  extra.setup()

  vim.keymap.set("n", "<leader>fa", function()
    M.files(true)
  end, { desc = "Find all files" })
  vim.keymap.set("n", "<leader>ff", function()
    M.files(false)
  end, { desc = "Find files" })
  vim.keymap.set("n", "<leader>fr", function()
    extra.pickers.oldfiles { current_dir = true }
  end, { desc = "Find recent files in current directory" })
  vim.keymap.set("n", "<leader>fw", pick.builtin.grep_live, { desc = "Find in project" })
  vim.keymap.set("n", "<leader>fb", pick.builtin.buffers, { desc = "Find buffers" })
  vim.keymap.set("n", "<leader>fh", pick.builtin.help, { desc = "Find help tags" })
  vim.keymap.set("n", "<leader>fk", extra.pickers.keymaps, { desc = "Find keymaps" })
  vim.keymap.set("n", "<leader>fm", extra.pickers.marks, { desc = "Find marks" })
  vim.keymap.set("n", "<leader>fz", function()
    extra.pickers.buf_lines { scope = "current" }
  end, { desc = "Search current buffer" })

  vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("LspAttachMappings", { clear = true }),
    callback = function(args)
      local client = vim.lsp.get_client_by_id(args.data.client_id)
      for key, scope in pairs {
        grr = "references",
        gri = "implementation",
        grt = "type_definition",
        gO = "document_symbol",
        gd = "definition",
      } do
        local method = "textDocument/" .. scope:gsub("_(%l)", string.upper)
        if client and client:supports_method(method, args.buf) then
          vim.keymap.set("n", key, function()
            extra.pickers.lsp { scope = scope }
          end, { buffer = args.buf, desc = "LSP: " .. scope:gsub("_", " ") })
        end
      end
    end,
  })
end

return M
