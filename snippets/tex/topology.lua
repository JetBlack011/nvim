-- Low-dimensional topology snippets. These are new, not ported from UltiSnips.
-- Delete any you don't use. Opts letters: i = inside words, A = auto,
-- b = line start, r = Lua pattern, m = math only.
local tex = require("snip_utils.tex")
local ctx, default_from = tex.ctx, tex.default_from

local function capture(n)
  return f(function(_, snip) return snip.captures[n] end)
end

local snippets = {
  -- Spheres, tori, disks, balls, R^n, C^n get superscripts: S3 -> S^3, \R3 -> \R^3.
  -- This beats the generic x1 -> x_1 auto-subscript; type S__ for S_{...}.
  s(ctx("([STDBRC])(%d)", "Superscript dimension", "rAm", { priority = 1500 }),
    { capture(1), t("^"), capture(2) }),

  -- Spaces and groups ----------------------------------------------------------
  s(ctx("pi1", "Fundamental group", "Am", { condition = tex.not_after("\\") }),
    fmta([[\pi_1(<>)<>]], { i(1, "X"), i(0) })),
  s(ctx("Sg", "Genus-g surface", "Am"), fmta([[\Sigma_{<>}<>]], { i(1, "g"), i(0) })),
  s(ctx("cpn", "Complex projective space", "Am"), fmta([[\mathbb{CP}^{<>}<>]], { i(1, "2"), i(0) })),
  s(ctx("rpn", "Real projective space", "Am"), fmta([[\mathbb{RP}^{<>}<>]], { i(1, "3"), i(0) })),
  s(ctx("pres", "Group presentation", "m"), fmta([[\langle <> \mid <> \rangle<>]], { i(1), i(2), i(0) })),
  s(ctx("ang", "Angle brackets", "Am"), fmta([[\langle <> \rangle<>]], { i(1), i(0) })),
  s(ctx("eul", "Euler characteristic", "m"), fmta([[\chi(<>)<>]], { i(1, "X"), i(0) })),

  -- Knots and surgery ------------------------------------------------------------
  s(ctx("surg", "Dehn surgery", "m"), fmta([[S^3_{<>}(<>)<>]], { i(1, "p/q"), i(2, "K"), i(0) })),
  s(ctx("nbhd", "Tubular neighborhood", "m"), fmta([[\nu(<>)<>]], { i(1, "K"), i(0) })),
  s(ctx("kext", "Knot exterior", "m"), fmta([[S^3 \setminus \nu(<>)<>]], { i(1, "K"), i(0) })),
  s(ctx("lk", "Linking number", "m"), fmta([[\operatorname{lk}(<>, <>)<>]], { i(1), i(2), i(0) })),

  -- (Co)homology and exact sequences ---------------------------------------------
  s(ctx("hmg", "Homology", "m"), fmta([[H_{<>}(<>; <>)<>]], { i(1, "*"), i(2, "X"), i(3, "\\Z"), i(0) })),
  s(ctx("chm", "Cohomology", "m"), fmta([[H^{<>}(<>; <>)<>]], { i(1, "*"), i(2, "X"), i(3, "\\Z"), i(0) })),
  s(ctx("les", "LES of a pair", "m"), fmta(
    [[\cdots \to H_<>(<>) \to H_<>(<>) \to H_<>(<>, <>) \xrightarrow{\partial} H_{<>-1}(<>) \to \cdots]],
    { i(1, "n"), i(2, "A"), rep(1), i(3, "X"), rep(1), rep(3), rep(2), rep(1), rep(2) })),
  s(ctx("mv", "Mayer-Vietoris", "m"), fmta(
    [[\cdots \to H_<>(<> \cap <>) \to H_<>(<>) \oplus H_<>(<>) \to H_<>(<>) \xrightarrow{\partial} H_{<>-1}(<> \cap <>) \to \cdots]],
    { i(1, "n"), i(2, "A"), i(3, "B"), rep(1), rep(2), rep(1), rep(3), rep(1), i(4, "X"), rep(1), rep(2), rep(3) })),
  s(ctx("HFh", "Heegaard Floer hat", "m"), fmta([[\widehat{HF}(<>)<>]], { i(1, "Y"), i(0) })),
  s(ctx("HFK", "Knot Floer hat", "m"), fmta([[\widehat{HFK}(<>)<>]], { i(1, "K"), i(0) })),
  s(ctx("Kh", "Khovanov homology", "m"), fmta([[\mathit{Kh}(<>)<>]], { i(1, "K"), i(0) })),

  -- Commutative diagrams (tikz-cd) and figures ---------------------------------------
  s(ctx("tcd", "tikzcd", "bA"), fmta([[
\begin{tikzcd}
	<>
\end{tikzcd}
]], { i(1) })),
  s(ctx("tsq", "Commutative square", "bA"), fmta([[
\begin{tikzcd}
	<> \arrow[r, "<>"] \arrow[d, "<>"'] & <> \arrow[d, "<>"] \\
	<> \arrow[r, "<>"'] & <>
\end{tikzcd}
]], {
    i(1, "A"), i(2, "f"), i(3, "g"), i(4, "B"), i(5, "h"), i(6, "C"), i(7, "k"), i(8, "D"),
  })),
  s(ctx("ar", "tikzcd arrow"), fmta([[\arrow[<>, "<>"]<>]], { i(1, "r"), i(2), i(0) })),
  -- Uses the Inkscape \incfig macro from the `template` snippet.
  s(ctx("ifig", "Inkscape figure", "b"), fmta([[
\begin{figure}[<>]
	\centering
	\incfig{<>}
	\caption{<>}
	\label{fig:<>}
\end{figure}
]], { i(1, "ht"), i(2), default_from(3, 2), default_from(4, 2, tex.label_safe) })),
  s(ctx("cref", "cref"), fmta([[\cref{<>}<>]], { i(1), i(0) })),
}

-- Short math symbols.
vim.list_extend(snippets, tex.text_snippets({
  { "bd", [[\partial ]], "Am" }, -- boundary; `part` is still the derivative
  { "##", [[\mathbin{\#}]] }, -- connected sum
  { "~=", [[\cong ]] },
  { "~-", [[\simeq ]] },
  -- Not sqc/srj/srg: the auto `sq` and `sr` snippets would fire first.
  { "dsu", [[\sqcup ]], "Am" }, -- disjoint union
  { "inj", [[\hookrightarrow ]], "Am" },
  { "onto", [[\twoheadrightarrow ]], "Am" },
  { "spc", [[\mathfrak{s}]], "Am" }, -- spin^c structure
}, "iAm"))
vim.list_extend(snippets, {
  s(ctx("xra", "Labeled arrow", "Am"), fmta([[\xrightarrow{<>}<>]], { i(1), i(0) })),
})

-- Operator names: ker<Tab> -> \ker, Mod<Tab> -> \operatorname{Mod}.
vim.list_extend(snippets, tex.command_snippets(
  { "ker", "deg", "det", "dim", "max", "min", "sup", "inf" },
  function(name) return "\\" .. name end
))
vim.list_extend(snippets, tex.command_snippets(
  { "Mod", "Homeo", "Diff", "Aut", "Out", "Hom", "Fix", "Stab", "rk", "im", "coker", "Tor", "Ext" },
  function(name) return "\\operatorname{" .. name .. "}" end
))

return snippets
