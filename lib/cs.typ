// cs.typ: commands for computer science, in the same plain style as math.typ.
// Usage (after math.typ):
//   #import "lib/math.typ": *
//   #import "lib/cs.typ": *

#import "math.typ": _kasten, _plain

// Centred block that never splits across two pages.
#let _whole(body) = block(breakable: false, width: 100%, align(center, body))

// ---------- Algorithms ----------

// Pseudocode with running line numbers. Write each line with "+",
// indent with two spaces for the body of a loop or condition.
//   #algorithm("Summe", input: [$n$], output: [$s$])[
//     + $s <- 0$
//     + *for* $i <- 1$ *to* $n$
//       + $s <- s + i$
//   ]
#let _lines(body, depth) = {
  let parts = if body.has("children") { body.children } else { (body,) }
  let result = ()
  for item in parts.filter(p => p.func() == enum.item) {
    let inner = if item.body.has("children") { item.body.children } else { (item.body,) }
    result.push((depth, inner.filter(p => p.func() != enum.item).join()))
    result += _lines(item.body, depth + 1)
  }
  result
}

#let algorithm(name, input: none, output: none, body) = _kasten(
  "Algorithmus", _plain, breakable: false,
  (arguments(name, {
    linebreak()
    if input != none [_Eingabe:_ #input \ ]
    if output != none [_Ausgabe:_ #output]
    grid(
      columns: (1.6em, 1fr),
      column-gutter: 0.6em,
      row-gutter: 0.75em,
      ..for (i, (depth, line)) in _lines(body, 0).enumerate() {
        (
          align(right, text(fill: luma(130), str(i + 1))),
          pad(left: depth * 1.6em, line),
        )
      },
    )
  })),
)

// ---------- Complexity (Landau notation) ----------

#let bigO(x) = $cal(O)(#x)$
#let bigOmega(x) = $Omega(#x)$
#let bigTheta(x) = $Theta(#x)$
#let smallo(x) = $o(#x)$

// ---------- Logic ----------
// land, lor, lnot, implies, iff come from math.typ.

#let xor = $plus.o$
#let nand = $overline(and)$
#let nor = $overline(or)$
#let models = $tack.rr$
#let proves = $tack.r$

// Truth table. The rows and values are computed for you.
// vars: the variable names. Each column: (heading, function of the variables).
//   #truthtable(($p$, $q$), ($p land q$, (p, q) => p and q))
#let truthtable(vars, ..columns) = {
  let n = vars.len()
  let cols = columns.pos()
  let bit(v) = if v [1] else [0]
  let rows = range(calc.pow(2, n)).map(row => {
    let values = range(n).map(i => calc.odd(calc.quo(row, calc.pow(2, n - 1 - i))))
    values.map(bit) + cols.map(c => bit((c.last())(..values)))
  })
  _whole(table(
    columns: n + cols.len(),
    align: center,
    inset: (x: 9pt, y: 5pt),
    stroke: (x, y) => (
      bottom: if y == 0 { 0.5pt },
      left: if x == n { 0.5pt },
    ),
    table.header(..vars, ..cols.map(c => c.first())),
    ..rows.flatten(),
  ))
}

// ---------- Automata and formal languages ----------

#let eword = $epsilon$                        // the empty word
#let lang(a) = $cal(L)(#a)$                   // language of an automaton or grammar

// Transition table of an automaton.
//   #transitions(($a$, $b$), ($q_0$, $q_1$, $q_0$), ($q_1$, $q_1$, $q_0$))
// First argument: the symbols. Then one list per state: (state, targets...).
#let transitions(symbols, ..rows) = _whole(table(
  columns: symbols.len() + 1,
  align: center,
  inset: (x: 9pt, y: 5pt),
  stroke: (x, y) => (
    bottom: if y == 0 { 0.5pt },
    left: if x == 1 { 0.5pt },
  ),
  table.header($delta$, ..symbols),
  ..rows.pos().flatten(),
))

// ---------- Number systems ----------

// A number with its base: base("1011", 2). Use text for digits such as "1F".
#let base(digits, b) = $(#digits)_(#b)$

// ---------- Relational algebra ----------

#let select(condition, relation) = $sigma_(#condition)(#relation)$
#let project(attributes, relation) = $pi_(#attributes)(#relation)$
#let join = $bowtie.stroked$

