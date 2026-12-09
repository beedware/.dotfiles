return {
  "nvim-mini/mini.nvim",
  lazy = false,
  dependencies = { "rafamadriz/friendly-snippets" },
  config = function()
    require("feat.navigation").setup()
    require("feat.filebrowser").setup()
    require("feat.hunks").setup()
    require("deps.snippets").setup()
    require("feat.completion").setup()
  end,
}
