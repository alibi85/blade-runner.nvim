local M = {}

local ns = vim.api.nvim_create_namespace("blade_runner_rainbow_brackets")
local augroup = vim.api.nvim_create_augroup("BladeRunnerRainbowBrackets", { clear = true })
local timers = {}
local MAX_LINES = 15000
local DEBOUNCE_MS = 40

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

local function stop_timer(buf)
  local t = timers[buf]
  if t then
    timers[buf] = nil
    pcall(t.stop, t)
    pcall(t.close, t)
  end
end

local function update(buf)
  if not vim.api.nvim_buf_is_valid(buf) then
    stop_timer(buf)
    return
  end
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)

  if vim.api.nvim_buf_line_count(buf) > MAX_LINES then
    return
  end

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

local function schedule_update(buf)
  stop_timer(buf)
  local uv = vim.uv or vim.loop
  if not uv or not uv.new_timer then
    update(buf)
    return
  end
  local t = uv.new_timer()
  timers[buf] = t
  t:start(DEBOUNCE_MS, 0, vim.schedule_wrap(function()
    stop_timer(buf)
    update(buf)
  end))
end

function M.enable()
  vim.api.nvim_clear_autocmds({ group = augroup })
  vim.api.nvim_create_autocmd({ "BufEnter", "FileType", "TextChanged" }, {
    group = augroup,
    callback = function(args)
      stop_timer(args.buf)
      update(args.buf)
    end,
  })
  vim.api.nvim_create_autocmd("TextChangedI", {
    group = augroup,
    callback = function(args)
      schedule_update(args.buf)
    end,
  })
  vim.api.nvim_create_autocmd("BufWipeout", {
    group = augroup,
    callback = function(args)
      stop_timer(args.buf)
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
  for buf in pairs(timers) do
    stop_timer(buf)
  end
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_valid(buf) then
      vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
    end
  end
end

return M
