require("modus-themes").setup {
  styles = {
    comments = { italic = false },
    keywords = { italic = false },
  },
  on_highlights = function(highlights, colors)
    highlights.LspReferenceTarget = {}
    highlights.Whitespace = { fg = colors.bg_status_line_active }
    highlights.TabLineSel = { bg = colors.bg_alt, fg = colors.fg_main }
    highlights.QuickFixLineNr = { fg = colors.fg_main, bg = colors.none }
  end,
}
vim.cmd.colorscheme "modus"
