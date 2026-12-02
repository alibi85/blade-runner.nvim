local config = require("blade-runner.config")
local util = require("blade-runner.util")

local M = {}

local lifecycle_group = vim.api.nvim_create_augroup("BladeRunnerLifecycle", { clear = true })

function M.setup(opts)
  config.setup(opts)
end

local VARIANTS = {
  dark = { name = "blade-runner", background = "dark", palette = "blade-runner.palette" },
  light = { name = "blade-runner-light", background = "light", palette = "blade-runner.light.palette" },
}

local function is_ours(name)
  return name == VARIANTS.dark.name or name == VARIANTS.light.name
end

--- Load the colorscheme. `variant` is "dark" (default) or "light".
function M.load(variant)
  local v = VARIANTS[variant or "dark"]
  if not v then
    error("blade-runner: unknown variant " .. tostring(variant))
  end

  if vim.g.colors_name then
    vim.cmd("hi clear")
  end
  if vim.fn.exists("syntax_on") == 1 then
    vim.cmd("syntax reset")
  end

  vim.o.background = v.background
  vim.g.colors_name = v.name

  local palette = require(v.palette)
  local groups = require("blade-runner.groups").build(palette, config.options)

  for name, spec in pairs(groups) do
    if not spec.link then
      if spec.fg and not spec.ctermfg then
        spec.ctermfg = util.hex_to_cterm(spec.fg)
      elseif spec.sp and not spec.ctermfg then
        spec.ctermfg = util.hex_to_cterm(spec.sp)
      end
      if spec.bg and not spec.ctermbg then
        spec.ctermbg = util.hex_to_cterm(spec.bg)
      end
      if spec.undercurl and not spec.cterm then
        spec.cterm = { underline = true }
      end
    end
    vim.api.nvim_set_hl(0, name, spec)
  end

  if config.options.terminal_colors then
    for i = 0, 15 do
      vim.g["terminal_color_" .. i] = palette.ansi[i]
    end
  end

  local rainbow = require("blade-runner.features.rainbow")
  if config.options.rainbow_brackets then
    rainbow.enable()
  else
    rainbow.disable()
  end

  local sql_strings = require("blade-runner.features.sql_strings")
  if config.options.sql_strings then
    sql_strings.enable()
  else
    sql_strings.disable()
  end

  vim.api.nvim_clear_autocmds({ group = lifecycle_group })
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = lifecycle_group,
    callback = function()
      if not is_ours(vim.g.colors_name) then
        rainbow.disable()
        sql_strings.disable()
        vim.api.nvim_clear_autocmds({ group = lifecycle_group })
      end
    end,
  })
end

return M
