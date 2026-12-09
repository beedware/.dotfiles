vim.diagnostic.config { underline = false }
vim.lsp.document_color.enable(false)

vim.lsp.config("hls", { settings = { haskell = { formattingProvider = "fourmolu" } } })
vim.lsp.config("metals", {
  filetypes = { "scala", "sbt" },
  init_options = { statusBarProvider = "off" },
})

local jdtls = vim.fn.expand "~/.local/share/java-tools/jdtls"
local launcher = jdtls .. "/bin/jdtls"
if vim.fn.executable(launcher) == 1 then
  vim.lsp.config("jdtls", {
    cmd = function(dispatchers, config)
      local workspace = vim.fn.stdpath "cache" .. "/jdtls/" .. vim.fn.sha256(config.root_dir or vim.fn.getcwd())
      return vim.lsp.rpc.start({
        launcher,
        "--jvm-arg=-javaagent:" .. jdtls .. "/lombok.jar",
        "-data",
        workspace,
      }, dispatchers)
    end,
    settings = {
      java = {
        format = {
          settings = {
            url = vim.fn.expand "~/.config/java/eclipse-formatter.xml",
            profile = "Neovim",
          },
        },
      },
    },
  })
end

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("BuiltinLspCompletion", { clear = true }),
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client:supports_method("textDocument/completion", args.buf) then
      vim.lsp.completion.enable(true, client.id, args.buf)
    end
  end,
})

vim.lsp.enable {
  "clangd",
  "gdscript",
  "hls",
  "lua_ls",
  "metals",
  "prolog_ls",
  "ruff",
  "texlab",
  "tinymist",
  "ty",

  -- "biome",
  -- "jsonls",
  -- "svelte",
  -- "tailwindcss",
  -- "ts_ls",

  -- "dartls",
  -- "roslyn_ls",
  -- "jdtls",
}
