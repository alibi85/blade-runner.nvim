local M = {}

function M.get(c)
  return {
    CmpItemAbbr = { fg = c.fg },
    CmpItemAbbrDeprecated = { fg = c.fg_dim, strikethrough = true },
    CmpItemAbbrMatch = { fg = c.teal, bold = true },
    CmpItemAbbrMatchFuzzy = { fg = c.teal },
    CmpItemMenu = { fg = c.fg_muted },
    CmpItemKindFunction = { fg = c.teal },
    CmpItemKindMethod = { fg = c.teal },
    CmpItemKindConstructor = { fg = c.teal },
    CmpItemKindKeyword = { fg = c.pink },
    CmpItemKindOperator = { fg = c.blue },
    CmpItemKindVariable = { fg = c.fg },
    CmpItemKindField = { fg = c.ice },
    CmpItemKindProperty = { fg = c.ice },
    CmpItemKindClass = { fg = c.gold },
    CmpItemKindInterface = { fg = c.gold },
    CmpItemKindStruct = { fg = c.gold },
    CmpItemKindModule = { fg = c.gold },
    CmpItemKindEnum = { fg = c.gold },
    CmpItemKindConstant = { fg = c.yellow },
    CmpItemKindValue = { fg = c.red },
    CmpItemKindSnippet = { fg = c.coral },
    CmpItemKindText = { fg = c.cream },
  }
end

return M
