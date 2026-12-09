local parsers = {
  "bash",
  "bibtex",
  "c",
  "cpp",
  "gdscript",
  "haskell",
  "latex",
  "lua",
  "markdown",
  "markdown_inline",
  "prolog",
  "python",
  "scala",
  "typst",
  "yaml",

  -- "css",
  -- "html",
  -- "htmldjango",
  -- "javascript",
  -- "json",
  -- "svelte",
  -- "tsx",
  -- "typescript",

  -- "dart",
  -- "c_sharp",
  -- "java",
  -- "groovy",
}

local bundled = { query = true, vim = true, vimdoc = true }

vim.api.nvim_create_autocmd("User", {
  group = vim.api.nvim_create_augroup("PrologTreesitterParser", { clear = true }),
  pattern = "TSUpdate",
  callback = function()
    require("nvim-treesitter.parsers").prolog = {
      tier = 3,
      install_info = {
        url = "https://github.com/PrologNexus/tree-sitter-prolog",
        revision = "39d5e4e89f336b3bbf245f6fae18473b2e8c88a5",
        location = "grammars/prolog",
        queries = "grammars/prolog/queries",
      },
    }
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("TreesitterStart", { clear = true }),
  callback = function(args)
    if vim.bo[args.buf].buftype ~= "" then
      return
    end
    if vim.b[args.buf].bigfile then
      vim.treesitter.stop(args.buf)
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(args.buf) then
          vim.bo[args.buf].syntax = "OFF"
        end
      end)
      return
    end
    local lang = vim.treesitter.language.get_lang(vim.bo[args.buf].filetype)
    if not lang or not (bundled[lang] or vim.tbl_contains(parsers, lang)) then
      return
    end
    local ok, highlights = pcall(vim.treesitter.query.get, lang, "highlights")
    if not ok or not highlights or not pcall(vim.treesitter.start, args.buf, lang) then
      return
    end
    local has_folds, folds = pcall(vim.treesitter.query.get, lang, "folds")
    if has_folds and folds then
      vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
      vim.wo[0][0].foldmethod = "expr"
    end
  end,
})

vim.api.nvim_create_user_command("TSInstallAll", function(args)
  local task = require("nvim-treesitter").install(parsers, { summary = true })
  if args.bang or #vim.api.nvim_list_uis() == 0 then
    assert(task:wait(300000), "Tree-sitter parser installation failed; see output above")
  end
end, { bang = true, desc = "Install configured Tree-sitter parsers (! waits for completion)" })
