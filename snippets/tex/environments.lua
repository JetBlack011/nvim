-- Environments and document-structure snippets.
-- Bodies are fmta() strings: <> marks an insert point and backslashes are literal.
-- Indented lines use real tab characters (tex.vim sets noexpandtab).
local tex = require("snip_utils.tex")
local ctx, visual, default_from = tex.ctx, tex.get_visual, tex.default_from

local snippets = {}

-- Theorem-like environments: trigger at line start expands to
--   \begin{env}
--   	|
--   \end{env}
local theorem_like = {
  { "thm", "theorem" },
  { "cor", "corollary" },
  { "lem", "lemma" },
  { "prp", "proposition" },
  { "def", "definition" },
  { "rem", "remark" },
  { "exa", "example" },
  { "exr", "exercise" },
  { "sol", "solution" },
  { "ques", "question" },
  { "prb", "problem" },
  { "mot", "motivation" },
  { "cnj", "conjecture" }, -- new (needs a \newtheorem in your preamble)
  { "clm", "claim" }, -- new (needs a \newtheorem in your preamble)
  { "prf", "proof", opts = "A" }, -- fires anywhere a word starts, not just line start
}
for _, row in ipairs(theorem_like) do
  local trig, env = row[1], row[2]
  table.insert(snippets, s(
    ctx(trig, env, row.opts or "bA"),
    fmta(("\\begin{%s}\n\t<>\n\\end{%s}\n<>"):format(env, env), { i(1), i(0) })
  ))
end

-- Number of " & " separators for a tabular column spec: one less than the number
-- of columns. Brace groups (p{3cm}, @{}, >{...}) are skipped so their letters
-- don't count as columns.
local function column_separators(args)
  local spec = args[1][1]:gsub("%b{}", "")
  local _, columns = spec:gsub("[lcrpmbXS]", "")
  return string.rep(" & ", math.max(columns - 1, 0))
end

vim.list_extend(snippets, {
  s(ctx("beg", "begin{} / end{}", "bA"), fmta([[
\begin{<>}
	<>
\end{<>}
]], { i(1), i(0), rep(1) })),

  s(ctx("enum", "Enumerate", "bA"), fmta([[
\begin{enumerate}
	\item <>
\end{enumerate}
]], { i(0) })),

  s(ctx("item", "Itemize", "bA"), fmta([[
\begin{itemize}
	\item <>
\end{itemize}
]], { i(0) })),

  s(ctx("desc", "Description", "b"), fmta([[
\begin{description}
	\item[<>] <>
\end{description}
]], { i(1), i(0) })),

  s(ctx("it", "Item entry", "i", { priority = tex.LOW }), fmta([[\item <>]], { i(0) })),

  s(ctx("ali", "Align", "bA"), fmta([[
\begin{align*}
	<>
\end{align*}
<>
]], { d(1, visual), i(0) })),

  s(ctx("cprb", "Problem and counter", "bA"), fmta([[
\setcounter{problem}{<>}
\begin{problem}
\end{problem}
<>
]], { i(1), i(0) })),

  s(ctx("sec", "New section", "b"), fmta([[
\section{<>}
<>
]], { i(1), i(2) })),

  s(ctx("pac", "Package", "b"), fmta([[\usepackage[<>]{<>}<>]], {
    i(1, "options"), i(2, "package"), i(0),
  })),

  s(ctx("fit", "Italics", "A"), fmta([[\textit{<>} <>]], { i(1), i(0) })),

  s(ctx("table", "Table environment", "b"), fmta([[
\begin{table}[<>]
	\centering
	\caption{<>}
	\label{tab:<>}
	\begin{tabular}{<>}
	<><>
	\end{tabular}
\end{table}
]], {
    i(1, "htpb"), i(2, "caption"), i(3, "label"), i(4, "c"),
    i(0), f(column_separators, { 4 }),
  })),

  -- The caption defaults to the file name, and the label to a sanitized file name.
  s(ctx("fig", "Figure environment", "b"), fmta([[
\begin{figure}[<>]
	\centering
	\includegraphics[width=<>\textwidth]{<>}
	\caption{<>}
	\label{fig:<>}
\end{figure}
]], {
    i(1, "htpb"), i(2, "0.8"), i(3),
    default_from(4, 3), default_from(5, 3, tex.label_safe),
  })),

  s(ctx("plot", "Plot"), fmta([[
\begin{figure}[<>]
	\centering
	\begin{tikzpicture}
		\begin{axis}[
			xmin= <>, xmax= <>,
			ymin= <>, ymax = <>,
			axis lines = middle,
		]
			\addplot[domain=<>:<>, samples=<>]{<>};
		\end{axis}
	\end{tikzpicture}
	\caption{<>}
	\label{<>}
\end{figure}
]], {
    i(1), i(2, "-10"), i(3, "10"), i(4, "-10"), i(5, "10"),
    rep(2), rep(3), i(6, "100"), i(7),
    i(8), default_from(9, 8),
  })),

  -- TikZ node: the node name is the label with non-alphanumerics stripped, plus a suffix.
  s(ctx("nn", "TikZ node"), fmta([[
\node[<>] (<><>) at (<>) {$<>$};
<>
]], {
    i(4),
    f(function(args) return (args[1][1]:gsub("[^%w]", "")) end, { 1 }),
    i(2), i(3, "0,0"), i(1), i(0),
  })),

  s(ctx("template", "Basic template", "b"), fmta([[
\documentclass[a4paper]{article}

\usepackage[utf8]{inputenc}
\usepackage[T1]{fontenc}
\usepackage{textcomp}
\usepackage[dutch]{babel}
\usepackage{amsmath, amssymb}


% figure support
\usepackage{import}
\usepackage{xifthen}
\pdfminorversion=7
\usepackage{pdfpages}
\usepackage{transparent}
\newcommand{\incfig}[1]{%
	\def\svgwidth{\columnwidth}
	\import{./figures/}{#1.pdf_tex}
}

\pdfsuppresswarningpagegroup=1

\begin{document}
	<>
\end{document}
]], { i(0) })),
})

return snippets