// ---------- Complexity theory ----------

#let classP = $sans("P")$
#let classNP = $sans("NP")$
#let reduces = $scripts(<=)_p$                  // polynomial reduction

// ---------- Graphs and automata ----------

// Draws a graph or a finite automaton.
//   nodes: (name: (x, y)) or (name: (x, y, label)). y points upwards.
//   edges: (("a", "b"), ("b", "c", $5$)). The third entry is the label.
//   directed: draw arrows.  start: name of the start state.
//   accept: names of accepting states (double circle).
//   unit: length of one coordinate step.
#let graph(nodes: (:), edges: (), directed: false, start: none, accept: (), unit: 2cm) = {
  let r = 11pt // node radius
  let pad = 34pt // room for loops and the start arrow
  let xs = nodes.values().map(p => p.at(0))
  let ys = nodes.values().map(p => p.at(1))
  let (x0, x1) = (calc.min(..xs), calc.max(..xs))
  let (y0, y1) = (calc.min(..ys), calc.max(..ys))
  let pos(name) = {
    assert(name in nodes, message: "unknown node: " + name)
    let p = nodes.at(name)
    (pad + unit * (p.at(0) - x0), pad + unit * (y1 - p.at(1)))
  }
  let stroke = 0.5pt

  block(breakable: false, width: 100%, above: 1.4em, below: 1.4em, align(center,
    box(width: unit * (x1 - x0) + 2 * pad, height: unit * (y1 - y0) + 2 * pad, {
      set par(justify: false, first-line-indent: 0pt)

      // Arrow tip at point p, pointing along the direction (dx, dy).
      let tip(p, dx, dy) = {
        let len = calc.sqrt(dx * dx + dy * dy)
        let (ux, uy) = (dx / len, dy / len)
        let (px, py) = p
        place(top + left, polygon(fill: black,
          (px, py),
          (px - 6pt * ux + 2.5pt * uy, py - 6pt * uy - 2.5pt * ux),
          (px - 6pt * ux - 2.5pt * uy, py - 6pt * uy + 2.5pt * ux)))
      }
      // Content centred on a point.
      let at-point(x, y, body) = context {
        let size = measure(body)
        place(top + left, dx: x - size.width / 2, dy: y - size.height / 2, body)
      }

      for edge in edges {
        let (from, to) = (edge.at(0), edge.at(1))
        let label = edge.at(2, default: none)
        let (ax, ay) = pos(from)
        let (bx, by) = pos(to)

        if from == to {
          // Loop above the node.
          let s = (ax - 0.5 * r, ay - 0.87 * r)
          let e = (ax + 0.5 * r, ay - 0.87 * r)
          place(top + left, curve(stroke: stroke, curve.move(s),
            curve.cubic((ax - 1.8 * r, ay - 3.1 * r), (ax + 1.8 * r, ay - 3.1 * r), e)))
          if directed { tip(e, -1.3 * r / 1pt, 2.23 * r / 1pt) }
          if label != none { at-point(ax, ay - 3.2 * r, label) }
        } else {
          // Unit vector from a to b, and its normal.
          let (dx, dy) = ((bx - ax) / 1pt, (by - ay) / 1pt)
          let len = calc.sqrt(dx * dx + dy * dy)
          let (ux, uy) = (dx / len, dy / len)
          let (nx, ny) = (uy, -ux)
          // Bend the edge if there is also one in the opposite direction.
          let back = directed and edges.any(o => o.at(0) == to and o.at(1) == from)
          let bend = if back { 14pt } else { 0pt }
          let c = ((ax + bx) / 2 + nx * bend * 1.6, (ay + by) / 2 + ny * bend * 1.6)
          // Start and end on the circles, aimed at the control point.
          let border(px, py) = {
            let (vx, vy) = ((c.at(0) - px) / 1pt, (c.at(1) - py) / 1pt)
            let v = calc.sqrt(vx * vx + vy * vy)
            (px + r * (vx / v), py + r * (vy / v))
          }
          let s = border(ax, ay)
          let e = border(bx, by)
          place(top + left, curve(stroke: stroke, curve.move(s), curve.quad(c, e)))
          if directed { tip(e, (e.at(0) - c.at(0)) / 1pt, (e.at(1) - c.at(1)) / 1pt) }
          if label != none {
            at-point((ax + bx) / 2 + nx * (bend * 0.8 + 8pt), (ay + by) / 2 + ny * (bend * 0.8 + 8pt), label)
          }
        }
      }

      for (name, p) in nodes {
        let (x, y) = pos(name)
        place(top + left, dx: x - r, dy: y - r, circle(radius: r, stroke: stroke, fill: white))
        if name in accept {
          place(top + left, dx: x - r + 2.2pt, dy: y - r + 2.2pt, circle(radius: r - 2.2pt, stroke: stroke))
        }
        at-point(x, y, p.at(2, default: name))
      }

      if start != none {
        let (x, y) = pos(start)
        place(top + left, line(start: (x - r - 18pt, y), end: (x - r, y), stroke: stroke))
        tip((x - r, y), 1, 0)
      }
    }),
  ))
}

