-- Re-balance keyword color density in modifier-heavy languages (JS/TS, PHP, C/C++, C#)
-- to match Go's visual rhythm using canonical Blade Runner palette colors.
-- Go, Rust, Python, Ruby, SQL, and all other filetypes are skipped completely.
local palette = require("blade-runner.palette")
local util = require("blade-runner.util")

local PINK_NUM = tonumber(palette.pink:sub(2), 16)
local set_extmark = vim.api.nvim_buf_set_extmark

local FAMILY_BY_FT = {
  typescript = "js_ts",
  typescriptreact = "js_ts",
  javascript = "js_ts",
  javascriptreact = "js_ts",
  php = "php",
  c = "c_cpp",
  cpp = "c_cpp",
  objc = "c_cpp",
  objcpp = "c_cpp",
  cs = "cs",
}

local ROLE_HL = {
  modifier = "BladeRunnerModifier",
  literal = "BladeRunnerLiteral",
  receiver = "BladeRunnerReceiver",
  primitive = "BladeRunnerPrimitive",
}

local function make_table(specs)
  local t = {}
  for role, words in pairs(specs) do
    for _, w in ipairs(words) do
      t[w] = role
    end
  end
  return t
end

local COMMON_MODS = { "public", "private", "protected", "static", "const" }

local TABLES = {
  js_ts = make_table({
    modifier = vim.list_extend(vim.deepcopy(COMMON_MODS), { "readonly", "abstract", "override", "declare", "export" }),
    literal = { "true", "false", "null", "undefined" },
    receiver = { "this", "super" },
  }),
  php = make_table({
    modifier = vim.list_extend(vim.deepcopy(COMMON_MODS), { "readonly", "abstract", "declare", "final" }),
    literal = { "true", "false", "null" },
    primitive = { "int", "float", "bool", "void", "string", "object", "array", "mixed", "callable", "iterable", "never" },
  }),
  c_cpp = make_table({
    modifier = vim.list_extend(vim.deepcopy(COMMON_MODS), {
      "override", "final", "extern", "virtual", "volatile",
      "constexpr", "consteval", "constinit", "inline", "explicit", "mutable", "noexcept", "friend", "typename",
    }),
    literal = { "true", "false", "nullptr" },
    receiver = { "this" },
    primitive = {
      "int", "float", "bool", "void", "long", "short", "char", "double",
      "auto", "signed", "unsigned", "wchar_t", "char8_t", "char16_t", "char32_t",
    },
  }),
  cs = make_table({
    modifier = vim.list_extend(vim.deepcopy(COMMON_MODS), {
      "readonly", "abstract", "override", "extern", "virtual", "volatile",
      "internal", "sealed", "partial", "unsafe", "ref", "out", "params", "required",
    }),
    literal = { "true", "false", "null" },
    receiver = { "this", "base" },
    primitive = {
      "int", "float", "bool", "void", "string", "object", "long", "short", "char", "double",
      "uint", "ulong", "ushort", "byte", "sbyte", "decimal", "nint", "nuint", "dynamic",
    },
  }),
}

-- Per-colorscheme caches cleared on enable()
local hl_pink_cache = {}
local syn_info_cache = {}

local function hl_is_pink(name)
  if not name or name == "" then
    return false
  end
  local cached = hl_pink_cache[name]
  if cached ~= nil then
    return cached
  end
  local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false })
  local res = (ok and hl and hl.fg == PINK_NUM) or false
  hl_pink_cache[name] = res
  return res
end

local function get_syn_info(synid)
  local cached = syn_info_cache[synid]
  if cached ~= nil then
    return cached
  end
  local sname = vim.fn.synIDattr(synid, "name")
  local blocked = (sname:find("[Cc]omment") ~= nil) or (sname:find("[Ss]tring") ~= nil)
  local pink = false
  if not blocked then
    local trans = vim.fn.synIDtrans(synid)
    local fg = vim.fn.synIDattr(trans, "fg#", "gui")
    pink = (fg ~= "" and fg:upper() == palette.pink)
  end
  local info = { blocked = blocked, pink = pink }
  syn_info_cache[synid] = info
  return info
end

local function overlaps_blocked(blocked, row, sc, ec)
  for i = 1, #blocked do
    local b = blocked[i]
    if row >= b[1] and row <= b[3] then
      local bs = (row == b[1]) and b[2] or 0
      local be = (row == b[3]) and b[4] or math.huge
      if sc < be and ec > bs then
        return true
      end
    end
  end
  return false
end

