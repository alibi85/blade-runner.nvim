local M = {}

function M.get(c)
  return {
    BlinkCmpMenu = { fg = c.fg, bg = c.bg_dark },
    BlinkCmpMenuBorder = { fg = c.border, bg = c.bg_dark },
    BlinkCmpMenuSelection = { fg = c.white, bg = c.selection_solid },
    BlinkCmpLabelMatch = { fg = c.teal, bold = true },
  }
end

return M