// ---------- Trees ----------

// A node is (label, child, child, ...). A leaf is just its label.
// Use none for a missing child of a binary tree.
//   #tree(($8$, ($3$, $1$, $6$), ($10$, none, $14$)))
#let tree(root, sep: 1.1cm, level: 1.2cm) = {
  let r = 11pt
  // Returns (nodes, edges, own x, next free slot).
  let layout-node(node, depth, slot) = {
    let (label, children) = if type(node) == array { (node.first(), node.slice(1)) } else { (node, ()) }
    let nodes = ()
    let edges = ()
    let xs = ()
    for child in children {
      if child == none { slot += 1; continue }
      let (n, e, x, next) = layout-node(child, depth + 1, slot)
      nodes += n
      edges += e
      xs.push((x, depth + 1))
      slot = next
    }
    let x = if children.len() == 0 { slot } else {
      // Centre the parent over all child positions, also empty ones.
      let first = if xs.len() > 0 { xs.first().first() } else { slot - 1 }
      let last = if xs.len() > 0 { xs.last().first() } else { slot - 1 }
      if children.len() == 2 and children.first() == none { first - 0.5 }
      else if children.len() == 2 and children.last() == none { first + 0.5 }
      else { (first + last) / 2 }
    }
    if children.len() == 0 { slot += 1 }
    nodes.push((x, depth, label))
    edges += xs.map(c => ((x, depth), c))
    (nodes, edges, x, slot)
  }

  let (nodes, edges, _, _) = layout-node(root, 0, 0)
  let xs = nodes.map(n => n.at(0))
  let low = calc.min(..xs)
  let width = sep * (calc.max(..xs) - low) + 2 * r
  let height = level * calc.max(..nodes.map(n => n.at(1))) + 2 * r
  let px(x) = r + sep * (x - low)
  let py(d) = r + level * d

  block(breakable: false, width: 100%, above: 1.4em, below: 1.4em, align(center,
    box(width: width, height: height, {
      set par(justify: false, first-line-indent: 0pt)
      for ((ax, ad), (bx, bd)) in edges {
        place(top + left, line(start: (px(ax), py(ad)), end: (px(bx), py(bd)), stroke: 0.5pt))
      }
      for (x, d, label) in nodes {
        place(top + left, dx: px(x) - r, dy: py(d) - r, circle(radius: r, stroke: 0.5pt, fill: white))
        context {
          let size = measure(label)
          place(top + left, dx: px(x) - size.width / 2, dy: py(d) - size.height / 2, label)
        }
      }
    }),
  ))
}

// ---------- Boolean algebra: Karnaugh map (KV-Diagramm) ----------

