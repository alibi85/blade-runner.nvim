local M = {}

M.MAX_LINES = 15000
M.DEBOUNCE_MS = 40
M.OVERSCAN = 60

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

local function merge_ranges(list)
  local n = #list
  if n <= 1 then
    return list
  end
  table.sort(list, function(a, b)
    return a[1] < b[1]
  end)
  local merged = { list[1] }
  for i = 2, n do
    local prev = merged[#merged]
    local cur = list[i]
    if cur[1] <= prev[2] + 1 then
      if cur[2] > prev[2] then
        prev[2] = cur[2]
      end
    else
      merged[#merged + 1] = cur
    end
  end
  return merged
end

local function ranges_cover(outer, inner)
  if not outer or not inner then
    return false
  end
  for i = 1, #inner do
    local ir = inner[i]
    local covered = false
    for j = 1, #outer do
      local orng = outer[j]
      if orng[1] <= ir[1] and orng[2] >= ir[2] then
        covered = true
        break
      end
    end
    if not covered then
      return false
    end
  end
  return true
end

--- Compute merged 0-indexed inclusive line ranges for all windows showing `buf`.
--- Returns `visible_raw, padded_ranges` (or `nil, nil` if `buf` is not displayed).
function M.visible_ranges(buf, overscan)
  local wins = vim.fn.win_findbuf(buf)
  if #wins == 0 then
    return nil, nil
  end
  local line_count = vim.api.nvim_buf_line_count(buf)
  if line_count == 0 then
    return nil, nil
  end
  local max_row = line_count - 1
  local pad = overscan or M.OVERSCAN
  local raw = {}
  local padded = {}
  for i = 1, #wins do
    local win = wins[i]
    local w0 = vim.fn.line("w0", win) - 1
    if w0 < 0 then
      w0 = 0
    end
    local w_end = vim.fn.line("w$", win) - 1
    local win_h = vim.api.nvim_win_get_height(win)
    local bot = math.max(w_end, w0 + win_h)
    if bot > max_row then
      bot = max_row
    end
    raw[i] = { w0, bot }
    local ps = w0 - pad
    if ps < 0 then
      ps = 0
    end
    local pe = bot + pad
    if pe > max_row then
      pe = max_row
    end
    padded[i] = { ps, pe }
  end
  return merge_ranges(raw), merge_ranges(padded)
end

--- Create a viewport-scoped, per-buffer debounced feature runner with shared timer & cache management.
function M.new_buf_feature(opts)
  local ns = vim.api.nvim_create_namespace(opts.namespace)
  local augroup = vim.api.nvim_create_augroup(opts.augroup, { clear = true })
  local delay_ms = opts.debounce_ms or M.DEBOUNCE_MS
  local max_lines = opts.max_lines or M.MAX_LINES
  local overscan = opts.overscan or M.OVERSCAN
  local timers = {}
  local cache = {}

  local function stop_timer(buf)
    local t = timers[buf]
    if t then
      timers[buf] = nil
      pcall(t.stop, t)
      pcall(t.close, t)
    end
  end

  local function run(buf, force)
    if not vim.api.nvim_buf_is_valid(buf) then
      stop_timer(buf)
      cache[buf] = nil
      return
    end
    if vim.api.nvim_buf_line_count(buf) > max_lines then
      if cache[buf] ~= nil then
        vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
        cache[buf] = nil
      end
      return
    end
    local raw, ranges = M.visible_ranges(buf, overscan)
    if not ranges then
      return
    end
    local tick = vim.api.nvim_buf_get_changedtick(buf)
    local ft = vim.bo[buf].filetype
    local prev = cache[buf]
    if not force and prev and prev.tick == tick and prev.ft == ft and ranges_cover(prev.ranges, raw) then
      return
    end
    vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
    opts.update(buf, ns, ranges)
    cache[buf] = { tick = tick, ft = ft, ranges = ranges }
  end

  local function schedule(buf)
    stop_timer(buf)
    local uv = vim.uv or vim.loop
    if not uv or not uv.new_timer then
      run(buf, true)
      return
    end
    local t = uv.new_timer()
    timers[buf] = t
    t:start(delay_ms, 0, vim.schedule_wrap(function()
      stop_timer(buf)
      run(buf, true)
    end))
  end

  local feature = {}

  function feature.enable()
    cache = {}
    if opts.on_enable then
      opts.on_enable()
    end
    vim.api.nvim_clear_autocmds({ group = augroup })
    vim.api.nvim_create_autocmd({ "BufEnter", "BufWinEnter", "FileType" }, {
      group = augroup,
      callback = function(args)
        stop_timer(args.buf)
        run(args.buf, false)
      end,
    })
    vim.api.nvim_create_autocmd({ "WinScrolled", "WinResized" }, {
      group = augroup,
      callback = function()
        local seen = {}
        local any = false
        local ev = vim.v.event
        if type(ev) == "table" then
          for win_key, val in pairs(ev) do
            local win = tonumber(win_key)
            if win and vim.api.nvim_win_is_valid(win) then
              local b = vim.api.nvim_win_get_buf(win)
              if not seen[b] then
                seen[b] = true
                any = true
                run(b, false)
              end
            elseif win_key == "windows" and type(val) == "table" then
              for i = 1, #val do
                local w = val[i]
                if vim.api.nvim_win_is_valid(w) then
                  local b = vim.api.nvim_win_get_buf(w)
                  if not seen[b] then
                    seen[b] = true
                    any = true
                    run(b, false)
                  end
                end
              end
            end
          end
        end
        if not any then
          run(vim.api.nvim_get_current_buf(), false)
        end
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
        cache[args.buf] = nil
      end,
    })
    local seen = {}
    for _, win in ipairs(vim.api.nvim_list_wins()) do
      local buf = vim.api.nvim_win_get_buf(win)
      if not seen[buf] and vim.api.nvim_buf_is_loaded(buf) then
        seen[buf] = true
        run(buf, true)
      end
    end
  end

  function feature.disable()
    vim.api.nvim_clear_autocmds({ group = augroup })
    for buf in pairs(timers) do
      stop_timer(buf)
    end
    cache = {}
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.api.nvim_buf_is_valid(buf) then
        vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
      end
    end
  end

  return feature
end

return M
