local M = {}

function M.get(c)
  return {
    RainbowDelimiterBlue = { fg = c.rainbow[1] },
    RainbowDelimiterOrange = { fg = c.rainbow[2] },
    RainbowDelimiterYellow = { fg = c.rainbow[3] },
    RainbowDelimiterRed = { fg = c.rainbow[4] },
    RainbowDelimiterCyan = { fg = c.rainbow[5] },
    RainbowDelimiterGreen = { fg = c.rainbow[6] },
    RainbowDelimiterViolet = { fg = c.pink },
  }
end

return M
