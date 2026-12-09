local M = {}

function M.setup()
  local snippets = require "mini.snippets"
  require("mini.completion").setup {
    delay = { completion = 10 ^ 7, info = 200 },
    lsp_completion = {
      snippet_insert = function(body)
        snippets.default_insert { body = body }
      end,
    },
    mappings = { force_twostep = "<C-x><C-o>", force_fallback = "" },
  }

  vim.o.completeopt = "menuone,noselect"
  vim.o.complete = ".,w,b"
  vim.opt.wildoptions:append "pum"
  vim.o.wildmode = "noselect,full"
end

return M
