local M = {}

local MODULES = {
  "blade-runner.groups.editor",
  "blade-runner.groups.syntax",
  "blade-runner.groups.treesitter",
  "blade-runner.groups.lsp",
  "blade-runner.groups.filetypes",
  "blade-runner.groups.plugins.rainbow",
  "blade-runner.groups.plugins.gitsigns",
  "blade-runner.groups.plugins.telescope",
  "blade-runner.groups.plugins.cmp",
  "blade-runner.groups.plugins.blink",
  "blade-runner.groups.plugins.indent_blankline",
  "blade-runner.groups.plugins.neotree",
  "blade-runner.groups.plugins.nvimtree",
  "blade-runner.groups.plugins.whichkey",
  "blade-runner.groups.plugins.lazy",
  "blade-runner.groups.plugins.mason",
}

function M.build(c, opts)
  opts = opts or {}
  local hl = {}

  for _, mod in ipairs(MODULES) do
    local groups = require(mod).get(c, opts)
    for name, spec in pairs(groups) do
      hl[name] = spec
    end
  end

  if type(opts.on_highlights) == "function" then
    opts.on_highlights(hl, c)
  end

  return hl
end

return M
