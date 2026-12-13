// plot.typ: 2D and 3D drawings, no extra packages.
// math.typ loads it, so this is enough:
//   #import "lib/math.typ": *
//   #plot2d(draw.fn(x => x * x))
//   #plot3d(draw.vector((1, 2, 3)))
// plot2d and plot3d draw the picture, draw.* describes what is in it.
// Points are (x, y) in 2D and (x, y, z) in 3D.

// =====================================================================
// Vector arithmetic (draw.plus, draw.cross, ...)
// =====================================================================
#let plus(a, b) = a.zip(b).map(((x, y)) => x + y)
#let minus(a, b) = a.zip(b).map(((x, y)) => x - y)
#let times(a, s) = a.map(x => x * s)
#let dot(a, b) = a.zip(b).map(((x, y)) => x * y).sum()
#let cross(a, b) = (
  a.at(1) * b.at(2) - a.at(2) * b.at(1),
  a.at(2) * b.at(0) - a.at(0) * b.at(2),
  a.at(0) * b.at(1) - a.at(1) * b.at(0),
)
#let magnitude(a) = calc.sqrt(dot(a, a))
#let unit(a) = times(a, 1 / magnitude(a))

// =====================================================================
// Items. Common options: color, width, dash, label.
// =====================================================================
#let _item(kind, data, style) = (kind: kind) + data + style.named()

// --- curves (2D) ---
#let fn(f, from: auto, to: auto, ..s) = _item("fn", (f: f, from: from, to: to), s)
#let param(f, t: (0, 2 * calc.pi), ..s) = _item("param", (f: f, t: t), s)       // f(t) = (x, y)
#let polar(r, t: (0, 2 * calc.pi), ..s) = param(a => (r(a) * calc.cos(a), r(a) * calc.sin(a)), t: t, ..s)
#let implicit(F, ..s) = _item("implicit", (F: F), s)                            // F(x, y) = 0
#let circle(center, r, ..s) = param(a => (center.at(0) + r * calc.cos(a), center.at(1) + r * calc.sin(a)), ..s)
#let ellipse(center, a, b, ..s) = param(t => (center.at(0) + a * calc.cos(t), center.at(1) + b * calc.sin(t)), ..s)
#let tangent(f, at, ..s) = {
  let h = 0.00001
  let m = (f(at + h) - f(at - h)) / (2 * h)
  _item("line", (a: (at, f(at)), b: (at + 1, f(at) + m)), s)
}
#let hline(y, ..s) = _item("line", (a: (0, y), b: (1, y), dash: "dashed", width: 0.5pt), s)
#let vline(x, ..s) = _item("line", (a: (x, 0), b: (x, 1), dash: "dashed", width: 0.5pt), s)

// --- areas and sums (2D) ---
#let area(f, a, b, g: none, ..s) = _item("area", (f: f, a: a, b: b, g: g), s)    // between f and g
#let riemann(f, a, b, n, side: "left", ..s) = _item("riemann", (f: f, a: a, b: b, n: n, side: side), s)
#let field(F, n: 12, ..s) = _item("field", (F: F, n: n), s)                     // F(x, y) = (u, v)

// --- points, vectors, straight lines (2D and 3D) ---
#let point(p, name: none, guides: false, ..s) = _item("point", (p: p, name: name, guides: guides), s)
#let points(list, ..s) = list.map(p => point(p, ..s))
// vector(tip) starts at the origin, vector(from, tip) starts anywhere.
#let vector(..s) = {
  let p = s.pos()
  let (a, b) = if p.len() == 1 { (p.first().map(_ => 0), p.first()) } else { (p.at(0), p.at(1)) }
  _item("vector", (a: a, b: b), arguments(..s.named()))
}
#let segment(a, b, ..s) = _item("segment", (a: a, b: b), s)
#let line(a, b, ..s) = _item("line", (a: a, b: b), s)                           // through a and b
#let ray-line(p, direction, ..s) = _item("line", (a: p, b: plus(p, direction)), s) // Gerade in Parameterform
#let polygon(..s) = _item("polygon", (points: s.pos()), arguments(..s.named()))
#let angle(vertex, a, b, radius: 0.6, ..s) = _item("angle", (vertex: vertex, a: a, b: b, radius: radius), s)
#let note(p, body, ..s) = _item("note", (p: p, body: body), s)

