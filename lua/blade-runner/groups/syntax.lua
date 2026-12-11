local M = {}

function M.get(c)
  return {
    Comment = { fg = c.fg_dim, italic = true },
    Constant = { fg = c.fg },
    String = { fg = c.cream },
    Character = { fg = c.yellow },
    Number = { fg = c.red },
    Float = { fg = c.red },
    Boolean = { fg = c.yellow },

    Identifier = { fg = c.fg },
    Function = { fg = c.teal },

    Statement = { fg = c.pink },
    Conditional = { fg = c.pink },
    Repeat = { fg = c.pink },
    Label = { fg = c.gold },
    Operator = { fg = c.blue },
    Keyword = { fg = c.pink },
    Exception = { fg = c.pink },

    PreProc = { fg = c.yellow },
    Include = { fg = c.yellow },
    Define = { fg = c.yellow },
    Macro = { fg = c.yellow },
    PreCondit = { fg = c.yellow },

    Type = { fg = c.gold },
    StorageClass = { fg = c.blue },
    Structure = { fg = c.pink },
    Typedef = { fg = c.pink },

    Special = { fg = c.yellow },
    SpecialChar = { fg = c.yellow },
    Tag = { fg = c.teal },
    Delimiter = { fg = c.fg_muted },
    SpecialComment = { fg = c.fg_dim, italic = true },
    Debug = { fg = c.red },

    Underlined = { fg = c.accent, underline = true },
    Error = { fg = c.error },
    Todo = { fg = c.yellow, bold = true },

    -- SQL-in-string highlight (used by lua/blade-runner/features/sql_strings.lua)
    BladeRunnerSqlKeyword = { fg = c.cream, bold = true },

    -- Keyword balance roles (used by lua/blade-runner/features/keyword_balance.lua)
    BladeRunnerModifier = { fg = c.blue },
    BladeRunnerLiteral = { fg = c.yellow },
    BladeRunnerReceiver = { fg = c.ice, italic = true },
    BladeRunnerPrimitive = { fg = c.coral },
  }
end

return M
