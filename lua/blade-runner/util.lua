local M = {}

M.MAX_LINES = 15000
M.DEBOUNCE_MS = 40

local CUBE_LEVELS = { 0, 95, 135, 175, 215, 255 }
local cterm_cache = {}

--- Convert a `#RRGGBB` hex color to its nearest xterm-256 color index (16..255).
function M.hex_to_cterm(hex)
  if type(hex) ~= "string" then
    return nil
  end
  local cached = cterm_cache[hex]
  if cached then
    return cached
  end

  local r, g, b = hex:match("^#?(%x%x)(%x%x)(%x%x)$")
  if not r then
    return nil
  end
  r, g, b = tonumber(r, 16), tonumber(g, 16), tonumber(b, 16)

  local best_idx = 16
  local best_dist = math.huge

  for ri = 0, 5 do
    local dr = r - CUBE_LEVELS[ri + 1]
    local dr2 = dr * dr
    for gi = 0, 5 do
      local dg = g - CUBE_LEVELS[gi + 1]
      local dg2 = dg * dg
      for bi = 0, 5 do
        local db = b - CUBE_LEVELS[bi + 1]
        local dist = dr2 + dg2 + db * db
        if dist < best_dist then
          best_dist = dist
          best_idx = 16 + 36 * ri + 6 * gi + bi
        end
      end
    end
  end

  for i = 0, 23 do
    local v = 8 + i * 10
    local dr, dg, db = r - v, g - v, b - v
    local dist = dr * dr + dg * dg + db * db
    if dist < best_dist then
      best_dist = dist
      best_idx = 232 + i
    end
  end

  cterm_cache[hex] = best_idx
  return best_idx
end

--- Create a per-buffer debounced feature runner with shared timer & lifecycle management.
function M.new_buf_feature(opts)
  local ns = vim.api.nvim_create_namespace(opts.namespace)
  local augroup = vim.api.nvim_create_augroup(opts.augroup, { clear = true })
  local delay_ms = opts.debounce_ms or M.DEBOUNCE_MS
  local max_lines = opts.max_lines or M.MAX_LINES
  local timers = {}

  local function stop_timer(buf)
    local t = timers[buf]
    if t then
      timers[buf] = nil
      pcall(t.stop, t)
      pcall(t.close, t)
    end
  end

  local function run(buf)
    if not vim.api.nvim_buf_is_valid(buf) then
      stop_timer(buf)
      return
    end
    vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
    if vim.api.nvim_buf_line_count(buf) > max_lines then
      return
    end
    opts.update(buf, ns)
  end

  local function schedule(buf)
    stop_timer(buf)
    local uv = vim.uv or vim.loop
    if not uv or not uv.new_timer then
      run(buf)
      return
    end
    local t = uv.new_timer()
    timers[buf] = t
    t:start(delay_ms, 0, vim.schedule_wrap(function()
      stop_timer(buf)
      run(buf)
    end))
  end

  local feature = {}

  function feature.enable()
    vim.api.nvim_clear_autocmds({ group = augroup })
    vim.api.nvim_create_autocmd({ "BufEnter", "FileType" }, {
      group = augroup,
      callback = function(args)
        stop_timer(args.buf)
        run(args.buf)
      end,
    })
    vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI" }, {
      group = augroup,
      callback = function(args)
        schedule(args.buf)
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
        run(buf)
      end
    end
  end

  function feature.disable()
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

  return feature
end

return M
