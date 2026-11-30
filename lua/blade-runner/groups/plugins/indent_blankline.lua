local M = {}

function M.get(c)
  return {
    IblIndent = { fg = c.indent },
    IblScope = { fg = c.accent },
  }
end

return M