// --- 3D only ---
// Planes: point and normal, coordinate form ax + by + cz = d,
// parameter form (point and two directions), or three points.
#let plane(p, normal, ..s) = _item("plane", (p: p, n: normal), s)
#let plane-eq(a, b, c, d, ..s) = plane(times((a, b, c), d / dot((a, b, c), (a, b, c))), (a, b, c), ..s)
#let plane-span(p, u, v, ..s) = plane(p, cross(u, v), ..s)
#let plane-points(a, b, c, ..s) = plane(a, cross(minus(b, a), minus(c, a)), ..s)
#let surface(f, x: auto, y: auto, n: 28, ..s) = _item("surface", (f: f, x: x, y: y, n: n), s)   // z = f(x, y)
#let patch(f, u: (0, 1), v: (0, 1), n: (24, 24), ..s) = _item("patch", (f: f, u: u, v: v, n: n), s) // f(u, v) = (x, y, z)
#let curve(f, t: (0, 2 * calc.pi), n: 160, ..s) = _item("curve", (f: f, t: t, n: n), s)          // f(t) = (x, y, z)
#let sphere(center, r, ..s) = patch((u, v) => plus(center, (
  r * calc.sin(v) * calc.cos(u), r * calc.sin(v) * calc.sin(u), r * calc.cos(v),
)), u: (0, 2 * calc.pi), v: (0, calc.pi), n: (32, 18), ..s)
#let cylinder(center, r, h, caps: true, ..s) = {
  let (cx, cy, cz) = center
  let side = patch((u, z) => (cx + r * calc.cos(u), cy + r * calc.sin(u), cz + z),
    u: (0, 2 * calc.pi), v: (0, h), n: (36, 10), ..s)
  let disc(z) = patch((u, q) => (cx + q * calc.cos(u), cy + q * calc.sin(u), z),
    u: (0, 2 * calc.pi), v: (0, r), n: (36, 4), ..s)
  if caps { (side, disc(cz), disc(cz + h)) } else { (side,) }
}
#let cone(center, r, h, ..s) = {
  let (cx, cy, cz) = center
  (
    patch((u, q) => (cx + r * (1 - q) * calc.cos(u), cy + r * (1 - q) * calc.sin(u), cz + h * q),
      u: (0, 2 * calc.pi), v: (0, 1), n: (36, 10), ..s),
    patch((u, q) => (cx + q * calc.cos(u), cy + q * calc.sin(u), cz),
      u: (0, 2 * calc.pi), v: (0, r), n: (36, 4), ..s),
  )
}
// Box from one corner with side lengths (dx, dy, dz).
#let cuboid(corner, size, ..s) = {
  let (x, y, z) = corner
  let (a, b, c) = size
  let face(o, e1, e2) = patch((u, v) => plus(o, plus(times(e1, u), times(e2, v))), n: (6, 6), ..s)
  (
    face((x, y, z), (a, 0, 0), (0, b, 0)), face((x, y, z + c), (a, 0, 0), (0, b, 0)),
    face((x, y, z), (a, 0, 0), (0, 0, c)), face((x, y + b, z), (a, 0, 0), (0, 0, c)),
    face((x, y, z), (0, b, 0), (0, 0, c)), face((x + a, y, z), (0, b, 0), (0, 0, c)),
  )
}

// =====================================================================
// Shared helpers
// =====================================================================
#let _num(v) = str(calc.round(float(v), digits: 2)).replace(".", ",")
#let _ticks(a, b, count: 8) = {
  let raw = (b - a) / count
  let base = calc.pow(10.0, calc.floor(calc.log(raw)))
  let factor = raw / base
  let step = base * if factor <= 1 { 1 } else if factor <= 2 { 2 } else if factor <= 5 { 5 } else { 10 }
  range(int(calc.ceil(a / step)), int(calc.floor(b / step)) + 1)
    .map(i => i * step).filter(v => calc.abs(v) > step / 2)
}
#let _stroke(it, width: 0.9pt) = (
  paint: it.at("color", default: black),
  thickness: it.at("width", default: width),
  dash: it.at("dash", default: none),
  cap: "round",
)
// Arrow tip at point b, coming from point a (page coordinates).
#let _tip(a, b, color) = {
  let (dx, dy) = ((b.at(0) - a.at(0)) / 1pt, (b.at(1) - a.at(1)) / 1pt)
  let n = calc.sqrt(dx * dx + dy * dy)
  if n == 0 { return }
  let (ux, uy) = (dx / n, dy / n)
  let (x, y) = b
  place(top + left, std.polygon(fill: color, (x, y),
    (x - 7pt * ux + 2.6pt * uy, y - 7pt * uy - 2.6pt * ux),
    (x - 7pt * ux - 2.6pt * uy, y - 7pt * uy + 2.6pt * ux)))
}
// Content centred on p, shifted by (ax, ay) half sizes. Needs a context.
#let _tag(p, body, ax: 0, ay: 0) = {
  let size = measure(body)
  place(top + left,
    dx: p.at(0) + size.width * ((ax - 1) / 2),
    dy: p.at(1) + size.height * ((ay - 1) / 2), body)
}
// Path through page points; none starts a new piece.
#let _path(points, stroke) = {
  let parts = ()
  let pen = false
  for p in points {
    if p == none { pen = false; continue }
    parts.push(if pen { std.curve.line(p) } else { std.curve.move(p) })
    pen = true
  }
  if parts.len() > 1 { place(top + left, std.curve(stroke: stroke, ..parts)) }
}
// Part of the line a + t (b - a) inside the box, for t in [t0, t1].
#let _clip(a, b, lows, highs, t0, t1) = {
  for i in range(a.len()) {
    let d = b.at(i) - a.at(i)
    if d == 0 {
      if a.at(i) < lows.at(i) or a.at(i) > highs.at(i) { return none }
    } else {
      let u = (lows.at(i) - a.at(i)) / d
      let v = (highs.at(i) - a.at(i)) / d
      t0 = calc.max(t0, calc.min(u, v))
      t1 = calc.min(t1, calc.max(u, v))
    }
  }
  if t0 >= t1 { return none }
  let at(t) = plus(a, times(minus(b, a), t))
  (at(t0), at(t1))
}
#let _flatten(items) = items.map(i => if type(i) == array { _flatten(i) } else { (i,) }).sum(default: ())

