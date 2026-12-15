vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("BuiltinLspMappings", { clear = true }),
  callback = function(args)
    vim.keymap.set("n", "gD", vim.lsp.buf.declaration, { buffer = args.buf, desc = "Go to declaration" })
  end,
})

vim.keymap.set("n", "<leader>ds", function()
  vim.diagnostic.setloclist()
end, { desc = "Show diagnostics in location list" })
vim.keymap.set("n", "<leader>da", function()
  vim.diagnostic.setqflist()
end, { desc = "Show all diagnostics in quickfix" })

vim.keymap.set("t", "<Esc>", "<Esc>", { desc = "Send Escape to the terminal" })

-- :help motion-repeat
if vim.fn.exists "##CmdAtom" == 1 then
  local last_motion ---@type vim.event.cmdatom.data?
  vim.api.nvim_create_autocmd("CmdAtom", {
    callback = function(ev)
      local motion = ev.data.moved or ev.match == "motion"
      if motion and not (ev.data.changed or ev.data.lhs == "," or ev.data.keys == "") then
        last_motion = ev.data
      end
    end,
  })

  vim.keymap.set("n", ",", function()
    -- CmdAtom is deferred, so let it record the preceding motion first.
    vim.schedule(function()
      if last_motion then
        vim.api.nvim_feedkeys(last_motion.keys or last_motion.lhs, last_motion.keys and "n" or "m", false)
      end
    end)
  end, { desc = "Repeat last motion" })
end

vim.keymap.set("n", "<leader>ta", function()
  if vim.wo.arabic then
    if vim.b._arabic_toggle_manages_spell == nil then
      vim.b._arabic_toggle_manages_spell = vim.wo.spell
    end
    if vim.b._arabic_toggle_manages_spell then
      vim.cmd "set spell"
    end
    vim.cmd "set noarab"
    return
  end
  if vim.b._arabic_toggle_manages_spell == nil then
    vim.b._arabic_toggle_manages_spell = vim.wo.spell
  end
  if vim.b._arabic_toggle_manages_spell then
    vim.cmd "set nospell"
  end
  vim.cmd "set arab"
end, { desc = "Toggle Arabic" })

vim.keymap.set("i", "<C-^>", function()
  if vim.wo.arabic then
    if vim.b._arabic_toggle_manages_spell == nil then
      vim.b._arabic_toggle_manages_spell = vim.wo.spell
    end
    if vim.b._arabic_toggle_manages_spell then
      vim.cmd "set spell"
    end
    return vim.api.nvim_replace_termcodes("<C-o>:set noarab<CR>", true, false, true)
  end
  if vim.b._arabic_toggle_manages_spell == nil then
    vim.b._arabic_toggle_manages_spell = vim.wo.spell
  end
  if vim.b._arabic_toggle_manages_spell then
    vim.cmd "set nospell"
  end
  return vim.api.nvim_replace_termcodes("<C-o>:set arab<CR>", true, false, true)
end, { expr = true, desc = "Toggle Arabic" })
