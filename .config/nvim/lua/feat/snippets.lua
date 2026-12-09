local ls = require "luasnip"
local config = vim.fn.stdpath "config"

require("luasnip.loaders.from_vscode").lazy_load()
require("luasnip.loaders.from_vscode").lazy_load { paths = { config .. "/vscode" } }
require("luasnip.loaders.from_snipmate").lazy_load { paths = { config .. "/snipmate" } }
require("luasnip.loaders.from_lua").lazy_load { paths = { config .. "/luasnips" } }

vim.keymap.set({ "i", "s" }, "<C-j>", function()
  if ls.expand_or_locally_jumpable() then
    ls.expand_or_jump()
  else
    vim.api.nvim_feedkeys(vim.keycode "<C-j>", "in", false)
  end
end, { desc = "Expand snippet or jump forward" })

vim.keymap.set({ "i", "s" }, "<C-k>", function()
  if ls.locally_jumpable(-1) then
    ls.jump(-1)
  else
    vim.api.nvim_feedkeys(vim.keycode "<C-k>", "in", false)
  end
end, { desc = "Jump to previous snippet placeholder" })
