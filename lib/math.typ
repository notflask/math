// math.typ: black-and-white library for German math lecture notes.
// Usage:
//   #import "lib/math.typ": *
//   #show: notes.with(title: "Analysis I", author: "Name")

// ---------- 2D and 3D drawings (see plot.typ) ----------

#import "plot.typ" as draw: plot2d, plot3d

// ---------- Page setup ----------

#let _thm = "satzartig" // one shared counter for all numbered boxes

// Box number, taken at the given location. Counts through the whole document.
#let _nummer(loc) = [#counter(figure.where(kind: _thm)).at(loc).first()]

// Full title page. Fields left at `none` are not printed.
// With only title and author, they stand alone in the middle of the page.
#let _titlepage(title, subtitle, author, date, school, details) = {
  page(numbering: none)[
    #set align(center)
    #set par(justify: false)

    // Top: Hochschule, Fachbereich, Studiengang
    #let head = school.filter(x => x != none)
    #if head.len() > 0 {
      place(top + center, stack(spacing: 0.8em, ..head.enumerate().map(((i, x)) => {
        if i == 0 { text(13pt, x) } else { text(10.5pt, fill: luma(80), x) }
      })))
    }

    // Exact middle of the page: title, subtitle, name
    #place(horizon + center, block(width: 100%)[
      #text(22pt, title)
      #if subtitle != none {
        v(0.2em)
        text(12pt, fill: luma(80), subtitle)
      }
      #if author != none {
        v(0.3em)
        text(16pt, author)
      }
    ])

    // Bottom: course data and date
    #let rows = details.filter(row => row.last() != none)
    #place(bottom + center, stack(spacing: 1.6em,
      ..if rows.len() > 0 {
        (grid(
          columns: 2,
          column-gutter: 1.2em,
          row-gutter: 0.8em,
          align: (right, left),
          ..rows.map(((label, value)) => (
            text(10pt, fill: luma(100), label), text(10pt, [#value]),
          )).flatten(),
        ),)
      },
      ..if date != none { (text(10pt, date.display("[day].[month].[year]")),) },
    ))
  ]
  counter(page).update(1)
}

// Page layout for the whole document. Use as: #show: notes.with(...)
#let notes(
  title: none,
  author: none,
  date: none, // printed only if you set it
  titlepage: false,
  toc: false,
  subtitle: none,
  university: none,
  department: none,
  program: none,
  course: none,
  lecturer: none,
  semester: none,
  student-id: none,
  body,
) = {
  set document(title: title, author: if author == none { () } else { author })
  set page(paper: "a4", margin: 2.2cm, numbering: "1")
  set text(font: "New Computer Modern", size: 11pt, lang: "de")
  set par(justify: true)
  set math.equation(numbering: none)

  // Code blocks: black and white, with grey line numbers.
  set raw(theme: none)
  show raw.where(block: true): it => {
    show raw.line: line => {
      box(width: 2em, text(fill: luma(130), str(line.number)))
      line.body
    }
    block(width: 100%, inset: (left: 0.5em), it)
  }

  // Heading spacing: more room above than below, so a heading belongs to its text.
  show heading.where(level: 1): set block(above: 2.2em, below: 1.2em)
  show heading.where(level: 2): set block(above: 1.9em, below: 1.1em)

  // The set rule is needed: without it a figure never splits across pages.
  show figure.where(kind: _thm): set block(breakable: true)
  show figure.where(kind: _thm): it => block(
    above: 1.2em, below: 1.2em, breakable: true, align(left, it.body),
  )

  // @label prints "Satz 2" with the number of the target.
  show ref: it => {
    let el = it.element
    if el != none and el.func() == figure and el.kind == _thm {
      link(el.location())[#el.supplement #_nummer(el.location())]
    } else { it }
  }

  if titlepage {
    _titlepage(title, subtitle, author, date, (university, department, program), (
      ("Modul", course),
      ("Dozent/in", lecturer),
      ("Semester", semester),
      ("Matrikelnummer", student-id),
    ))
  } else if title != none {
    align(center)[
      #text(17pt, title) \
      #(author, if date != none { date.display("[day].[month].[year]") }).filter(x => x != none).join([ · ])
    ]
    line(length: 100%, stroke: 0.4pt)
  }

  if toc {
    outline(title: "Inhaltsverzeichnis")
    pagebreak(weak: true)
  }
  body
}

// ---------- Boxes ----------

// Underlined label such as "Satz 1" or "Beweis".
#let _label(body) = underline(offset: 2pt, stroke: 0.4pt, body)

// Accepts [body] or ("Name")[body].
#let _kasten(art, stil, args, breakable: true) = {
  let teile = args.pos()
  assert(teile.len() in (1, 2), message: "use [text] or (\"Name\")[text]")
  let name = if teile.len() == 2 { teile.first() }
  let inhalt = teile.last()
  let text = [
    #_label[#art #context _nummer(here())]#if name != none [ (#name)]:
    #h(0.25em)
    #inhalt
  ]
  let box-of(split) = block(width: 100%, breakable: split, ..stil, text)
  figure(
    kind: _thm,
    supplement: art,
    numbering: "1",
    if breakable { box-of(true) } else {
      // Keep on one page, unless the box is taller than a whole page.
      layout(page => box-of(measure(box-of(false), width: page.width).height > page.height))
    },
  )
}

