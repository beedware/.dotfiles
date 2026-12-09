local M = {}

function M.setup()
  local snippets = require "mini.snippets"
  local loader = snippets.gen_loader
  snippets.setup {
    snippets = {
      loader.from_runtime "global.json",
      loader.from_file(vim.fs.joinpath(vim.fn.stdpath "config", "snippets", "all.json")),
      function()
        return {
          { prefix = "dtid", body = os.date "%Y%m%d%H%M%S" },
          { prefix = "tid", body = os.date "%H%M%S" },
          { prefix = "did", body = os.date "%Y%m%d" },
        }
      end,
      loader.from_lang {
        -- MiniSnippets keeps one snippet per prefix, with local Django overrides last.
        lang_patterns = { htmldjango = { "html.json", "htmldjango.json" } },
      },
    },
    mappings = { expand = "<C-l>", jump_next = "<C-j>", jump_prev = "<C-k>" },
  }
  snippets.start_lsp_server {
    match = function(items)
      return snippets.default_match(items, { pattern_fuzzy = "%S+" })
    end,
  }
end

return M