// vars: 2 to 4 variable names, the first is the highest bit.
// ones: the row numbers of the truth table with value 1.
// dontcare: row numbers printed as "-".
//   #kv(($a$, $b$, $c$), (1, 3, 5, 7))
#let kv(vars, ones, dontcare: ()) = {
  let n = vars.len()
  assert(n >= 2 and n <= 4, message: "kv needs 2 to 4 variables")
  let row-bits = calc.quo(n, 2)
  let col-bits = n - row-bits
  let gray(bits) = if bits == 1 { ("0", "1") } else { ("00", "01", "11", "10") }
  let rows = gray(row-bits)
  let cols = gray(col-bits)
  let value(code) = code.clusters().fold(0, (a, c) => 2 * a + int(c))
  let cells = rows.map(rc => {
    (rc,) + cols.map(cc => {
      let i = value(rc + cc)
      if i in ones [1] else if i in dontcare [--] else [0]
    })
  })
  _whole(table(
    columns: cols.len() + 1,
    align: center,
    inset: (x: 9pt, y: 6pt),
    stroke: 0.4pt,
    [#vars.slice(0, row-bits).join() #text(fill: luma(130))[\\] #vars.slice(row-bits).join()],
    ..cols,
    ..cells.flatten(),
  ))
}

// ---------- Turing machine ----------

// Tape with the head below one cell. head counts from 0.
//   #tape(("1", "0", "1"), head: 1, state: $q_0$)
#let tape(cells, head: 0, state: none) = _whole(grid(
  columns: (1.8em,) * cells.len(),
  align: center + horizon,
  row-gutter: 3pt,
  ..cells.map(c => box(width: 100%, height: 1.8em, stroke: 0.4pt, align(center + horizon, c))),
  ..range(cells.len()).map(i => if i == head [$arrow.t$ \ #state]),
))

// ---------- Drawing helpers ----------

// Puts content centred on the point (x, y). Needs a surrounding context.
#let _at(x, y, body) = {
  let size = measure(body)
  place(top + left, dx: x - size.width / 2, dy: y - size.height / 2, body)
}
#let _line(a, b, dash: none) = place(top + left,
  line(start: a, end: b, stroke: (thickness: 0.5pt, dash: dash)))
#let _canvas(width, height, body) = _whole(block(above: 0.6em, below: 0.6em,
  box(width: width, height: height, align(top + left, {
    set par(justify: false, first-line-indent: 0pt)
    body
  }))))

// ---------- ER diagrams (Chen notation), Datenbanksysteme ----------

// nodes: (name: (x, y, label, kind)), kind: "entity", "relation" or "attribute".
// edges: (("a", "b"), ("a", "b", [N])). The third entry is the cardinality.
// Use #underline[..] in a label to mark a key attribute.
#let er(nodes: (:), edges: (), unit: (3cm, 1.6cm)) = context {
  let (ux, uy) = unit
  let xs = nodes.values().map(p => p.at(0))
  let ys = nodes.values().map(p => p.at(1))
  let (w, h) = (2.4cm, 1cm)
  let pos(name) = {
    let p = nodes.at(name)
    (w / 2 + 2pt + ux * (p.at(0) - calc.min(..xs)), h / 2 + 2pt + uy * (calc.max(..ys) - p.at(1)))
  }
  _canvas(ux * (calc.max(..xs) - calc.min(..xs)) + w + 4pt, uy * (calc.max(..ys) - calc.min(..ys)) + h + 4pt, {
    for e in edges { _line(pos(e.at(0)), pos(e.at(1))) }
    for e in edges {
      if e.len() > 2 {
        let ((ax, ay), (bx, by)) = (pos(e.at(0)), pos(e.at(1)))
        _at((ax + bx) / 2, (ay + by) / 2, box(fill: white, inset: 2pt, e.at(2)))
      }
    }
    for (name, p) in nodes {
      let (x, y) = pos(name)
      let kind = p.at(3, default: "entity")
      let shape = if kind == "relation" {
        polygon(fill: white, stroke: 0.5pt, (0pt, h / 2), (w / 2, 0pt), (w, h / 2), (w / 2, h))
      } else if kind == "attribute" {
        ellipse(width: 2.2cm, height: 0.8cm, fill: white, stroke: 0.5pt)
      } else {
        rect(width: 2.2cm, height: 0.8cm, fill: white, stroke: 0.5pt)
      }
      _at(x, y, shape)
      _at(x, y, p.at(2))
    }
  })
}

// ---------- UML class diagrams, Software Engineering ----------

