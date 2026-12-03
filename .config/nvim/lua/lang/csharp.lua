require("tools").treesitter.add { "c_sharp" }

require("tools").quality.formatters {
  cs = { "csharpier" },
}

require("tools").debugging.configure(function(dap)
  dap.adapters.coreclr = {
    type = "executable",
    command = "netcoredbg",
    args = { "--interpreter=vscode" },
  }

  dap.configurations.cs = {
    {
      type = "coreclr",
      name = "launch - netcoredbg",
      request = "launch",
      program = function()
        return vim.fn.input("Path to dll: ", vim.fn.getcwd() .. "/bin/Debug/", "file")
      end,
    },
  }
end)

return {
  "seblyng/roslyn.nvim",
  ft = "cs",
  config = function()
    local cmd = vim.deepcopy(vim.lsp.config.roslyn.cmd)
    cmd[1] = vim.fn.expand "~/.local/bin/roslyn-language-server"
    vim.lsp.config("roslyn", { cmd = cmd })
    require("roslyn").setup()
  end,
}
