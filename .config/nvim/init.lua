vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

require "options"
require "commands"
require "autocmds"
require "keymaps"

require("vim._core.ui2").enable {}
vim.cmd.packadd "nvim.undotree"
vim.cmd.packadd "nvim.difftool"

vim.pack.add({
  "https://github.com/L3MON4D3/LuaSnip.git",
  "https://github.com/miikanissi/modus-themes.nvim.git",
  "https://github.com/neovim/nvim-lspconfig.git",
  { src = "https://github.com/nvim-treesitter/nvim-treesitter.git", version = "main" },
  "https://github.com/rafamadriz/friendly-snippets.git",
}, { confirm = false })

require "feat.theme"
require "feat.lsp"
require "feat.snippets"
require "feat.treesitter"
