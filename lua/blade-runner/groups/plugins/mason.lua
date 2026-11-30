local M = {}

function M.get(c)
  return {
    MasonHeader = { fg = c.bg, bg = c.teal, bold = true },
    MasonHighlight = { fg = c.teal },
    MasonHighlightBlockBold = { fg = c.bg, bg = c.pink, bold = true },
  }
end

return M
