local M = {}

local ns = vim.api.nvim_create_namespace("blade_runner_rainbow_brackets")
local augroup = vim.api.nvim_create_augroup("BladeRunnerRainbowBrackets", { clear = true })

local groups = {
  "RainbowDelimiterBlue",
  "RainbowDelimiterOrange",
  "RainbowDelimiterYellow",
  "RainbowDelimiterRed",
  "RainbowDelimiterCyan",
  "RainbowDelimiterGreen",
}

local open_br = { ["("] = true, ["["] = true, ["{"] = true }
local close_br = { [")"] = true, ["]"] = true, ["}"] = true }

local function update(buf)
  if not vim.api.nvim_buf_is_valid(buf) then
    return
  end
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)

  local ok, parser = pcall(vim.treesitter.get_parser, buf)
  if not ok or not parser then
    return
  end
  local trees = parser:parse()
  if not trees or not trees[1] then
    return
  end

  local depth = 0
  local function walk(node)
    local n = node:child_count()
    if n == 0 then
      if not node:named() then
        local t = node:type()
        if open_br[t] then
          depth = depth + 1
          local sr, sc, er, ec = node:range()
          vim.api.nvim_buf_set_extmark(buf, ns, sr, sc, {
            end_row = er,
            end_col = ec,
            hl_group = groups[((depth - 1) % #groups) + 1],
            priority = 200,
          })
        elseif close_br[t] then
          local d = math.max(depth, 1)
          local sr, sc, er, ec = node:range()
          vim.api.nvim_buf_set_extmark(buf, ns, sr, sc, {
            end_row = er,
            end_col = ec,
            hl_group = groups[((d - 1) % #groups) + 1],
            priority = 200,
          })
          depth = math.max(depth - 1, 0)
        end
      end
      return
    end
    for child in node:iter_children() do
      walk(child)
    end
  end

  walk(trees[1]:root())
end

function M.enable()
  vim.api.nvim_clear_autocmds({ group = augroup })
  vim.api.nvim_create_autocmd({ "BufEnter", "FileType", "TextChanged", "TextChangedI" }, {
    group = augroup,
    callback = function(args)
      update(args.buf)
    end,
  })
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) then
      update(buf)
    end
  end
end

function M.disable()
  vim.api.nvim_clear_autocmds({ group = augroup })
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_valid(buf) then
      vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
    end
  end
end

return M