// classes: (name: (x, y, title, (attributes), (methods)))
// relations: (("Sub", "Super", "inherit"), ("Whole", "Part", "compose"))
// Kinds: "inherit", "compose", "aggregate", "assoc".
#let uml(classes: (:), relations: (), unit: (4.6cm, 3.2cm), width: 3.4cm) = context {
  let (ux, uy) = unit
  let box-of(c) = {
    let part(items) = block(width: 100%, inset: 4pt, stroke: (top: 0.5pt),
      above: 0pt, below: 0pt, align(left, items.join(linebreak())))
    block(width: width, stroke: 0.5pt, fill: white, {
      set text(size: 9pt)
      set par(justify: false, leading: 0.5em)
      block(width: 100%, inset: 4pt, above: 0pt, below: 0pt, align(center, strong(c.at(2))))
      part(c.at(3, default: ()))
      part(c.at(4, default: ()))
    })
  }
  let sizes = (:)
  for (name, c) in classes { sizes.insert(name, measure(box-of(c))) }
  let xs = classes.values().map(c => c.at(0))
  let ys = classes.values().map(c => c.at(1))
  let tall = calc.max(..sizes.values().map(s => s.height))
  let pos(name) = {
    let c = classes.at(name)
    (width / 2 + 1pt + ux * (c.at(0) - calc.min(..xs)), tall / 2 + 1pt + uy * (calc.max(..ys) - c.at(1)))
  }
  // Point on the border of box `name`, on the way to point `other`.
  let border(name, other) = {
    let (x, y) = pos(name)
    let (dx, dy) = ((other.at(0) - x) / 1pt, (other.at(1) - y) / 1pt)
    let tx = if dx == 0 { 1e9 } else { (width / 2) / 1pt / calc.abs(dx) }
    let ty = if dy == 0 { 1e9 } else { (sizes.at(name).height / 2) / 1pt / calc.abs(dy) }
    let t = calc.min(tx, ty)
    (x + t * dx * 1pt, y + t * dy * 1pt)
  }
  _canvas(ux * (calc.max(..xs) - calc.min(..xs)) + width + 2pt, uy * (calc.max(..ys) - calc.min(..ys)) + tall + 2pt, {
    for (from, to, kind) in relations {
      let a = border(from, pos(to))
      let b = border(to, pos(from))
      _line(a, b)
      // Unit vector from a to b.
      let (dx, dy) = ((b.at(0) - a.at(0)) / 1pt, (b.at(1) - a.at(1)) / 1pt)
      let len = calc.sqrt(dx * dx + dy * dy)
      let (vx, vy) = (dx / len, dy / len)
      // Point `back` behind p along (sx, sy), moved `side` sideways.
      let off(p, sx, sy, back, side) = (p.at(0) - back * sx - side * sy, p.at(1) - back * sy + side * sx)
      if kind == "inherit" {
        place(top + left, polygon(fill: white, stroke: 0.5pt,
          b, off(b, vx, vy, 9pt, 5pt), off(b, vx, vy, 9pt, -5pt)))
      } else if kind == "compose" or kind == "aggregate" {
        place(top + left, polygon(fill: if kind == "compose" { black } else { white }, stroke: 0.5pt,
          a, off(a, -vx, -vy, 7pt, 4pt), off(a, -vx, -vy, 14pt, 0pt), off(a, -vx, -vy, 7pt, -4pt)))
      }
    }
    for (name, c) in classes {
      let (x, y) = pos(name)
      _at(x, y, box-of(c))
    }
  })
}

// ---------- Logic gates (IEC symbols), Technische Informatik ----------

