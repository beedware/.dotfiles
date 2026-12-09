if vim.fn.executable "rg" == 1 then
  vim.o.grepprg = "rg --vimgrep --smart-case --hidden --glob '!.git'"
  vim.o.grepformat = "%f:%l:%c:%m"
else
  vim.o.grepprg = "grep -RnH $* ."
end
