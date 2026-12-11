local util = require("blade-runner.util")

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
local skip_langs = { markdown = true, markdown_inline = true, comment = true }

local set_extmark = vim.api.nvim_buf_set_extmark

local function place_bracket(buf, ns, node, sr, sc, er, ec, depth, ltree, has_children)
  if node:missing() then
    return
  end
  if sr == er and sc == ec then
    return
  end
  if has_children and ltree:language_for_range({ sr, sc, er, ec }) ~= ltree then
    return
  end
  set_extmark(buf, ns, sr, sc, {
    end_row = er,
    end_col = ec,
    hl_group = groups[((math.max(depth, 1) - 1) % #groups) + 1],
    priority = 200,
  })
end

-- Exact depth-preserving viewport walk:
-- Non-leaf subtrees receive `local_d` by value and never mutate their parent's
-- `local_d`, so any non-leaf subtree ending before `start_row` can be skipped
-- without affecting bracket nesting depth inside `[start_row, end_row]`.
local function walk_range(buf, ns, node, depth, ltree, has_children, start_row, end_row)
  local local_d = depth
  local count = node:child_count()
  for i = 0, count - 1 do
    local child = node:child(i)
    local csr, csc, cer, cec = child:range()
    if csr > end_row then
      break
    end
    if child:child_count() == 0 then
      if not child:named() then
        local t = child:type()
        if open_br[t] then
          local_d = local_d + 1
          if cer >= start_row then
            place_bracket(buf, ns, child, csr, csc, cer, cec, local_d, ltree, has_children)
          end
        elseif close_br[t] then
          if cer >= start_row then
            place_bracket(buf, ns, child, csr, csc, cer, cec, math.max(local_d, 1), ltree, has_children)
          end
          local_d = math.max(local_d - 1, depth)
        end
      end
    elseif cer >= start_row then
      walk_range(buf, ns, child, local_d, ltree, has_children, start_row, end_row)
    end
  end
end

return util.new_buf_feature({
  namespace = "blade_runner_rainbow_brackets",
  augroup = "BladeRunnerRainbowBrackets",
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
    for i = 1, #ranges do
      local r = ranges[i]
      pcall(parser.parse, parser, { r[1], r[2] + 1 })
    end
    parser:for_each_tree(function(tree, ltree)
      if ltree and skip_langs[ltree:lang()] then
        return
      end
      local root = tree:root()
      if not root then
        return
      end
      local rsr, _, rer, _ = root:range()
      local has_children = ltree ~= nil and next(ltree:children()) ~= nil
      for i = 1, #ranges do
        local sr, er = ranges[i][1], ranges[i][2]
        if rer >= sr and rsr <= er then
          walk_range(buf, ns, root, 0, ltree, has_children, sr, er)
        end
      end
    end)
  end,
})
