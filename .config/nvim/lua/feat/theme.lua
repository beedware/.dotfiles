local filename = {
  "filename",
  path = 3,
  shorting_target = 0,
  fmt = function(path)
    local cwd = vim.fn.fnamemodify(vim.fn.getcwd(), ":~"):gsub("%%", "%%%%")
    local prefix = vim.endswith(cwd, "/") and cwd or cwd .. "/"
    if not vim.startswith(path, prefix) then
      return path
    end

    local relative_path = path:sub(#prefix + 1):gsub("([^/]+)/", function(directory)
      local initial = vim.fn.strcharpart(directory, 0, 1)
      return initial:gsub("%%", "%%%%") .. "/"
    end)
    return relative_path
  end,
}

return {
  {
    "miikanissi/modus-themes.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      styles = {
        comments = { italic = false },
        keywords = { italic = false },
      },
      on_colors = function(colors)
        if vim.o.background == "light" then
          colors.bg_status_line_active = colors.bg_tab_other
          colors.bg_status_line_inactive = colors.bg_active
        else
          colors.bg_status_line_active = colors.bg_tab_bar
          colors.bg_status_line_inactive = colors.bg_dim
        end
      end,
      on_highlights = function(highlights, colors)
        highlights.LspReferenceTarget = {}
        highlights.Whitespace = { fg = colors.bg_status_line_active }
        highlights.NeogitActiveItem = { bg = colors.bg_dim, fg = colors.fg_main }
        highlights.TabLineSel = { bg = colors.bg_alt, fg = colors.fg_main }
        highlights.QuickFixLineNr = { fg = colors.fg_main, bg = colors.none }
        highlights.DiffviewFilePanelInsertions = { fg = colors.green, bg = colors.none }
        highlights.DiffviewFilePanelDeletions = { fg = colors.red, bg = colors.none }
        for _, status in ipairs { "Added", "Untracked" } do
          highlights["DiffviewStatus" .. status] = { fg = colors.green, bg = colors.none }
        end
        for _, status in ipairs { "Modified", "Renamed", "Copied", "TypeChange", "Unmerged" } do
          highlights["DiffviewStatus" .. status] = { fg = colors.yellow, bg = colors.none }
        end
        for _, status in ipairs { "Unknown", "Deleted", "Broken" } do
          highlights["DiffviewStatus" .. status] = { fg = colors.red, bg = colors.none }
        end
      end,
    },
    config = function(_, opts)
      require("modus-themes").setup(opts)
      vim.cmd.colorscheme "modus"
    end,
  },
  {
    url = "https://github.com/nvim-lualine/lualine.nvim",
    lazy = false,
    opts = {
      options = {
        icons_enabled = false,
        component_separators = { left = "", right = "" },
        section_separators = { left = "", right = "" },
        refresh = { statusline = 80 },
      },
      sections = {
        lualine_a = {
          {
            "mode",
            fmt = function(mode)
              return mode:sub(1, 1)
            end,
          },
        },
        lualine_b = {
          {
            "branch",
            padding = { left = 1, right = 0 },
            cond = function()
              return not vim.startswith(vim.bo.filetype, "Neogit")
            end,
            fmt = function(branch)
              local name = branch:gsub("%%%%", "%%")
              if vim.fn.strchars(name) <= 16 then
                return "@" .. branch
              end
              return "@" .. (vim.fn.strcharpart(name, 0, 12):gsub("%%", "%%%%")) .. "..."
            end,
          },
        },
        lualine_c = { filename },
        lualine_x = {
          {
            "filetype",
            cond = function()
              return #vim.lsp.get_clients { bufnr = 0 } == 0
            end,
          },
          {
            "lsp_status",
            padding = { left = 1, right = 0 },
            symbols = { spinner = { "|", "/", "-", "\\" }, done = "", separator = ", " },
          },
          {
            "diagnostics",
            padding = { left = 1, right = 0 },
          },
        },
        lualine_y = { "location" },
        lualine_z = { "progress" },
      },
      inactive_sections = {
        lualine_c = { filename },
      },
    },
  },
}