// Style of all numbered blocks: no lines, only spacing.
#let _plain = (inset: (y: 4pt))

// Numbered boxes. Call as #theorem[..] or #theorem("Name")[..].
// Each one stays on one page, if it fits.
#let theorem(..args) = _kasten("Satz", _plain, args, breakable: false)
#let lemma(..args) = _kasten("Lemma", _plain, args, breakable: false)
#let corollary(..args) = _kasten("Korollar", _plain, args, breakable: false)
#let definition(..args) = _kasten("Definition", _plain, args, breakable: false)

// Small frame around a word or formula. In markup: #result[$a^2$] (not inside $...$).
// The outer box has no line. It keeps free space above and below the frame.
// "bounds" measures the real glyph edges, so integral limits and fractions
// do not touch the line.
#let result(body) = box(inset: (y: 5pt), box(stroke: 0.4pt, inset: (x: 7pt, y: 7pt), {
  set text(top-edge: "bounds", bottom-edge: "bounds")
  body
}))

// ---------- Proofs ----------

// Proof with leading "Beweis:" and closing square.
// If the proof ends with a display formula, the square sits on its last line.
#let proof(body) = {
  let parts = if body.has("children") { body.children } else { (body,) }
  // Ignore trailing spaces and blank lines.
  while parts.len() > 0 and parts.last().func() in ([ ].func(), parbreak) {
    let _ = parts.pop()
  }
  let last = parts.at(-1, default: none)
  let formula = last != none and last.func() == math.equation and last.block
  block(width: 100%, above: 1.2em, below: 1.2em)[
    #_label[Beweis]:
    #if formula {
      parts.slice(0, -1).join()
      block(width: 100%)[#last #place(bottom + right, $square$)]
    } else [#body #h(1fr) $square$]
  ]
}

// Short labels for proofs (the printed text is German).
#let toshow = [_z.z.:_]                      // zu zeigen
#let given = [_Vor.:_]                     // Voraussetzung
#let claim = [_Beh.:_]                     // Behauptung
#let fwd = [„$==>$“:]                    // direction "if ... then"
#let bwd = [„$<==$“:]                  // converse direction
#let subs = [„$subset.eq$“:]             // first set inclusion
#let sups = [„$supset.eq$“:]             // second set inclusion
#let contra = $arrow.zigzag$                // contradiction
#let wlog = [o.B.d.A.]

// Induction steps
#let indbase = [_Induktionsanfang:_]
#let indhyp = [_Induktionsvoraussetzung:_]
#let indstep = [_Induktionsschritt:_]

// Relation with a reason above it: $a eqby("IV") b$
#let eqby(grund) = $limits(=)^#grund$
#let impby(grund) = $limits(==>)^#grund$
#let leqby(grund) = $limits(<=)^#grund$

// ---------- Underlining ----------

// Underline styles: single, double, dotted.
#let ul(body) = underline(offset: 2pt, stroke: 0.4pt, body)
#let uul(body) = underline(offset: 4pt, stroke: 0.4pt, ul(body))
#let dotul(body) = underline(offset: 2pt, stroke: (dash: "dotted", thickness: 0.7pt), body)

// ---------- Sets and logic (NN, ZZ, QQ, RR, CC are built into Typst) ----------

// Set-builder notation: setof(x in RR, x > 0).
#let setof(x, bedingung) = $lr({ #x mid(|) #bedingung })$
// Power set of m.
#let powerset(m) = $cal(P)(#m)$
// Symbols with readable names.
#let empty = $emptyset$
#let without = $without$
#let land = $and$
#let lor = $or$
#let lnot = $not$
#let implies = $==>$
#let iff = $<==>$
#let defiff = $: <==>$

