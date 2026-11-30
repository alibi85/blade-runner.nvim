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

local function place_bracket(buf, ns, node, depth, ltree, has_children)
  if node:missing() then
    return
  end
  local sr, sc, er, ec = node:range()
  if sr == er and sc == ec then
    return
  end
  if has_children and ltree:language_for_range({ sr, sc, er, ec }) ~= ltree then
    return
  end
  vim.api.nvim_buf_set_extmark(buf, ns, sr, sc, {
    end_row = er,
    end_col = ec,
    hl_group = groups[((math.max(depth, 1) - 1) % #groups) + 1],
    priority = 200,
  })
end

local function walk_ast(buf, ns, node, depth, ltree, has_children)
  local local_d = depth
  for child in node:iter_children() do
    if child:child_count() == 0 then
      if not child:named() then
        local t = child:type()
        if open_br[t] then
          local_d = local_d + 1
          place_bracket(buf, ns, child, local_d, ltree, has_children)
        elseif close_br[t] then
          place_bracket(buf, ns, child, math.max(local_d, 1), ltree, has_children)
          local_d = math.max(local_d - 1, depth)
        end
      end
    else
      walk_ast(buf, ns, child, local_d, ltree, has_children)
    end
  end
end

return util.new_buf_feature({
  namespace = "blade_runner_rainbow_brackets",
  augroup = "BladeRunnerRainbowBrackets",
  update = function(buf, ns)
    local ok, parser = pcall(vim.treesitter.get_parser, buf)
    if not ok or not parser then
      return
    end
    pcall(parser.parse, parser, true)
    parser:for_each_tree(function(tree, ltree)
      if ltree and skip_langs[ltree:lang()] then
        return
      end
      local root = tree:root()
      if root then
        local has_children = ltree ~= nil and next(ltree:children()) ~= nil
        walk_ast(buf, ns, root, 0, ltree, has_children)
      end
    end)
  end,
})
