-- Bolds curated uppercase SQL keywords inside string literals (parity with Meslo Glow SQL calt)
local M = {}

local ns = vim.api.nvim_create_namespace("blade_runner_sql_strings")
local augroup = vim.api.nvim_create_augroup("BladeRunnerSqlStrings", { clear = true })
local timers = {}
local MAX_LINES = 15000
local DEBOUNCE_MS = 40

local function stop_timer(buf)
  local t = timers[buf]
  if t then
    timers[buf] = nil
    pcall(t.stop, t)
    pcall(t.close, t)
  end
end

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

local function highlight_sql_in_range(buf, sr, sc, er, ec)
  local lines = vim.api.nvim_buf_get_lines(buf, sr, er + 1, false)
  for i, line in ipairs(lines) do
    local row = sr + i - 1
    local col_start = (row == sr) and (sc + 1) or 1
    local col_end = (row == er) and ec or #line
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
        local prev_c = s > 1 and line:sub(s - 1, s - 1) or ""
        local next_c = e < #line and line:sub(e + 1, e + 1) or ""
        if SQL_KEYWORDS[word] and not prev_c:match("[%w_]") and not next_c:match("[%w_]") then
          vim.api.nvim_buf_set_extmark(buf, ns, row, s - 1, {
            end_row = row,
            end_col = e,
            hl_group = "BladeRunnerSqlKeyword",
            priority = 180,
          })
        end
        pos = e + 1
      end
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
  local trees = parser:parse()
  if not trees or not trees[1] then
    return
  end

  local function walk(node)
    if STRING_NODES[node:type()] then
      local sr, sc, er, ec = node:range()
      highlight_sql_in_range(buf, sr, sc, er, ec)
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
