-- Pure-text LaTeX snippets, defined as tables and expanded by a loop.
-- Row format: { trigger, expansion, opts? }. Opts letters are the UltiSnips ones
-- (i = inside words, A = auto, b = line start, r = pattern) plus m = math only.
-- Rows without opts use the table's default (second argument to text_snippets).
local tex = require("snip_utils.tex")

local snippets = {}
local function add(list)
  vim.list_extend(snippets, list)
end

-- Greek letters: type e.g. \a then <Tab>.
add(tex.text_snippets({
  { [[\G]], [[\Gamma]] },
  { [[\D]], [[\Delta]] },
  { [[\L]], [[\Lambda]] },
  { [[\F]], [[\Phi]] },
  { [[\P]], [[\Pi]] },
  { [[\C]], [[\Psi]] },
  { [[\S]], [[\Sigma]] },
  { [[\U]], [[\Theta]] },
  { [[\Y]], [[\Upsilon]] },
  { [[\J]], [[\Xi]] },
  { [[\O]], [[\Omega]] },
  { [[\a]], [[\alpha]] },
  { [[\b]], [[\beta]] },
  { [[\g]], [[\gamma]] },
  { [[\d]], [[\delta]] },
  { [[\e]], [[\epsilon]] },
  { [[\z]], [[\zeta]] },
  { [[\h]], [[\eta]] },
  { [[\u]], [[\theta]] },
  { [[\i]], [[\iota]] },
  { [[\k]], [[\kappa]] },
  { [[\l]], [[\lambda]] },
  { [[\m]], [[\mu]] },
  { [[\n]], [[\nu]] },
  { [[\j]], [[\xi]] },
  { [[\p]], [[\pi]] },
  { [[\r]], [[\rho]] },
  { [[\s]], [[\sigma]] },
  { [[\t]], [[\tau]] },
  { [[\y]], [[\upsilon]] },
  { [[\f]], [[\phi]] },
  { [[\x]], [[\chi]] },
  { [[\c]], [[\psi]] },
  { [[\o]], [[\omega]] },
  { [[\dg]], [[\digamma]] },
  { [[\ve]], [[\varepsilon]] },
  { [[\vf]], [[\varphi]] },
  { [[\vp]], [[\varpi]] },
  { [[\vr]], [[\varrho]] },
  { [[\vs]], [[\varsigma]] },
  { [[\vu]], [[\vartheta]] },
}, "i"))

-- Autosnippets that fire anywhere (text or math).
add(tex.text_snippets({
  { "=>", [[\implies]] },
  { "=<", [[\impliedby]] },
  { ":=", [[\coloneqq ]] },
  { "!=", [[\neq ]] },
  { "<=", [[\le ]] },
  { ">=", [[\ge ]] },
  { ">>", [[\gg]] },
  { "<<", [[\ll]] },
  { "~~", [[\sim ]] },
  { "||", [[\mid ]] },
  { "ooo", [[\infty]] },
  { "NN", [[\N]] },
  { "Nn", [[\cap ]] },
  { "UU", [[\cup ]] },
  { "OO", [[\O]] },
  { "RR", [[\R]] },
  { "QQ", [[\Q]] },
  { "ZZ", [[\Z]] },
  { "<!", [[\triangleleft ]] },
  { "<>", [[\diamond ]] },
  { "HH", [[\mathbb{H}]] },
  { "lll", [[\ell]] },
  { "R0+", [[\R_0^+]] },
  { "letw", [[Let $\Omega \subset \C$ be open.]] },
}, "iA"))

-- Math only, expanded with <Tab>.
add(tex.text_snippets({
  { "sdl", [[\ltimes ]] },
  { "rdl", [[\rtimes ]] },
  { "op", [[\oplus ]], priority = tex.LOW },
  { "ot", [[\otimes ]], priority = tex.LOW },
  { "AA", [[\forall ]] },
}, "im"))

-- Math only, automatic.
add(tex.text_snippets({
  { "sr", "^2" },
  { "inv", "^{-1}" },
  { "invs", "^{-1}" },
  { "compl", "^{c}" },
  { "EE", [[\exists ]] },
  { "xnn", "x_{n}" },
  { "ynn", "y_{n}" },
  { "xii", "x_{i}" },
  { "yii", "y_{i}" },
  { "xjj", "x_{j}" },
  { "yjj", "y_{j}" },
  { "xp1", "x_{n+1}" },
  { "xmm", "x_{m}" },
  { "nabl", [[\nabla ]] },
  { "xx", [[\times ]] },
  { "->", [[\to ]] },
  { "<->", [[\leftrightarrow]], priority = 2000 }, -- must beat "->"
  { "!>", [[\mapsto ]] },
  { [[\\\]], [[\setminus]] },
  { "notin", [[\notin ]] },
  { "inn", [[\in ]] },
  { "sss", [[\subset ]], "Am" },
  { "sse", [[\subseteq ]], "Am" },
}, "iAm"))

-- Function names: sin<Tab> -> \sin (math only, not after a backslash).
add(tex.command_snippets({
  "sin", "cos", "cot", "csc", "ln", "log", "exp", "star", "perp",
  "arcsin", "arccos", "arctan", "arccot", "arccsc", "arcsec",
  "pi", "zeta", "int",
}, function(name)
  return "\\" .. name
end))

return snippets