// Truth table. The variable columns are filled in; you work out the rest.
// A result column is one of:
//   header              cells stay empty
//   (header, "wfff")    your values from top to bottom
//   (header, function)  computed: (a, b) => a and b
//   #truthtable(($A$, $B$), $A land B$, ($A lor B$, "wwwf"))
// With one variable, keep the comma: ($A$,)
#let truthtable(vars, ..columns) = {
  let n = vars.len()
  let count = calc.pow(2, n)
  let cols = columns.pos().map(c => {
    if type(c) != array { return (c, ("",) * count) }
    let (head, given) = c
    if type(given) == function {
      let computed = range(count).map(i => {
        let args = range(n).map(k => calc.even(calc.quo(i, calc.pow(2, n - 1 - k))))
        if given(..args) [w] else [f]
      })
      return (head, computed)
    }
    let values = given.replace(" ", "").clusters()
    assert(values.len() == count, message: "a column needs " + str(count) + " values")
    (head, values)
  })
  let rows = range(count).map(i => {
    let inputs = range(n).map(k => {
      if calc.even(calc.quo(i, calc.pow(2, n - 1 - k))) [w] else [f]
    })
    (..inputs, ..cols.map(c => [#c.last().at(i)]))
  })
  let tafel = table(
    columns: n + cols.len(),
    align: center,
    inset: (x: 9pt, y: 5pt),
    rows: (auto, 1.8em), // header grows with its content
    stroke: (x, y) => (
      bottom: if y == 0 { 0.5pt },
      left: if x == n { 0.5pt },
    ),
    table.header(..vars, ..cols.map(c => c.first())),
    ..rows.flatten(),
  )
  // Headers never wrap. A table wider than the text is scaled down.
  block(breakable: false, width: 100%, align(center, layout(size => {
    let breite = measure(tafel).width
    if breite <= size.width { tafel } else {
      scale(size.width / breite * 100%, reflow: true, tafel)
    }
  })))
}

// ---------- Analysis ----------

// Epsilon.
#let eps = $epsilon.alt$
// Limit for n to infinity, and for x to a.
#let limn = $lim_(n -> oo)$
#let limx(a) = $lim_(x -> #a)$
// Sequence (a_n) with n in NN.
#let seq(a) = $(#a _n)_(n in NN)$
// Sum: sumof(k, 1, n) k. (von = start, bis = end.)
#let sumof(k, von, bis) = $sum_(#k = #von)^(#bis)$
// Ordinary and partial derivative of f with respect to x.
#let deriv(f, x) = $(dif #f) / (dif #x)$
#let pderiv(f, x) = $(partial #f) / (partial #x)$
// Integral of f from a to b, with dx.
#let integ(a, b, f, x) = $integral_(#a)^(#b) #f thin dif #x$

// ---------- Linear algebra (vec, mat, det, dim, norm, abs are built in) ----------

// Vector with an arrow.
#let vv(x) = $arrow(#x)$
#let tp = $top$                          // transpose: A^tp
#let inv = $-1$                          // inverse: A^inv
// Scalar product in angle brackets.
#let inner(x, y) = $lr(chevron.l #x, #y chevron.r)$
// Upright operator names (printed in German).
#let span = math.op("span")
#let rank = math.op("rang")
#let kernel = math.op("Kern")
#let img = math.op("Bild")
#let id = math.op("id")

// ---------- Probability and statistics ----------

#let prob(a) = $P(#a)$                          // probability of A
#let cprob(a, b) = $P(#a | #b)$                 // probability of A given B
#let expect(x) = $EE(#x)$                       // Erwartungswert
#let variance(x) = $"Var"(#x)$                  // Varianz
#let cov(x, y) = $"Cov"(#x, #y)$                // Kovarianz
#let std(x) = $sigma(#x)$                       // Standardabweichung
#let mean(x) = $overline(#x)$                   // Mittelwert
// binom(n, k) is built into Typst.

// ---------- Number theory and algebra ----------

#let divides = $#sym.divides$              // a teilt b
#let ndivides = $#sym.divides.not$         // a teilt b nicht
#let cong(a, b, n) = $#a equiv #b space (mod #n)$   // congruence
#let gcd = math.op("ggT")                       // replaces Typst's "gcd"
#let lcm = math.op("kgV")                       // replaces Typst's "lcm"
#let zmod(n) = $ZZ \/ #n ZZ$                    // Restklassenring
#let eqclass(x) = $[#x]$                        // Äquivalenzklasse

// ---------- Functions and relations ----------

// f: A -> B, x |-> y
#let mapping(f, a, b, x, y) = $#f: #a -> #b, quad #x |-> #y$
#let restrict(f, a) = $lr(#f|)_(#a)$           // restriction of f to A
#let preimage(f, b) = $#f^(-1)(#b)$             // Urbild

// ---------- More analysis and linear algebra ----------

#let series(k, from) = $sum_(#k = #from)^oo$    // infinite series
#let gradient = $nabla$
#let sgn = math.op("sgn")
#let trace = math.op("Spur")
#let eig = math.op("Eig")                       // Eigenraum
#let charpoly(a) = $chi_(#a)$                   // charakteristisches Polynom

// Augmented matrix for Gauss: augmat(1, 2, 3; 4, 5, 6)
#let augmat(..rows) = math.mat(augment: -1, ..rows.pos())
// Row operation above an arrow: A rowop("II" - "I") B
#let rowop(step) = $limits(arrow.r.long)^#step$

// ---------- Declaration for theses ----------

// Signed declaration for a Bachelor or Master thesis, with place and date.
// Check the exact wording your faculty asks for.
#let declaration(author, place-and-date: none) = {
  pagebreak(weak: true)
  heading(numbering: none)[Erklärung]
  [Ich erkläre, dass ich die vorliegende Arbeit selbstständig verfasst und keine
  anderen als die angegebenen Quellen und Hilfsmittel benutzt habe.]
  v(2.5cm)
  grid(
    columns: (1fr, 1fr),
    column-gutter: 2cm,
    row-gutter: 6pt,
    [#place-and-date], [],
    line(length: 100%, stroke: 0.4pt), line(length: 100%, stroke: 0.4pt),
    [Ort, Datum], [Unterschrift (#author)],
  )
}

// ---------- Distributions and data (Statistik) ----------

#let normal(mu, var) = $cal(N)(#mu, #var)$      // Normalverteilung
#let binomdist(n, p) = $"Bin"(#n, #p)$          // Binomialverteilung
#let poisson(rate) = $"Poi"(#rate)$             // Poissonverteilung
#let distributed = $tilde.op$                   // X is distributed as ...
#let median(x) = $tilde(#x)$                    // Median
#let svar = $s^2$                               // Stichprobenvarianz

// ---------- Several variables and differential equations ----------

#let ppderiv(f, x, y) = $(partial^2 #f) / (partial #x partial #y)$  // second partial
#let nderiv(f, x, n) = $(dif^#n #f) / (dif #x^#n)$                  // n-th derivative
#let jacobi(f) = $J_(#f)$                       // Jacobi-Matrix
#let hesse(f) = $H_(#f)$                        // Hesse-Matrix

// ---------- Integral transforms ----------

#let ltrans(f) = $cal(L){#f}$                   // Laplace transform
#let iltrans(f) = $cal(L)^(-1){#f}$
#let ftrans(f) = $cal(F){#f}$                   // Fourier transform
#let iftrans(f) = $cal(F)^(-1){#f}$
#let corr = $circle.stroked.small #h(-1pt) "—" #h(-1pt) circle.filled.small$  // Korrespondenz

// ---------- Numerical mathematics ----------

#let iter(x, k) = $#x^((#k))$                   // k-th iterate
#let abserr(x) = $abs(tilde(#x) - #x)$          // absolute error
#let relerr(x) = $abs(tilde(#x) - #x) / abs(#x)$  // relative error
#let condition(a) = $kappa(#a)$                 // Kondition

// ---------- Operations Research ----------

#let argmax = math.op("arg max", limits: true)
#let argmin = math.op("arg min", limits: true)

// Linear program. goal: "max" or "min", then the objective and the constraints.
//   #linprog("max", $3x + 2y$, $x + y <= 4$, $x, y >= 0$)
#let linprog(goal, objective, ..constraints) = block(breakable: false, width: 100%,
  above: 1.2em, below: 1.2em, align(center, grid(
    columns: 2,
    column-gutter: 1.2em,
    row-gutter: 0.8em,
    align: (right, left),
    goal, objective,
    ..constraints.pos().enumerate().map(((i, c)) => (if i == 0 [u.d.N.], c)).flatten(),
  )))

// Simplex tableau. head: column names, then one list per row.
//   #simplex(($x$, $y$, $b$), (1, 1, 4), (-3, -2, 0))
#let simplex(head, ..rows) = block(breakable: false, width: 100%, align(center, table(
  columns: head.len(),
  align: center,
  inset: (x: 9pt, y: 5pt),
  stroke: (x, y) => (
    bottom: if y == 0 or y == rows.pos().len() - 1 { 0.5pt },
    left: if x == head.len() - 1 { 0.5pt },
  ),
  table.header(..head),
  ..rows.pos().flatten().map(v => if type(v) == content { v } else { $#v$ }),
)))
