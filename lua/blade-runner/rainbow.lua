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

local function place_bracket(buf, node, depth)
  if node:missing() then
    return
  end
  local sr, sc, er, ec = node:range()
  if sr == er and sc == ec then
    return
  end
  vim.api.nvim_buf_set_extmark(buf, ns, sr, sc, {
    end_row = er,
    end_col = ec,
    hl_group = groups[((math.max(depth, 1) - 1) % #groups) + 1],
    priority = 200,
  })
end

local function walk_ast(buf, node, depth)
  -- Local depth per parent node isolates unclosed brackets in ERROR nodes
  -- from shifting colors in subsequent functions or sibling statements.
  local local_d = depth
  for child in node:iter_children() do
    if child:child_count() == 0 then
      if not child:named() then
        local t = child:type()
        if open_br[t] then
          local_d = local_d + 1
          place_bracket(buf, child, local_d)
        elseif close_br[t] then
          place_bracket(buf, child, math.max(local_d, 1))
          local_d = math.max(local_d - 1, depth)
        end
      end
    else
      walk_ast(buf, child, local_d)
    end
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
  pcall(parser.parse, parser, true)
  parser:for_each_tree(function(tree)
    local root = tree:root()
    if root then
      walk_ast(buf, root, 0)
    end
  end)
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
  vim.api.nvim_create_autocmd({ "BufEnter", "FileType" }, {
    group = augroup,
    callback = function(args)
      stop_timer(args.buf)
      update(args.buf)
    end,
  })
  vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI" }, {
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