// =====================================================================
// 2D
// =====================================================================
#let plot2d(
  x: (-5, 5), y: (-5, 5),
  width: 11cm, height: 7cm,
  equal: false,             // true: same scale on both axes (for geometry)
  grid: false,
  axis-labels: ($x$, $y$),
  ..items,
) = context {
  let list = _flatten(items.pos())
  let (x0, x1) = x
  let (y0, y1) = y
  let w = width
  let h = if equal { w * ((y1 - y0) / (x1 - x0)) } else { height }
  let X(v) = w * ((v - x0) / (x1 - x0))
  let Y(v) = h * ((y1 - v) / (y1 - y0))
  // Very large values are cut off so that the page stays manageable.
  let P(p) = (X(calc.clamp(p.at(0), 2 * x0 - x1, 2 * x1 - x0)), Y(calc.clamp(p.at(1), 2 * y0 - y1, 2 * y1 - y0)))
  let inside(p) = p.at(0) >= x0 and p.at(0) <= x1 and p.at(1) >= y0 and p.at(1) <= y1
  let ax-y = Y(calc.clamp(0, y0, y1))
  let ax-x = X(calc.clamp(0, x0, x1))
  let samples(a, b, n) = range(n + 1).map(i => a + (b - a) * (i / n))

  // A list of points (or none) as a curve, broken at poles.
  let trace(pts, stroke) = {
    let out = ()
    let last = none
    for p in pts {
      if p != none and last != none and ((p.at(1) > y1 and last.at(1) < y0) or (p.at(1) < y0 and last.at(1) > y1)) {
        out.push(none)
      }
      out.push(if p == none { none } else { P(p) })
      last = p
    }
    _path(out, stroke)
  }

  // Parts that are cut off at the border of the drawing.
  let filled = {
    for it in list {
      let color = it.at("color", default: luma(120))
      let fill = it.at("fill", default: color.lighten(70%).transparentize(30%))
      if it.kind == "area" {
        let xs = samples(it.a, it.b, 200)
        let upper = xs.map(v => P((v, (it.f)(v))))
        let lower = xs.map(v => P((v, if it.g == none { 0 } else { (it.g)(v) }))).rev()
        place(top + left, std.polygon(fill: fill, stroke: none, ..upper, ..lower))
      } else if it.kind == "riemann" {
        let d = (it.b - it.a) / it.n
        for i in range(it.n) {
          let at = it.a + d * (i + if it.side == "right" { 1 } else if it.side == "middle" { 0.5 } else { 0 })
          let v = (it.f)(at)
          place(top + left, std.polygon(fill: fill, stroke: 0.4pt + luma(60),
            P((it.a + d * i, 0)), P((it.a + d * i, v)), P((it.a + d * (i + 1), v)), P((it.a + d * (i + 1), 0))))
        }
      } else if it.kind == "polygon" {
        place(top + left, std.polygon(fill: it.at("fill", default: none), stroke: _stroke(it), ..it.points.map(P)))
      }
    }
  }

  let curves = {
    for it in list {
      if it.kind == "fn" {
        let a = if it.from == auto { x0 } else { it.from }
        let b = if it.to == auto { x1 } else { it.to }
        trace(samples(a, b, 401).map(v => {
          let r = (it.f)(v)
          if r == none { none } else { (v, r) }
        }), _stroke(it))
      } else if it.kind == "param" {
        trace(samples(..it.t, 360).map(it.f), _stroke(it))
      } else if it.kind == "line" {
        let part = _clip(it.a, it.b, (x0, y0), (x1, y1), -1e9, 1e9)
        if part != none { place(top + left, std.line(start: P(part.first()), end: P(part.last()), stroke: _stroke(it))) }
      } else if it.kind == "implicit" {
        // Marching squares: find where F changes sign on a fine grid.
        let n = 120
        let gx = samples(x0, x1, n + 1)
        let gy = samples(y0, y1, n + 1)
        let values = gx.map(a => gy.map(b => (it.F)(a, b)))
        for i in range(n + 1) {
          for j in range(n + 1) {
            let corners = ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))
            let hits = ()
            for k in range(4) {
              let (p, q) = (corners.at(k), corners.at(calc.rem(k + 1, 4)))
              let (u, v) = (values.at(p.at(0)).at(p.at(1)), values.at(q.at(0)).at(q.at(1)))
              if (u < 0) != (v < 0) {
                let t = u / (u - v)
                hits.push(P((
                  gx.at(p.at(0)) + t * (gx.at(q.at(0)) - gx.at(p.at(0))),
                  gy.at(p.at(1)) + t * (gy.at(q.at(1)) - gy.at(p.at(1))),
                )))
              }
            }
            if hits.len() >= 2 { place(top + left, std.line(start: hits.at(0), end: hits.at(1), stroke: _stroke(it))) }
          }
        }
      } else if it.kind == "field" {
        let (dx, dy) = ((x1 - x0) / it.n, (y1 - y0) / it.n)
        let room = calc.min(w / it.n / 1pt, h / it.n / 1pt) * 0.75
        for i in range(it.n) {
          for j in range(it.n) {
            let at = (x0 + dx * (i + 0.5), y0 + dy * (j + 0.5))
            let (u, v) = (it.F)(..at)
            // direction on the page
            let (pu, pv) = (u * (w / 1pt) / (x1 - x0), -v * (h / 1pt) / (y1 - y0))
            let len = calc.sqrt(pu * pu + pv * pv)
            if len > 0 {
              let (cx, cy) = P(at)
              let (ex, ey) = (pu / len * room * 0.5pt, pv / len * room * 0.5pt)
              let color = it.at("color", default: luma(90))
              place(top + left, std.line(start: (cx - ex, cy - ey), end: (cx + ex, cy + ey), stroke: 0.5pt + color))
              _tip((cx - ex, cy - ey), (cx + ex, cy + ey), color)
            }
          }
        }
      }
    }
  }

  let marks = {
    for it in list {
      let color = it.at("color", default: black)
      let label = it.at("label", default: none)
      if it.kind == "vector" or it.kind == "segment" {
        let (a, b) = (P(it.a), P(it.b))
        place(top + left, std.line(start: a, end: b, stroke: _stroke(it)))
        if it.kind == "vector" { _tip(a, b, color) }
        if label != none {
          // Beside the middle of the arrow.
          let (dx, dy) = ((b.at(0) - a.at(0)) / 1pt, (b.at(1) - a.at(1)) / 1pt)
          let n = calc.max(calc.sqrt(dx * dx + dy * dy), 0.001)
          _tag(((a.at(0) + b.at(0)) / 2 + 9pt * (dy / n), (a.at(1) + b.at(1)) / 2 - 9pt * (dx / n)),
            text(color, label))
        }
      } else if it.kind == "point" and inside(it.p) {
        let (px, py) = P(it.p)
        if it.guides {
          for end in ((px, ax-y), (ax-x, py)) {
            place(top + left, std.line(start: (px, py), end: end, stroke: (paint: luma(120), thickness: 0.4pt, dash: "dashed")))
          }
        }
        place(top + left, dx: px - 2pt, dy: py - 2pt, std.circle(radius: 2pt, fill: color))
        let body = if it.name != none [#it.name\(#_num(it.p.at(0)) | #_num(it.p.at(1))\)] else { label }
        if body != none {
          let (ax, ay) = it.at("at", default: (1, -1))
          _tag((px + 3pt * ax, py + 3pt * ay), text(color, body), ax: ax, ay: ay)
        }
      } else if it.kind == "note" {
        _tag(P(it.p), text(color, it.body))
      } else if it.kind == "angle" {
        let start = calc.atan2(..it.a.map(float))
        let sweep = calc.atan2(..it.b.map(float)) - start
        if sweep < -180deg { sweep += 360deg }
        if sweep > 180deg { sweep -= 360deg }
        let at(t, r) = P((it.vertex.at(0) + r * calc.cos(t), it.vertex.at(1) + r * calc.sin(t)))
        _path(range(41).map(i => at(start + sweep * (i / 40), it.radius)), 0.6pt + color)
        let middle = start + sweep / 2
        if calc.abs(calc.abs(sweep.deg()) - 90) < 0.01 {
          let (px, py) = at(middle, it.radius * 0.55)
          place(top + left, dx: px - 1pt, dy: py - 1pt, std.circle(radius: 1pt, fill: color))
        }
        if label != none { _tag(at(middle, it.radius * 1.45), text(color, label)) }
      } else if (it.kind == "fn" or it.kind == "param" or it.kind == "line") and label != none {
        // Label at the last visible point of the curve.
        let candidates = if it.kind == "fn" {
          samples(x0, x1, 100).map(v => (v, (it.f)(v))).filter(p => p.last() != none)
        } else if it.kind == "param" {
          samples(..it.t, 100).map(it.f)
        } else {
          let part = _clip(it.a, it.b, (x0, y0), (x1, y1), -1e9, 1e9)
          if part == none { () } else { samples(0, 1, 20).map(t => plus(part.first(), times(minus(part.last(), part.first()), t * 0.92))) }
        }
        let visible = candidates.filter(inside)
        if visible.len() > 0 { _tag(P(visible.last()), text(color, label), ax: -1, ay: -1) }
      } else if it.kind == "area" and label != none {
        let mid = (it.a + it.b) / 2
        let low = if it.g == none { 0 } else { (it.g)(mid) }
        _tag(P((mid, ((it.f)(mid) + low) / 2)), label)
      }
    }
  }

  block(breakable: false, width: 100%, above: 1.6em, below: 1.6em, align(center,
    std.box(width: w, height: h, align(top + left, {
      set text(size: 8pt)
      set par(justify: false, first-line-indent: 0pt)
      if grid {
        for v in _ticks(x0, x1) { place(top + left, std.line(start: (X(v), 0pt), end: (X(v), h), stroke: 0.3pt + luma(220))) }
        for v in _ticks(y0, y1) { place(top + left, std.line(start: (0pt, Y(v)), end: (w, Y(v)), stroke: 0.3pt + luma(220))) }
      }
      place(top + left, std.box(width: w, height: h, clip: true, align(top + left, filled)))
      // Axes
      place(top + left, std.line(start: (0pt, ax-y), end: (w, ax-y), stroke: 0.4pt))
      place(top + left, std.line(start: (ax-x, h), end: (ax-x, 0pt), stroke: 0.4pt))
      _tip((0pt, ax-y), (w + 4pt, ax-y), black)
      _tip((ax-x, h), (ax-x, -4pt), black)
      _tag((w + 8pt, ax-y), axis-labels.first(), ax: 1)
      _tag((ax-x + 6pt, -2pt), axis-labels.last(), ax: 1)
      for v in _ticks(x0, x1) {
        place(top + left, std.line(start: (X(v), ax-y - 2pt), end: (X(v), ax-y + 2pt), stroke: 0.4pt))
        _tag((X(v), ax-y + 4pt), _num(v), ay: 1)
      }
      for v in _ticks(y0, y1) {
        place(top + left, std.line(start: (ax-x - 2pt, Y(v)), end: (ax-x + 2pt, Y(v)), stroke: 0.4pt))
        _tag((ax-x - 4pt, Y(v)), _num(v), ax: -1)
      }
      place(top + left, std.box(width: w, height: h, clip: true, align(top + left, curves)))
      marks
    })),
  ))
}

