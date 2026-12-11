-- Bold curated SQL keywords inside string literals (parity with Zed injections/sql)
local util = require("blade-runner.util")

local SQL_KEYWORDS = {
  ["ABS"] = true, ["ACTION"] = true, ["ADD"] = true, ["ALL"] = true, ["ALTER"] = true,
  ["ALWAYS"] = true, ["ANALYZE"] = true, ["AND"] = true, ["ANY"] = true, ["ARRAY_AGG"] = true,
  ["AS"] = true, ["ASC"] = true, ["AVG"] = true, ["BEGIN"] = true, ["BETWEEN"] = true,
  ["BIGINT"] = true, ["BOOLEAN"] = true, ["BOOL_AND"] = true, ["BOOL_OR"] = true, ["BY"] = true,
  ["BYTEA"] = true, ["CASCADE"] = true, ["CASE"] = true, ["CAST"] = true, ["CEIL"] = true,
  ["CHECK"] = true, ["COALESCE"] = true, ["COLUMN"] = true, ["COMMIT"] = true, ["CONCAT"] = true,
  ["CONFLICT"] = true, ["CONSTRAINT"] = true, ["COUNT"] = true, ["CREATE"] = true, ["CROSS"] = true,
  ["CURRENT"] = true, ["CURRENT_DATE"] = true, ["CURRENT_TIMESTAMP"] = true, ["DATE_TRUNC"] = true, ["DECIMAL"] = true,
  ["DEFAULT"] = true, ["DELETE"] = true, ["DENSE_RANK"] = true, ["DESC"] = true, ["DISTINCT"] = true,
  ["DO"] = true, ["DROP"] = true, ["ELSE"] = true, ["END"] = true, ["ENUM"] = true,
  ["EXCEPT"] = true, ["EXCLUDED"] = true, ["EXISTS"] = true, ["EXPLAIN"] = true, ["EXTRACT"] = true,
  ["FALSE"] = true, ["FETCH"] = true, ["FILTER"] = true, ["FIRST"] = true, ["FLOOR"] = true,
  ["FOLLOWING"] = true, ["FOR"] = true, ["FOREIGN"] = true, ["FROM"] = true, ["FULL"] = true,
  ["FUNCTION"] = true, ["GENERATED"] = true, ["GENERATE_SERIES"] = true, ["GREATEST"] = true, ["GROUP"] = true,
  ["HAVING"] = true, ["IDENTITY"] = true, ["IF"] = true, ["ILIKE"] = true, ["IN"] = true,
  ["INDEX"] = true, ["INNER"] = true, ["INSERT"] = true, ["INTEGER"] = true, ["INTERSECT"] = true,
  ["INTERVAL"] = true, ["INTO"] = true, ["IS"] = true, ["ISOLATION"] = true, ["JOIN"] = true,
  ["JSONB"] = true, ["JSONB_AGG"] = true, ["JSON_AGG"] = true, ["KEY"] = true, ["LAG"] = true,
  ["LAST"] = true, ["LATERAL"] = true, ["LEAD"] = true, ["LEAST"] = true, ["LEFT"] = true,
  ["LENGTH"] = true, ["LEVEL"] = true, ["LIKE"] = true, ["LIMIT"] = true, ["LOCAL"] = true,
  ["LOCKED"] = true, ["LOWER"] = true, ["MATCHED"] = true, ["MATERIALIZED"] = true, ["MAX"] = true,
  ["MERGE"] = true, ["MIN"] = true, ["NATURAL"] = true, ["NEXT"] = true, ["NO"] = true,
  ["NOT"] = true, ["NOTHING"] = true, ["NOW"] = true, ["NOWAIT"] = true, ["NULL"] = true,
  ["NULLIF"] = true, ["NULLS"] = true, ["NUMERIC"] = true, ["OFFSET"] = true, ["ON"] = true,
  ["ONLY"] = true, ["OR"] = true, ["ORDER"] = true, ["OUTER"] = true, ["OVER"] = true,
  ["PARTITION"] = true, ["PRECEDING"] = true, ["PRIMARY"] = true, ["PROCEDURE"] = true, ["QUALIFY"] = true,
  ["RANGE"] = true, ["RANK"] = true, ["RECURSIVE"] = true, ["REFERENCES"] = true, ["RELEASE"] = true,
  ["RENAME"] = true, ["REPLACE"] = true, ["RESTRICT"] = true, ["RETURNING"] = true, ["RETURNS"] = true,
  ["RIGHT"] = true, ["ROLLBACK"] = true, ["ROUND"] = true, ["ROW"] = true, ["ROWS"] = true,
  ["ROW_NUMBER"] = true, ["SAVEPOINT"] = true, ["SCHEMA"] = true, ["SELECT"] = true, ["SEQUENCE"] = true,
  ["SET"] = true, ["SHARE"] = true, ["SIMILAR"] = true, ["SKIP"] = true, ["SMALLINT"] = true,
  ["SOME"] = true, ["STORED"] = true, ["STRING_AGG"] = true, ["SUBSTRING"] = true, ["SUM"] = true,
  ["TABLE"] = true, ["TEMP"] = true, ["TEMPORARY"] = true, ["THEN"] = true, ["TIMESTAMP"] = true,
  ["TIMESTAMPTZ"] = true, ["TO"] = true, ["TRANSACTION"] = true, ["TRIGGER"] = true, ["TRIM"] = true,
  ["TRUE"] = true, ["TRUNCATE"] = true, ["TYPE"] = true, ["UNBOUNDED"] = true, ["UNION"] = true,
  ["UNIQUE"] = true, ["UNNEST"] = true, ["UPDATE"] = true, ["UPPER"] = true, ["USING"] = true,
  ["VALUES"] = true, ["VARCHAR"] = true, ["VIEW"] = true, ["WHEN"] = true, ["WHERE"] = true,
  ["WINDOW"] = true, ["WITH"] = true, ["ZONE"] = true,
}

