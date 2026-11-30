local M = {}

local defaults = {
  rainbow_brackets = true,
  sql_strings = true,
  transparent = false,
  terminal_colors = true,
  on_highlights = nil,
}

M.config = vim.deepcopy(defaults)

local lifecycle_group = vim.api.nvim_create_augroup("BladeRunnerLifecycle", { clear = true })

function M.setup(opts)
  M.config = vim.tbl_deep_extend("force", vim.deepcopy(defaults), opts or {})
end

function M.load()
  if vim.g.colors_name then
    vim.cmd("hi clear")
  end
  if vim.fn.exists("syntax_on") == 1 then
    vim.cmd("syntax reset")
  end

  vim.o.background = "dark"
  vim.o.termguicolors = true
  vim.g.colors_name = "blade-runner"

  local palette = require("blade-runner.palette")
  local groups = require("blade-runner.groups").build(palette, M.config)

  for name, spec in pairs(groups) do
    vim.api.nvim_set_hl(0, name, spec)
  end

  if M.config.terminal_colors then
    for i = 0, 15 do
      vim.g["terminal_color_" .. i] = palette.ansi[i]
    end
  end

  local rainbow = require("blade-runner.rainbow")
  if M.config.rainbow_brackets then
    rainbow.enable()
  else
    rainbow.disable()
  end

  local sql_strings = require("blade-runner.sql_strings")
  if M.config.sql_strings then
    sql_strings.enable()
  else
    sql_strings.disable()
  end

  -- Clean up extmarks and autocmds if the user switches to another colorscheme
  vim.api.nvim_clear_autocmds({ group = lifecycle_group })
  vim.api.nvim_create_autocmd("Syntax", {
    group = lifecycle_group,
    pattern = "python",
    callback = function()
      -- Vim's built-in syntax/python.vim runs `hi! def link pythonBoolean Function`
      -- and `hi! def link pythonConstant Function`, overriding colorscheme links.
      vim.api.nvim_set_hl(0, "pythonBoolean", { fg = palette.yellow })
      vim.api.nvim_set_hl(0, "pythonConstant", { fg = palette.yellow })
    end,
  })
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = lifecycle_group,
    callback = function()
      if vim.g.colors_name ~= "blade-runner" then
        rainbow.disable()
        sql_strings.disable()
        vim.api.nvim_clear_autocmds({ group = lifecycle_group })
      end
    end,
  })
end

return M
