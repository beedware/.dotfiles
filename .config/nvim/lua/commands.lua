local has_rg = vim.fn.executable "rg" == 1

vim.api.nvim_create_user_command("Setup", function()
  local headless = #vim.api.nvim_list_uis() == 0
  local ok, err = xpcall(function()
    local lazy = require "lazy"
    local function check_plugins()
      for name, plugin in pairs(require("lazy.core.config").plugins) do
        for _, task in ipairs(plugin._.tasks or {}) do
          assert(not task:has_errors(), "Plugin setup failed for " .. name .. ": " .. task:output())
        end
      end
    end

    print "[Setup] Installing missing plugins"
    lazy.install { wait = true, show = false, lockfile = true }
    check_plugins()
    print "[Setup] Restoring locked plugins and running builds"
    lazy.restore { wait = true, show = false }
    check_plugins()

    print "[Setup] Installing Treesitter parsers"
    vim.cmd "TSInstallAll!"

    print "[Setup] Setup complete\n"
  end, debug.traceback)

  if not ok then
    if headless then
      vim.api.nvim_echo({ { err } }, true, { err = true })
      vim.cmd "cquit 1"
    else
      error(err)
    end
  end
end, { desc = "Install locked plugins and Treesitter parsers" })

if has_rg then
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
