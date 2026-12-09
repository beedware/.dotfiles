if vim.fn.executable "rg" == 1 then
  vim.o.grepprg = "rg --vimgrep --smart-case --hidden --glob '!.git'"
  vim.o.grepformat = "%f:%l:%c:%m"
  vim.o.findfunc = "v:lua.RgFindFiles"
  function _G.RgFindFiles(query, complete)
    local pattern = vim.pesc(query:gsub("\\", "/")) .. (complete and ".*" or "")
    return vim.tbl_filter(function(file)
      return file:match(pattern) or vim.fs.basename(file):match(pattern)
    end, vim.fn.systemlist { "rg", "--files", "--hidden", "--glob", "!.git" })
  end
end