// =====================================================================
// 3D
// =====================================================================
#let plot3d(
  x: (-3, 3), y: (-3, 3), z: auto,
  width: 11cm,
  azimuth: 30deg,           // turn around the z axis
  elevation: 22deg,         // look more from above
  ticks: true,
  floor-grid: false,
  colors: (rgb("#a8dcf7"), rgb("#f7a8cb")),   // surfaces: low to high
  ..items,
) = context {
  let list = _flatten(items.pos())
  let samples(a, b, n) = range(n + 1).map(i => a + (b - a) * (i / n))

  // z range: given, or large enough for everything with a fixed size.
  let z = if z != auto { z } else {
    let heights = (0,)
    for it in list {
      if it.kind in ("vector", "segment") { heights += (it.a.at(2), it.b.at(2)) }
      if it.kind == "point" { heights.push(it.p.at(2)) }
      if it.kind == "polygon" { heights += it.points.map(p => p.at(2)) }
      if it.kind == "curve" { heights += samples(..it.t, 40).map(t => (it.f)(t).at(2)) }
      if it.kind == "patch" {
        for u in samples(..it.u, 8) { for v in samples(..it.v, 8) { heights.push((it.f)(u, v).at(2)) } }
      }
      if it.kind == "surface" {
        for a in samples(..if it.x == auto { x } else { it.x }, 12) {
          for b in samples(..if it.y == auto { y } else { it.y }, 12) {
            let h = (it.f)(a, b)
            if h != none { heights.push(h) }
          }
        }
      }
    }
    let (low, high) = (calc.min(..heights), calc.max(..heights))
    if high - low < 0.001 { (-3, 3) } else { (low, high) }
  }
  let lows = (x.first(), y.first(), z.first())
  let highs = (x.last(), y.last(), z.last())
  let size = magnitude(minus(highs, lows))

  // View: depth grows towards the viewer.
  let towards = (calc.cos(elevation) * calc.cos(azimuth), calc.cos(elevation) * calc.sin(azimuth), calc.sin(elevation))
  let right = (-calc.sin(azimuth), calc.cos(azimuth), 0)
  let up = (-calc.sin(elevation) * calc.cos(azimuth), -calc.sin(elevation) * calc.sin(azimuth), calc.cos(elevation))
  let light = unit((0.5, 0.2, 0.85))

  // Everything becomes faces, short lines, dots and tips; far ones are drawn first.
  let prims = ()
  let labels = ()
  let depth(pts) = pts.map(p => dot(p, towards)).sum() / pts.len()

  let face(pts, fill, stroke) = (kind: "face", pts: pts, fill: fill, stroke: stroke, d: depth(pts))
  // A long line is cut into pieces so that surfaces can hide parts of it.
  let pieces(a, b, stroke, n) = {
    let at(i) = plus(a, times(minus(b, a), i / n))
    range(n).map(i => (kind: "seg", pts: (at(i), at(i + 1)), stroke: stroke, d: depth((at(i), at(i + 1))) + 0.01 * size))
  }
  let shade(color, pts) = {
    let n = cross(minus(pts.at(1), pts.at(0)), minus(pts.at(pts.len() - 1), pts.at(0)))
    if magnitude(n) == 0 { n = cross(minus(pts.at(2), pts.at(0)), minus(pts.at(pts.len() - 1), pts.at(1))) }
    let f = if magnitude(n) == 0 { 1 } else { calc.abs(dot(unit(n), light)) }
    if f < 0.6 { color.darken((0.6 - f) * 45%) } else { color.lighten((f - 0.6) * 55%) }
  }
  let blend(h, low, high) = {
    let t = if high == low { 0.5 } else { calc.clamp((h - low) / (high - low), 0, 1) }
    color.mix((colors.first(), 100% - t * 100%), (colors.last(), t * 100%), space: oklab)
  }
  // Faces of a grid of points, coloured by height unless a color is given.
  let mesh(grid-points, it, low, high) = {
    let out = ()
    let wire = it.at("wire", default: false)
    let opacity = it.at("opacity", default: 100%)
    for i in range(grid-points.len() - 1) {
      for j in range(grid-points.first().len() - 1) {
        let pts = (grid-points.at(i).at(j), grid-points.at(i + 1).at(j), grid-points.at(i + 1).at(j + 1), grid-points.at(i).at(j + 1))
        if pts.any(p => p == none) { continue }
        let base = it.at("color", default: blend(pts.map(p => p.at(2)).sum() / 4, low, high))
        let fill = shade(base, pts)
        if opacity < 100% { fill = fill.transparentize(100% - opacity) }
        let stroke = if wire { 0.3pt + luma(70) } else if opacity < 100% { none } else { 0.3pt + fill }
        out.push(face(pts, fill, stroke))
      }
    }
    out
  }

  let planes = list.filter(it => it.kind == "plane")
  // Splits a flat polygon at a plane into the part in front and behind.
  let cut(shape, n, p, sign) = {
    let kept = ()
    for k in range(shape.len()) {
      let a = shape.at(k)
      let b = shape.at(calc.rem(k + 1, shape.len()))
      let da = sign * dot(minus(a, p), n)
      let db = sign * dot(minus(b, p), n)
      if da >= -1e-9 { kept.push(a) }
      if (da > 1e-9 and db < -1e-9) or (da < -1e-9 and db > 1e-9) {
        kept.push(plus(a, times(minus(b, a), da / (da - db))))
      }
    }
    kept
  }

  for it in list {
    let color = it.at("color", default: black)
    let label = it.at("label", default: none)
    if it.kind == "vector" or it.kind == "segment" {
      prims += pieces(it.a, it.b, _stroke(it, width: 1pt), 30)
      if it.kind == "vector" {
        prims.push((kind: "tip", pts: (plus(it.a, times(minus(it.b, it.a), 0.9)), it.b), color: color, d: depth((it.b,)) + 0.02 * size))
      }
      if label != none { labels.push((p: plus(it.a, times(minus(it.b, it.a), 0.55)), body: text(color, label), ax: 1.2, ay: -1)) }
    } else if it.kind == "line" {
      let part = _clip(it.a, it.b, lows, highs, -1e9, 1e9)
      if part != none {
        prims += pieces(part.first(), part.last(), _stroke(it), 60)
        if label != none { labels.push((p: part.last(), body: text(color, label), ax: 1, ay: -1)) }
      }
    } else if it.kind == "point" {
      prims.push((kind: "dot", pts: (it.p,), color: color, d: depth((it.p,)) + 0.02 * size))
      if it.guides {
        let (a, b, c) = it.p
        let dashed = (paint: luma(110), thickness: 0.5pt, dash: "dashed")
        for (p, q) in (((a, b, c), (a, b, 0)), ((a, b, 0), (a, 0, 0)), ((a, b, 0), (0, b, 0))) {
          prims += pieces(p, q, dashed, 8)
        }
      }
      let body = if it.name != none [#it.name\(#_num(it.p.at(0)) | #_num(it.p.at(1)) | #_num(it.p.at(2))\)] else { label }
      if body != none { labels.push((p: it.p, body: text(color, body), ax: 1.15, ay: -1)) }
    } else if it.kind == "note" {
      labels.push((p: it.p, body: text(color, it.body), ax: 0, ay: 0))
    } else if it.kind == "curve" {
      let pts = samples(..it.t, it.n).map(it.f)
      for i in range(it.n) {
        let pair = (pts.at(i), pts.at(i + 1))
        prims.push((kind: "seg", pts: pair, stroke: _stroke(it, width: 1.1pt), d: depth(pair) + 0.01 * size))
      }
      if label != none { labels.push((p: pts.last(), body: text(color, label), ax: 1, ay: -1)) }
    } else if it.kind == "surface" {
      let xs = samples(..if it.x == auto { x } else { it.x }, it.n)
      let ys = samples(..if it.y == auto { y } else { it.y }, it.n)
      let pts = xs.map(a => ys.map(b => {
        let h = (it.f)(a, b)
        if h == none or h < z.first() or h > z.last() { none } else { (a, b, h) }
      }))
      prims += mesh(pts, it, ..z)
    } else if it.kind == "patch" {
      let pts = samples(..it.u, it.n.first()).map(u => samples(..it.v, it.n.last()).map(v => (it.f)(u, v)))
      prims += mesh(pts, it, ..z)
    } else if it.kind == "polygon" {
      let fill = it.at("fill", default: colors.first().transparentize(35%))
      prims.push(face(it.points, fill, _stroke(it, width: 0.7pt)))
    } else if it.kind == "plane" {
      // A huge square in the plane, then cut to the visible box.
      let n = unit(it.n)
      let helper = if calc.abs(n.at(2)) < 0.9 { (0, 0, 1) } else { (1, 0, 0) }
      let e1 = unit(cross(n, helper))
      let e2 = cross(n, e1)
      let middle = times(plus(lows, highs), 0.5)
      let centre = minus(middle, times(n, dot(minus(middle, it.p), n)))
      let reach = size * 2
      let shape = ((1, 1), (-1, 1), (-1, -1), (1, -1)).map(((a, b)) => plus(centre, plus(times(e1, a * reach), times(e2, b * reach))))
      for axis in range(3) {
        for (limit, sign) in ((lows.at(axis), 1), (highs.at(axis), -1)) {
          let kept = ()
          for k in range(shape.len()) {
            let p = shape.at(k)
            let q = shape.at(calc.rem(k + 1, shape.len()))
            let dp = sign * (p.at(axis) - limit)
            let dq = sign * (q.at(axis) - limit)
            if dp >= 0 { kept.push(p) }
            if (dp >= 0) != (dq >= 0) { kept.push(plus(p, times(minus(q, p), dp / (dp - dq)))) }
          }
          shape = kept
        }
      }
      if shape.len() >= 3 {
        let fill = shade(it.at("color", default: colors.first()), shape).transparentize(100% - it.at("opacity", default: 65%))
        // Split into small triangles, so that planes and lines cross correctly.
        let split(tri, level) = if level == 0 { (face(tri, fill, none),) } else {
          let (a, b, c) = tri
          let ab = times(plus(a, b), 0.5)
          let bc = times(plus(b, c), 0.5)
          let ca = times(plus(c, a), 0.5)
          split((a, ab, ca), level - 1) + split((ab, b, bc), level - 1) + split((ca, bc, c), level - 1) + split((ab, bc, ca), level - 1)
        }
        // Cut at the other planes, so that no two pieces pass through each other.
        let parts = (shape,)
        for other in planes {
          if magnitude(cross(n, unit(other.n))) < 1e-9 { continue }
          parts = parts.map(part => (cut(part, other.n, other.p, 1), cut(part, other.n, other.p, -1))
            .filter(half => half.len() >= 3)).sum(default: ())
        }
        for part in parts {
          let hub = times(part.fold((0, 0, 0), plus), 1 / part.len())
          for k in range(part.len()) {
            prims += split((hub, part.at(k), part.at(calc.rem(k + 1, part.len()))), 2)
          }
        }
        for k in range(shape.len()) {
          prims += pieces(shape.at(k), shape.at(calc.rem(k + 1, shape.len())), 0.5pt + luma(90), 16)
        }
        // Label inside the plane, near its first corner, in a darker colour.
        let hub = times(shape.fold((0, 0, 0), plus), 1 / shape.len())
        if label != none {
          labels.push((p: plus(hub, times(minus(shape.at(0), hub), 0.82)),
            body: text(it.at("color", default: colors.first()).darken(55%), label), ax: 0, ay: 0))
        }
      }
    }
  }

  // Intersection lines of the planes
  for i in range(planes.len()) {
    for j in range(i + 1, planes.len()) {
      let (n1, n2) = (planes.at(i).n, planes.at(j).n)
      let u = cross(n1, n2)
      if magnitude(u) < 1e-9 { continue }
      let (d1, d2) = (dot(n1, planes.at(i).p), dot(n2, planes.at(j).p))
      let p = times(cross(minus(times(n2, d1), times(n1, d2)), u), 1 / dot(u, u))
      let part = _clip(p, plus(p, u), lows, highs, -1e9, 1e9)
      if part != none { prims += pieces(part.first(), part.last(), 0.9pt + black, 60) }
    }
  }

  // Axes
  let origin = lows.zip(highs).map(((a, b)) => calc.clamp(0, a, b))
  for i in range(3) {
    let at(v) = origin.enumerate().map(((k, o)) => if k == i { v } else { o })
    let start = at(lows.at(i))
    let end = at(highs.at(i) + 0.08 * (highs.at(i) - lows.at(i)))
    prims += pieces(start, end, 0.5pt + black, 40)
    prims.push((kind: "tip", pts: (at(highs.at(i)), end), color: black, d: depth((end,)) + 0.02 * size))
    labels.push((p: end, body: ($x$, $y$, $z$).at(i), ax: if i == 0 { -1.6 } else { 1.6 }, ay: -0.6))
    if ticks {
      for v in _ticks(lows.at(i), highs.at(i), count: 6) {
        prims.push((kind: "dot", pts: (at(v),), color: black, small: true, d: depth((at(v),)) + 0.012 * size))
        labels.push((p: at(v), body: text(7pt, fill: luma(70), _num(v)), ax: if i == 2 { -1.3 } else { 0 }, ay: if i == 2 { 0 } else { 1.3 }))
      }
    }
  }
  if floor-grid {
    let h = origin.at(2)
    for v in _ticks(..x, count: 6) { prims += pieces((v, y.first(), h), (v, y.last(), h), 0.3pt + luma(200), 20) }
    for v in _ticks(..y, count: 6) { prims += pieces((x.first(), v, h), (x.last(), v, h), 0.3pt + luma(200), 20) }
  }

  // Scale the projection to the wanted width.
  let flat(p) = (dot(p, right), dot(p, up))
  let all = prims.map(q => q.pts).sum().map(flat)
  let (u0, u1) = (calc.min(..all.map(p => p.first())), calc.max(..all.map(p => p.first())))
  let (v0, v1) = (calc.min(..all.map(p => p.last())), calc.max(..all.map(p => p.last())))
  let scale = calc.min(width / 1pt / (u1 - u0), 420 / (v1 - v0)) * 1pt
  let P(p) = {
    let (u, v) = flat(p)
    ((u - u0) * scale, (v1 - v) * scale)
  }

  block(breakable: false, width: 100%, above: 1.8em, below: 1.8em, align(center,
    std.box(width: (u1 - u0) * scale, height: (v1 - v0) * scale, align(top + left, {
      set text(size: 9pt)
      set par(justify: false, first-line-indent: 0pt)
      for q in prims.sorted(key: q => q.d) {
        if q.kind == "face" {
          place(top + left, std.polygon(fill: q.fill, stroke: q.stroke, ..q.pts.map(P)))
        } else if q.kind == "seg" {
          place(top + left, std.line(start: P(q.pts.first()), end: P(q.pts.last()), stroke: q.stroke))
        } else if q.kind == "tip" {
          _tip(P(q.pts.first()), P(q.pts.last()), q.color)
        } else {
          let r = if q.at("small", default: false) { 0.9pt } else { 2.2pt }
          let (a, b) = P(q.pts.first())
          place(top + left, dx: a - r, dy: b - r, std.circle(radius: r, fill: q.color))
        }
      }
      for l in labels {
        let (a, b) = P(l.p)
        _tag((a + 3pt * l.ax, b + 3pt * l.ay), l.body, ax: l.ax, ay: l.ay)
      }
    })),
  ))
}
