return {
  "neovim/nvim-lspconfig",
  event = { "BufReadPre", "BufNewFile" },
  dependencies = { "nvim-mini/mini.nvim" },
  config = function()
    vim.diagnostic.config {
      underline = false,
    }

    vim.lsp.document_color.enable(false)
    vim.lsp.config("*", { capabilities = require("mini.completion").get_lsp_capabilities() })
    vim.lsp.enable(require("tools").lsp.servers)
  end,
}