local STRING_NODES = {
  raw_string_literal = true,
  interpreted_string_literal = true,
  string_literal = true,
  string = true,
  template_string = true,
}

local EXCLUDED_CHILD_NODES = {
  escape_sequence = true,
  interpolation = true,
  template_substitution = true,
  interpolated_expression = true,
  embedded_template = true,
  format_specifier = true,
}

local ESCAPE_DELIM_CHARS = {
  n = true, t = true, r = true, ["0"] = true, a = true, b = true, f = true, v = true,
}

local set_extmark = vim.api.nvim_buf_set_extmark

local function collect_excluded(node, out, min_row, max_row)
  local count = node:child_count()
  for i = 0, count - 1 do
    local child = node:child(i)
    local sr, sc, er, ec = child:range()
    if sr > max_row then
      break
    end
    if er >= min_row then
      if EXCLUDED_CHILD_NODES[child:type()] then
        out[#out + 1] = { sr, sc, er, ec }
      elseif child:child_count() > 0 then
        collect_excluded(child, out, min_row, max_row)
      end
    end
  end
end

local function overlaps_excluded(excluded, row, c0, c1)
  for i = 1, #excluded do
    local ex = excluded[i]
    local sr, sc, er, ec = ex[1], ex[2], ex[3], ex[4]
    if row >= sr and row <= er then
      local ex_start = (row == sr) and sc or 0
      local ex_end = (row == er) and ec or math.huge
      if c0 < ex_end and c1 > ex_start then
        return true
      end
    end
  end
  return false
end

local function preceded_by_escape(line, s)
  if s < 3 then
    return false
  end
  if not ESCAPE_DELIM_CHARS[line:sub(s - 1, s - 1)] then
    return false
  end
  local bs = 0
  local i = s - 2
  while i >= 1 and line:byte(i) == 92 do
    bs = bs + 1
    i = i - 1
  end
  return (bs % 2) == 1
end

local function is_word_byte(b)
  return (b >= 65 and b <= 90) or (b >= 97 and b <= 122) or (b >= 48 and b <= 57) or b == 95
end

local function highlight_sql_in_range(buf, ns, range_lines, base_row, sr, sc, er, ec, excluded, clip_start, clip_end)
  local r0 = sr > clip_start and sr or clip_start
  local r1 = er < clip_end and er or clip_end
  local has_excluded = #excluded > 0
  for row = r0, r1 do
    local line = range_lines[row - base_row + 1]
    if line and line:find("[A-Z]") then
      local llen = #line
      local col_start = (row == sr) and (sc + 1) or 1
      local col_end = (row == er) and ec or llen
      if col_end >= col_start then
        local pos = col_start
        while pos <= col_end do
          local s, e = line:find("[A-Z][A-Z0-9_]*", pos)
          if not s or s > col_end then
            break
          end
          if e > col_end then
            e = col_end
          end
          local word = line:sub(s, e)
          if SQL_KEYWORDS[word] then
            local prev_ok = (s == 1) or (not is_word_byte(line:byte(s - 1))) or preceded_by_escape(line, s)
            local next_ok = (e >= llen) or (not is_word_byte(line:byte(e + 1)))
            if prev_ok and next_ok and (not has_excluded or not overlaps_excluded(excluded, row, s - 1, e)) then
              set_extmark(buf, ns, row, s - 1, {
                end_row = row,
                end_col = e,
                hl_group = "BladeRunnerSqlKeyword",
                priority = 180,
              })
            end
          end
          pos = e + 1
        end
      end
    end
  end
end

-- Binary-search first child whose end_row >= start_row on large sibling lists (O(log N)).
local function first_overlapping_child(node, count, start_row)
  if count <= 32 then
    return 0
  end
  local lo, hi = 0, count - 1
  local ans = count
  while lo <= hi do
    local mid = math.floor((lo + hi) * 0.5)
    local _, _, mer, _ = node:child(mid):range()
    if mer >= start_row then
      ans = mid
      hi = mid - 1
    else
      lo = mid + 1
    end
  end
  return ans
end

local function walk_range(buf, ns, range_lines, base_row, node, start_row, end_row)
  if STRING_NODES[node:type()] then
    local sr, sc, er, ec = node:range()
    local excluded = {}
    if node:child_count() > 0 then
      collect_excluded(node, excluded, start_row, end_row)
    end
    highlight_sql_in_range(buf, ns, range_lines, base_row, sr, sc, er, ec, excluded, start_row, end_row)
    return
  end
  local count = node:child_count()
  if count == 0 then
    return
  end
  local idx = first_overlapping_child(node, count, start_row)
  for i = idx, count - 1 do
    local child = node:child(i)
    local csr, _, cer, _ = child:range()
    if csr > end_row then
      break
    end
    if cer >= start_row then
      walk_range(buf, ns, range_lines, base_row, child, start_row, end_row)
    end
  end
end

return util.new_buf_feature({
  namespace = "blade_runner_sql_strings",
  augroup = "BladeRunnerSqlStrings",
  update = function(buf, ns, ranges)
    if vim.bo[buf].filetype == "" then
      return
    end
    local ok, parser = pcall(vim.treesitter.get_parser, buf)
    if not ok or not parser then
      return
    end
    if not ranges then
      ranges = { { 0, vim.api.nvim_buf_line_count(buf) - 1 } }
    end
    local lines_by_range = {}
    for i = 1, #ranges do
      local r = ranges[i]
      pcall(parser.parse, parser, { r[1], r[2] + 1 })
      lines_by_range[i] = vim.api.nvim_buf_get_lines(buf, r[1], r[2] + 1, false)
    end

    parser:for_each_tree(function(tree)
      local root = tree:root()
      if not root then
        return
      end
      local rsr, _, rer, _ = root:range()
      for i = 1, #ranges do
        local sr, er = ranges[i][1], ranges[i][2]
        if rer >= sr and rsr <= er then
          walk_range(buf, ns, lines_by_range[i], sr, root, sr, er)
        end
      end
    end)
  end,
})
