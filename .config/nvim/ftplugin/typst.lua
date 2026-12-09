local opt_local = vim.opt_local

opt_local.spell = true
opt_local.spelllang = "en_gb"
opt_local.colorcolumn = "80"

if vim.list_contains(vim.v.argv, "-A") then
  opt_local.spell = false
end

require("slipbox").setup()

local function compile_typst(buf)
  if vim.bo[buf].buftype ~= "" then
    return
  end

  local filepath = vim.api.nvim_buf_get_name(buf)

  if filepath == "" then
    return
  end

  if filepath:sub(-4) ~= ".typ" then
    return
  end

  if vim.fn.filereadable(filepath) == 0 then
    return
  end

  local function report_output(_, data)
    if data and #data > 0 then
      print(table.concat(data, "\n"))
    end
  end

  vim.fn.jobstart({ "typst", "compile", filepath, vim.fs.joinpath(vim.fn.stdpath "cache", "typst-render.pdf") }, {
    cwd = vim.fn.fnamemodify(filepath, ":h"),
    stdout_buffered = true,
    stderr_buffered = true,
    on_stdout = report_output,
    on_stderr = report_output,
  })
end

if not vim.g.typst_watch_command_defined then
  vim.g.typst_watch_command_defined = true

  vim.api.nvim_create_user_command("TypstWatch", function(opts)
    local subcommand = opts.args

    if subcommand == "stop" then
      pcall(vim.api.nvim_clear_autocmds, { group = "TypstWatch" })
      vim.notify("Typst watch disabled", vim.log.levels.INFO)
      return
    end

    if subcommand ~= "start" then
      vim.notify("Usage: TypstWatch start|stop", vim.log.levels.ERROR)
      return
    end

    vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost" }, {
      group = vim.api.nvim_create_augroup("TypstWatch", { clear = true }),
      pattern = "*.typ",
      callback = function(ev)
        compile_typst(ev.buf)
      end,
    })

    compile_typst(vim.api.nvim_get_current_buf())
    vim.notify("Typst watch enabled for this session", vim.log.levels.INFO)
  end, {
    nargs = 1,
    complete = function()
      return { "start", "stop" }
    end,
    desc = "Start or stop Typst auto compile for this session",
  })
end