-- Fast single-pass Tree-sitter query iteration over each visible range
local function update_treesitter(buf, ns, parser, ranges, table_map, is_php)
  local lines_by_range = {}
  for i = 1, #ranges do
    local r = ranges[i]
    pcall(parser.parse, parser, { r[1], r[2] + 1 })
    lines_by_range[i] = vim.api.nvim_buf_get_lines(buf, r[1], r[2] + 1, false)
  end

  parser:for_each_tree(function(tree, ltree)
    local root = tree:root()
    if not root or not ltree then
      return
    end
    local lang = ltree:lang()
    local query = vim.treesitter.query.get(lang, "highlights")
    if not query then
      return
    end
    local captures = query.captures
    local rsr, _, rer, _ = root:range()

    for i = 1, #ranges do
      local sr_lim, er_lim = ranges[i][1], ranges[i][2]
      if rer >= sr_lim and rsr <= er_lim then
        local range_lines = lines_by_range[i]
        local blocked = {}
        local candidates = {}

        for id, node, meta in query:iter_captures(root, buf, sr_lim, er_lim + 1) do
          local cap = captures[id]
          if cap then
            local sr, sc, er, ec = node:range()
            if cap:find("^comment") or cap:find("^string") then
              if er >= sr_lim and sr <= er_lim then
                blocked[#blocked + 1] = { sr, sc, er, ec }
              end
            elseif sr == er and sr >= sr_lim and sr <= er_lim and (ec - sc) <= 10 then
              local line = range_lines[sr - sr_lim + 1]
              if line then
                local word = line:sub(sc + 1, ec)
                local role = nil
                local m_sc = sc
                local php_this = false
                if is_php and word == "$this" then
                  role = "receiver"
                  php_this = true
                elseif is_php and word == "this" and sc > 0 and line:byte(sc) == 36 then
                  role = "receiver"
                  m_sc = sc - 1
                  php_this = true
                else
                  local key = is_php and word:lower() or word
                  role = table_map[key]
                end

                if role then
                  local prio = (meta and meta.priority) or 100
                  local pkey = sr * 65536 + m_sc
                  local prev = candidates[pkey]
                  if not prev or prio >= prev.prio then
                    candidates[pkey] = {
                      prio = prio,
                      cap = cap,
                      row = sr,
                      sc = m_sc,
                      ec = ec,
                      role = role,
                      php_this = php_this,
                    }
                  end
                end
              end
            end
          end
        end

        local has_blocked = #blocked > 0
        for _, c in pairs(candidates) do
          if not has_blocked or not overlaps_blocked(blocked, c.row, c.sc, c.ec) then
            if c.php_this or hl_is_pink("@" .. c.cap) then
              set_extmark(buf, ns, c.row, c.sc, {
                end_row = c.row,
                end_col = c.ec,
                hl_group = ROLE_HL[c.role],
                priority = 190,
              })
            end
          end
        end
      end
    end
  end)
end

-- Fast viewport-scoped Vim regex syntax fallback (when no Tree-sitter parser is active)
local function update_regex(buf, ns, ranges, table_map, is_php)
  if vim.api.nvim_get_current_buf() ~= buf then
    return
  end
  for i = 1, #ranges do
    local sr_lim, er_lim = ranges[i][1], ranges[i][2]
    local lines = vim.api.nvim_buf_get_lines(buf, sr_lim, er_lim + 1, false)
    for idx = 1, #lines do
      local line = lines[idx]
      local row = sr_lim + idx - 1
      local len = #line
      local pos = 1
      while pos <= len do
        local s, e, word = line:find("([%a_][%w_]*)", pos)
        if not s then
          break
        end
        local col0 = s - 1
        if is_php and s > 1 and line:byte(s - 1) == 36 and word == "this" then
          local synid = vim.fn.synID(row + 1, col0 + 1, 1)
          if synid ~= 0 and not get_syn_info(synid).blocked then
            set_extmark(buf, ns, row, col0 - 1, {
              end_row = row,
              end_col = e,
              hl_group = ROLE_HL.receiver,
              priority = 190,
            })
          end
        else
          local key = is_php and word:lower() or word
          local role = table_map[key]
          if role then
            local synid = vim.fn.synID(row + 1, col0 + 1, 1)
            if synid ~= 0 and get_syn_info(synid).pink then
              set_extmark(buf, ns, row, col0, {
                end_row = row,
                end_col = e,
                hl_group = ROLE_HL[role],
                priority = 190,
              })
            end
          end
        end
        pos = e + 1
      end
    end
  end
end

return util.new_buf_feature({
  namespace = "blade_runner_keyword_balance",
  augroup = "BladeRunnerKeywordBalance",
  on_enable = function()
    hl_pink_cache = {}
    syn_info_cache = {}
  end,
  update = function(buf, ns, ranges)
    local ft = vim.bo[buf].filetype
    local family = FAMILY_BY_FT[ft]
    if not family then
      return
    end
    if not ranges then
      ranges = { { 0, vim.api.nvim_buf_line_count(buf) - 1 } }
    end
    local table_map = TABLES[family]
    local is_php = (family == "php")
    local ok_p, parser = pcall(vim.treesitter.get_parser, buf)
    if ok_p and parser then
      update_treesitter(buf, ns, parser, ranges, table_map, is_php)
    else
      update_regex(buf, ns, ranges, table_map, is_php)
    end
  end,
})
