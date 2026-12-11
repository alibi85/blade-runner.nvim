-- Re-balance keyword color density in modifier-heavy languages (JS/TS, PHP, C/C++, C#)
-- to match Go's visual rhythm using canonical Blade Runner palette colors.
-- Go, Rust, Python, Ruby, SQL, and all other filetypes are skipped completely.
local palette = require("blade-runner.palette")
local util = require("blade-runner.util")

local PINK_NUM = tonumber(palette.pink:sub(2), 16)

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

local function hl_is_pink(name)
  if not name or name == "" then
    return false
  end
  local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false })
  return ok and hl and hl.fg == PINK_NUM
end

local function token_is_keyword_pink(buf, row, col, has_ts, is_current)
  if has_ts then
    local ok, caps = pcall(vim.treesitter.get_captures_at_pos, buf, row, col)
    if ok and caps and #caps > 0 then
      local top = caps[#caps]
      local cap = top.capture
      if cap and (cap:find("^comment") or cap:find("^string")) then
        return false
      end
      return hl_is_pink("@" .. cap)
    end
  end
  if is_current then
    local synid = vim.fn.synID(row + 1, col + 1, 1)
    if synid ~= 0 then
      local sname = vim.fn.synIDattr(synid, "name")
      if sname:find("[Cc]omment") or sname:find("[Ss]tring") then
        return false
      end
      local trans = vim.fn.synIDtrans(synid)
      local fg = vim.fn.synIDattr(trans, "fg#", "gui")
      return fg ~= "" and fg:upper() == palette.pink
    end
  end
  return false
end

local function php_this_allowed(buf, row, col, has_ts, is_current)
  if has_ts then
    local ok, caps = pcall(vim.treesitter.get_captures_at_pos, buf, row, col)
    if ok and caps and #caps > 0 then
      local cap = caps[#caps].capture
      return cap ~= nil and not cap:find("^comment") and not cap:find("^string")
    end
  end
  if is_current then
    local synid = vim.fn.synID(row + 1, col + 1, 1)
    if synid ~= 0 then
      local sname = vim.fn.synIDattr(synid, "name")
      return not sname:find("[Cc]omment") and not sname:find("[Ss]tring")
    end
  end
  return false
end

return util.new_buf_feature({
  namespace = "blade_runner_keyword_balance",
  augroup = "BladeRunnerKeywordBalance",
  update = function(buf, ns)
    local ft = vim.bo[buf].filetype
    local family = FAMILY_BY_FT[ft]
    if not family then
      return
    end
    local table_map = TABLES[family]
    local is_php = (family == "php")
    local is_current = (vim.api.nvim_get_current_buf() == buf)
    local ok_p, parser = pcall(vim.treesitter.get_parser, buf)
    local has_ts = ok_p and parser ~= nil
    if has_ts then
      pcall(parser.parse, parser, true)
    end

    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    for row0, line in ipairs(lines) do
      local row = row0 - 1
      local len = #line
      local pos = 1
      while pos <= len do
        local s, e, word = line:find("([%a_][%w_]*)", pos)
        if not s then
          break
        end
        local col0 = s - 1
        if is_php and s > 1 and line:byte(s - 1) == 36 and word == "this" then
          -- PHP `$this`
          if php_this_allowed(buf, row, col0, has_ts, is_current) then
            vim.api.nvim_buf_set_extmark(buf, ns, row, col0 - 1, {
              end_row = row,
              end_col = e,
              hl_group = ROLE_HL.receiver,
              priority = 190,
            })
          end
        else
          local key = is_php and word:lower() or word
          local role = table_map[key]
          if role and token_is_keyword_pink(buf, row, col0, has_ts, is_current) then
            vim.api.nvim_buf_set_extmark(buf, ns, row, col0, {
              end_row = row,
              end_col = e,
              hl_group = ROLE_HL[role],
              priority = 190,
            })
          end
        end
        pos = e + 1
      end
    end
  end,
})
