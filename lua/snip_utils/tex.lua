-- Shared helpers for the LaTeX snippets in snippets/tex/.
-- This lives outside snippets/ so LuaSnip's loader doesn't try to load it as a
-- snippet file. After editing it, restart nvim (`require` caches the module).
local ls = require("luasnip")
local make_condition = require("luasnip.extras.conditions").make_condition
local line_begin = require("luasnip.extras.conditions.expand").line_begin

local s, sn, t, i, d = ls.snippet, ls.snippet_node, ls.text_node, ls.insert_node, ls.dynamic_node

local M = {}

--- Priority for short manual triggers that also fire inside words (m, ot, {, …).
--- LuaSnip has no longest-match rule, so without this `m` would steal the end of
--- `sum`/`lim`/`\m` and `ot` the end of `arccot`. (Default priority is 1000.)
M.LOW = 500

--- True when the cursor is in a vimtex math zone ($…$, \[…\], align, …).
--- This reads vimtex's syntax groups, so keep treesitter highlighting off for tex.
M.in_math = make_condition(function()
  return vim.fn["vimtex#syntax#in_mathzone"]() == 1
end)

--- Condition: the character just before the matched trigger is not `char`.
--- Replaces the Python lookbehinds (?<!\\) and (?<!i) from UltiSnips.
function M.not_after(char)
  return make_condition(function(line_to_cursor, matched_trigger)
    local pos = #line_to_cursor - #matched_trigger
    return pos < 1 or line_to_cursor:sub(pos, pos) ~= char
  end)
end

--- Build a snippet context from UltiSnips-style option letters:
---   i  expand inside words (wordTrig = false); default is word-boundary only
---   b  only at the start of a line
---   A  autosnippet
---   r  trigger is a Lua pattern
---   m  only inside math (this replaces `context "math()"`)
--- `extra` is merged in as-is (e.g. priority); an extra `condition` is ANDed
--- with the ones implied by the option letters.
function M.ctx(trig, desc, opts, extra)
  opts = opts or ""
  local function has(flag)
    return opts:find(flag, 1, true) ~= nil
  end

  local c = { trig = trig, desc = desc }
  if has("i") then c.wordTrig = false end
  if has("r") then c.trigEngine = "pattern" end
  if has("A") then c.snippetType = "autosnippet" end

  local cond
  if has("b") then cond = line_begin end
  if has("m") then
    cond = cond and cond * M.in_math or M.in_math
    c.show_condition = M.in_math
  end
  for k, v in pairs(extra or {}) do
    if k == "condition" then
      cond = cond and cond * v or v
    else
      c[k] = v
    end
  end
  c.condition = cond
  return c
end

--- Plain-text snippets from rows of { trigger, expansion, opts?, priority = n? }.
--- A row without its own opts string uses `default_opts`.
function M.text_snippets(rows, default_opts)
  local snips = {}
  for _, row in ipairs(rows) do
    local extra = row.priority and { priority = row.priority } or nil
    table.insert(snips, s(M.ctx(row[1], row[2], row[3] or default_opts, extra), t(row[2])))
  end
  return snips
end

--- Manual math snippets that turn a bare name into a command (sin -> \sin).
--- `render` maps the name to its expansion. They don't fire after a backslash,
--- and wordTrig keeps `cot` from firing inside `arccot`.
function M.command_snippets(names, render)
  local snips = {}
  local extra = { condition = M.not_after("\\") }
  for _, name in ipairs(names) do
    local out = render(name)
    table.insert(snips, s(M.ctx(name, out, "m", extra), t(out)))
  end
  return snips
end

--- Dynamic-node function for ${VISUAL}: pre-fills the insert node with the
--- text that was selected and cut with <Tab> before expanding. Use as d(n, get_visual).
function M.get_visual(_, parent)
  local selected = parent.snippet.env.LS_SELECT_RAW
  if #selected > 0 then
    return sn(nil, i(1, selected))
  end
  return sn(nil, i(1))
end

--- Insert node `jump` whose default text is copied (and optionally transformed
--- by `fn`) from node `src`, like UltiSnips ${3:$2}. It keeps following `src`
--- as you type in it.
function M.default_from(jump, src, fn)
  return d(jump, function(args)
    local text = args[1][1] or ""
    return sn(nil, i(1, fn and fn(text) or text))
  end, { src })
end

--- Turn arbitrary text into something safe for a \label{} (Python's \W+ -> "-").
function M.label_safe(text)
  return (text:gsub("[^%w_]+", "-"))
end

return M
