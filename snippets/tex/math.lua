-- Math snippets with insert points. Pure-text ones live in symbols.lua.
-- Opts letters: i = inside words, A = auto, b = line start, r = Lua pattern, m = math only.
local tex = require("snip_utils.tex")
local ctx, visual, default_from = tex.ctx, tex.get_visual, tex.default_from

-- For `mk`: add a space after $…$ unless the next character is punctuation.
local function space_after_math(args)
  local next_char = args[1][1]:sub(1, 1)
  if next_char ~= "" and not (",.?- "):find(next_char, 1, true) then
    return " "
  end
  return ""
end

local function capture(n)
  return f(function(_, snip) return snip.captures[n] end)
end

return {
  -- Entering math ---------------------------------------------------------
  s(ctx("m", "Inline math", "i", { priority = tex.LOW }), fmta("$<>$<>", { i(1), i(0) })),
  s(ctx("mk", "Inline math", "A"), fmta("$<>$<><>", { i(1), f(space_after_math, { 2 }), i(2) })),
  s(ctx("dm", "Display math", "A"), fmta([[\[<>\] <>]], { d(1, visual), i(0) })),
  s(ctx("case", "Cases", "Am"), fmta([[
\begin{cases}
	<>
\end{cases}
]], { i(1) })),

  -- Fractions, roots, scripts -------------------------------------------
  s(ctx("//", "Fraction", "iAm"), fmta([[\frac{<>}{<>}<>]], { i(1), i(2), i(0) })),
  s(ctx("nrt", "nth root", "iAm"), fmta([[\sqrt[<>]{<>}<>]], { i(1), d(2, visual), i(0) })),
  s(ctx("cb", "Cube root", "iAm"), fmta([[\sqrt[3]{<>}<>]], { d(1, visual), i(0) })),
  s(ctx("sq", "Square root", "iAm"), fmta([[\sqrt{<>}<>]], { d(1, visual), i(0) })),
  s(ctx("rd", "To the (…) power", "iAm"), fmta([[^{(<>)}<>]], { i(1), i(0) })),
  s(ctx("__", "Subscript", "iA"), fmta([[_{<>}<>]], { i(1), i(0) })),
  s(ctx("^^", "Superscript", "iA"), fmta([[^{<>}<>]], { i(1), i(0) })),
  s(ctx("sts", "Text subscript", "iAm", { condition = tex.not_after("i") }),
    fmta([[_\text{<>} <>]], { i(1), i(0) })),
  s(ctx("tt", "Text", "iAm"), fmta([[\text{<>}<>]], { i(1), i(0) })),
  s(ctx("mcal", "mathcal", "iAm"), fmta([[\mathcal{<>}<>]], { i(1), i(0) })),

  -- Auto subscripts: x1 -> x_1, then x_12 -> x_{12}.
  s(ctx("(%a)(%d)", "Auto subscript", "rAm"), { capture(1), t("_"), capture(2) }),
  s(ctx("(%a)_(%d%d)", "Auto subscript (2 digits)", "rAm"),
    { capture(1), t("_{"), capture(2), t("}") }),

  -- Decorations. The letter-prefixed forms (xbar -> \overline{x}) beat the bare ones.
  s(ctx("bar", "overline", "iAm"), fmta([[\overline{<>}<>]], { i(1), i(0) })),
  s(ctx("(%a)bar", "overline", "riAm", { priority = 2000 }), { t("\\overline{"), capture(1), t("}") }),
  s(ctx("hat", "widehat", "iAm"), fmta([[\widehat{<>}<>]], { i(1), i(0) })),
  s(ctx("(%a)hat", "hat", "riAm", { priority = 2000 }), { t("\\hat{"), capture(1), t("}") }),
  s(ctx("conj", "Conjugate", "iAm"), fmta([[\overline{<>}<>]], { i(1), i(0) })),
  s(ctx("~", "widetilde", "im", { priority = tex.LOW }), fmta([[\widetilde{<>}<>]], { i(1), i(0) })),

  -- Delimiters --------------------------------------------------------------
  s(ctx("()", "left( right)", "iAm"), fmta([[\left( <> \right)<>]], { d(1, visual), i(0) })),
  s(ctx("{}", "left{ right}", "iAm"), fmta([[\left\{ <> \right\}<>]], { d(1, visual), i(0) })),
  s(ctx("lr", "left( right)", "i"), fmta([[\left( <> \right)<>]], { d(1, visual), i(0) })),
  s(ctx("lr(", "left( right)", "i"), fmta([[\left( <> \right)<>]], { d(1, visual), i(0) })),
  s(ctx("lr|", "left| right|", "i"), fmta([[\left| <> \right| <>]], { d(1, visual), i(0) })),
  s(ctx("lr{", "left{ right}", "i"), fmta([[\left\{ <> \right\} <>]], { d(1, visual), i(0) })),
  s(ctx("lrb", "left{ right}", "i"), fmta([[\left\{ <> \right\} <>]], { d(1, visual), i(0) })),
  s(ctx("lr[", "left[ right]", "i"), fmta([[\left[ <> \right] <>]], { d(1, visual), i(0) })),
  -- The body contains < and >, so it's built from nodes instead of fmta.
  s(ctx("lra", "leftangle rightangle", "iA"), { t("\\left< "), d(1, visual), t(" \\right>"), i(0) }),
  s(ctx("ceil", "Ceiling", "iAm"), fmta([[\left\lceil <> \right\rceil <>]], { i(1), i(0) })),
  s(ctx("floor", "Floor", "iAm"), fmta([[\left\lfloor <> \right\rfloor<>]], { i(1), i(0) })),
  s(ctx("norm", "Norm", "iAm"), fmta([[\|<>\|<>]], { i(1), i(0) })),
  s(ctx("{", "Set", "im", { priority = tex.LOW }), fmta([[\{<>\}]], { i(1) })),

  -- Matrices ------------------------------------------------------------------
  s(ctx("pmat", "pmatrix", "iA"), fmta([[\begin{pmatrix} <> \end{pmatrix} <>]], { i(1), i(0) })),
  s(ctx("bmat", "bmatrix", "iA"), fmta([[\begin{bmatrix} <> \end{bmatrix} <>]], { i(1), i(0) })),
  s(ctx("cvec", "Column vector", "iA"), fmta([[\begin{pmatrix} <>_<>\\ \vdots\\ <>_<> \end{pmatrix}]], {
    i(1, "x"), i(2, "1"), rep(1), i(3, "n"),
  })),

  -- Big operators -------------------------------------------------------------
  s(ctx("sum", "Sum"), fmta([[\sum_{n=<>}^{<>} <>]], { i(1, "1"), i(2, "\\infty"), i(3, "a_n z^n") })),
  s(ctx("taylor", "Taylor series"), fmta([[\sum_{<>=<>}^{<>} <> (x-a)^<> <>]], {
    i(1, "k"), i(2, "0"), i(3, "\\infty"),
    default_from(4, 1, function(k) return "c_" .. k end), rep(1), i(0),
  })),
  s(ctx("prod", "Product"), fmta([[\prod_{<>=<>}^{<>} <> <>]], {
    i(1, "n"), i(2, "1"), i(3, "\\infty"), d(4, visual), i(0),
  })),
  s(ctx("lim", "Limit"), fmta([[\lim_{<> \to <>} ]], { i(1, "n"), i(2, "\\infty") })),
  s(ctx("limsup", "Limsup"), fmta([[\limsup_{<> \to <>} ]], { i(1, "n"), i(2, "\\infty") })),
  s(ctx("dint", "Definite integral", "Am"), fmta([[\int_{<>}^{<>} <> <>]], {
    i(1, "-\\infty"), i(2, "\\infty"), d(3, visual), i(0),
  })),
  s(ctx("part", "d/dx"), fmta([[\frac{\partial <>}{\partial <>} <>]], { i(1, "V"), i(2, "x"), i(0) })),
  s(ctx("dp", "Direct sum", "Am"), fmta([[\bigoplus_{n=<>}^{<>} <>]], {
    i(1, "1"), i(2, "\\infty"), i(3, "a_n z^n"),
  })),
  s(ctx("tp", "Tensor product", "Am"), fmta([[\bigotimes_{n=<>}^{<>} <>]], {
    i(1, "1"), i(2, "\\infty"), i(3, "a_n z^n"),
  })),
  s(ctx("uuu", "bigcup", "iA"), fmta([[\bigcup_{<> \in <>} <>]], { i(1, "i"), i(2, "I"), i(0) })),
  s(ctx("nnn", "bigcap", "iA"), fmta([[\bigcap_{<> \in <>} <>]], { i(1, "i"), i(2, "I"), i(0) })),

  -- Misc ----------------------------------------------------------------------
  s(ctx("==", "Align equals", "iA"), fmta([[&= <> \\]], { i(1) })),
  s(ctx("SI", "SI unit", "i"), fmta([[\SI{<>}{<>}]], { i(1), i(2) })),
  s(ctx("rij", "Sequence", "i"), fmta([[(<>_<>)_{<>\in<>}<>]], {
    i(1, "x"), i(2, "n"), default_from(3, 2), i(4, "\\N"), i(0),
  })),
  s(ctx("ses", "Short exact sequence", "m"), fmta([[<> \to <> \to <> \to <> \to <>]], {
    i(1, "0"), i(2, "\\Z"), i(3, "\\Z^2"), i(4, "\\Z"), rep(1),
  })),
  s(ctx("bigfun", "Big function", "iA"), fmta([[
\begin{align*}
	<>: <> &\longrightarrow <> \\
	<> &\longmapsto <>(<>) = <>
.\end{align*}
]], { i(1), i(2), i(3), i(4), rep(1), rep(4), i(0) })),
}