// A circuit is written as (gate, input, input, ...). Gates:
// "and", "or", "not", "nand", "nor", "xor". Inputs are labels or gates.
//   #circuit(("or", ("and", $a$, $b$), ("not", $c$)), output: $y$)
#let circuit(expr, output: none) = context {
  let symbols = ("and": [&], "or": [$>= 1$], "not": [1], "nand": [&], "nor": [$>= 1$], "xor": [$= 1$])
  let height-of(e) = if type(e) == array { 1 + calc.max(..e.slice(1).map(height-of)) } else { 0 }
  let row = 0.8cm
  let col = 1.8cm
  let (gw, x0) = (0.8cm, 0.8cm)
  // Returns (gates, wires, leaves, x of the output, y of the output, next free row).
  let layout-gate(e, slot) = {
    if type(e) != array {
      let y = row * slot + row / 2
      return ((), (), ((y, e),), x0, y, slot + 1)
    }
    let (gates, wires, leaves, inputs) = ((), (), (), ())
    for child in e.slice(1) {
      let (g, w, l, x, y, next) = layout-gate(child, slot)
      gates += g
      wires += w
      leaves += l
      inputs.push((x, y))
      slot = next
    }
    let y = inputs.map(p => p.at(1)).sum() / inputs.len()
    let left-edge = x0 + col * height-of(e) - gw
    let size = calc.max(0.8cm, 0.4cm * inputs.len())
    for (i, p) in inputs.enumerate() {
      let port = y - size / 2 + size * ((i + 0.5) / inputs.len())
      wires.push((p, (left-edge, port)))
    }
    let negated = e.first() in ("not", "nand", "nor")
    gates.push((left-edge, y, size, symbols.at(e.first()), negated))
    let out = left-edge + gw + if negated { 5pt } else { 0pt }
    (gates, wires, leaves, out, y, slot)
  }
  let (gates, wires, leaves, x, y, rows) = layout-gate(expr, 0)
  _canvas(x + 1cm, row * rows, {
    for ((ax, ay), (bx, by)) in wires {
      let mid = bx - 7pt
      _line((ax, ay), (mid, ay))
      _line((mid, ay), (mid, by))
      _line((mid, by), (bx, by))
    }
    for (ly, label) in leaves { _at(x0 - 10pt, ly, label) }
    for (gx, gy, size, symbol, negated) in gates {
      place(top + left, dx: gx, dy: gy - size / 2, rect(width: gw, height: size, stroke: 0.5pt, fill: white))
      _at(gx + gw / 2, gy, symbol)
      if negated {
        place(top + left, dx: gx + gw, dy: gy - 2.5pt, circle(radius: 2.5pt, stroke: 0.5pt, fill: white))
      }
    }
    _line((x, y), (x + 0.5cm, y))
    if output != none { _at(x + 0.75cm, y, output) }
  })
}

// ---------- Scheduling (Gantt chart), Betriebssysteme ----------

// Each entry is (process, duration). Use none as process for idle time.
//   #gantt(([P1], 3), ([P2], 5), (none, 1), ([P1], 2))
#let gantt(..slots, unit: 0.7cm) = context {
  let list = slots.pos()
  let total = list.map(s => s.at(1)).sum()
  _canvas(unit * total + 1cm, 1.3cm, {
    let t = 0
    for (name, duration) in list {
      place(top + left, dx: 0.5cm + unit * t, dy: 0pt,
        rect(width: unit * duration, height: 0.8cm, stroke: 0.5pt,
          fill: if name == none { luma(230) } else { white }))
      if name != none { _at(0.5cm + unit * (t + duration / 2), 0.4cm, name) }
      _at(0.5cm + unit * t, 1.05cm, text(8pt, str(t)))
      t += duration
    }
    _at(0.5cm + unit * t, 1.05cm, text(8pt, str(t)))
  })
}

// ---------- Sequence diagrams, Netzwerke and Software Engineering ----------

// actors: names from left to right. Each message: (from, to, label),
// where from and to are positions in the list, starting at 0.
//   #sequence(("Client", "Server"), (0, 1, [SYN]), (1, 0, [SYN, ACK]))
#let sequence(actors, ..messages, gap: 5cm) = context {
  let list = messages.pos()
  let row = 0.8cm
  let px(i) = 1.5cm + gap * i
  let height = 1cm + row * (list.len() + 0.5)
  _canvas(gap * (actors.len() - 1) + 3cm, height, {
    for (i, actor) in actors.enumerate() {
      _line((px(i), 0.7cm), (px(i), height), dash: "dashed")
      _at(px(i), 0.35cm, box(stroke: 0.5pt, inset: 6pt, actor))
    }
    for (n, (from, to, label)) in list.enumerate() {
      assert(from != to, message: "a message needs two different actors")
      let y = 1cm + row * (n + 0.8)
      let dir = if to > from { 1 } else { -1 }
      _line((px(from), y), (px(to), y))
      place(top + left, polygon(fill: black,
        (px(to), y), (px(to) - 6pt * dir, y - 2.5pt), (px(to) - 6pt * dir, y + 2.5pt)))
      _at((px(from) + px(to)) / 2, y - 7pt, label)
    }
  })
}
