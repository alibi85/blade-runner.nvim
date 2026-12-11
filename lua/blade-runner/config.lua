local M = {}

M.defaults = {
  rainbow_brackets = true,
  sql_strings = true,
  keyword_balance = true,
  transparent = false,
  terminal_colors = true,
  on_highlights = nil,
}

M.options = vim.deepcopy(M.defaults)

function M.setup(opts)
  M.options = vim.tbl_deep_extend("force", vim.deepcopy(M.defaults), opts or {})
end

return M
