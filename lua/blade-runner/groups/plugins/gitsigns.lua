local M = {}

function M.get(c, opts)
  local bg = opts.transparent and "NONE" or c.bg

  return {
    GitSignsAdd = { fg = c.accent, bg = bg },
    GitSignsChange = { fg = c.amber, bg = bg },
    GitSignsDelete = { fg = c.crimson, bg = bg },
    GitSignsAddInline = { bg = c.diff_word_add_bg },
    GitSignsDeleteInline = { bg = c.diff_word_del_bg },
    GitSignsChangeInline = { bg = c.diff_change_bg },
    GitSignsCurrentLineBlame = { fg = c.fg_dim, italic = true },
  }
end

return M
