local M = {}

function M.get(c, opts)
  local bg = opts.transparent and "NONE" or c.bg

  return {
    -- Diagnostics
    DiagnosticError = { fg = c.error },
    DiagnosticWarn = { fg = c.warning },
    DiagnosticInfo = { fg = c.info },
    DiagnosticHint = { fg = c.hint },
    DiagnosticOk = { fg = c.teal },
    DiagnosticUnnecessary = { fg = c.fg_dim },
    DiagnosticDeprecated = { fg = c.fg_dim, strikethrough = true },
    DiagnosticVirtualTextError = { fg = c.error, bg = c.diag_error_bg },
    DiagnosticVirtualTextWarn = { fg = c.warning, bg = c.diag_warn_bg },
    DiagnosticVirtualTextInfo = { fg = c.info, bg = c.diag_info_bg },
    DiagnosticVirtualTextHint = { fg = c.hint, bg = c.diag_hint_bg },
    DiagnosticUnderlineError = { undercurl = true, sp = c.error },
    DiagnosticUnderlineWarn = { undercurl = true, sp = c.warning },
    DiagnosticUnderlineInfo = { undercurl = true, sp = c.info },
    DiagnosticUnderlineHint = { undercurl = true, sp = c.hint },
    DiagnosticSignError = { fg = c.error, bg = bg },
    DiagnosticSignWarn = { fg = c.warning, bg = bg },
    DiagnosticSignInfo = { fg = c.info, bg = bg },
    DiagnosticSignHint = { fg = c.hint, bg = bg },
    DiagnosticFloatingError = { fg = c.error, bg = c.bg_dark },
    DiagnosticFloatingWarn = { fg = c.warning, bg = c.bg_dark },
    DiagnosticFloatingInfo = { fg = c.info, bg = c.bg_dark },
    DiagnosticFloatingHint = { fg = c.hint, bg = c.bg_dark },

    -- LSP references & inlay hints
    LspReferenceText = { bg = c.doc_read_bg },
    LspReferenceRead = { bg = c.doc_read_bg },
    LspReferenceWrite = { bg = c.doc_write_bg },
    LspInlayHint = { fg = c.fg_dim, bg = c.bg_elevated, italic = true },
    LspCodeLens = { fg = c.fg_dim, italic = true },
    LspSignatureActiveParameter = { bg = c.match_paren_bg },

    -- LSP semantic tokens
    ["@lsp.type.class"] = { link = "@type" },
    ["@lsp.type.comment"] = { link = "@comment" },
    ["@lsp.type.decorator"] = { link = "@attribute" },
    ["@lsp.type.enum"] = { link = "@type" },
    ["@lsp.type.enumMember"] = { link = "@constant" },
    ["@lsp.type.function"] = { link = "@function" },
    ["@lsp.type.interface"] = { link = "@type" },
    ["@lsp.type.keyword"] = { link = "@keyword" },
    ["@lsp.type.macro"] = { link = "@function.macro" },
    ["@lsp.type.method"] = { link = "@function.method" },
    ["@lsp.type.namespace"] = { link = "@module" },
    ["@lsp.type.number"] = { link = "@number" },
    ["@lsp.type.operator"] = { link = "@operator" },
    ["@lsp.type.parameter"] = { link = "@variable.parameter" },
    ["@lsp.type.property"] = { link = "@property" },
    ["@lsp.type.regexp"] = { link = "@string.regexp" },
    ["@lsp.type.string"] = { link = "@string" },
    ["@lsp.type.struct"] = { link = "@type" },
    ["@lsp.type.type"] = { link = "@type" },
    ["@lsp.type.typeParameter"] = { link = "@type" },
    ["@lsp.type.variable"] = { link = "@variable" },
    ["@lsp.typemod.function.defaultLibrary"] = { link = "@function.builtin" },
    ["@lsp.typemod.type.defaultLibrary"] = { link = "@type.builtin" },
    ["@lsp.typemod.variable.defaultLibrary"] = { link = "@constant.builtin" },
    ["@lsp.typemod.variable.readonly"] = { link = "@constant" },
    ["@lsp.mod.deprecated"] = { fg = c.fg_dim, strikethrough = true },
  }
end

return M
