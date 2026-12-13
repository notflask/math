#import "/lib/math.typ": *
#show: notes.with(title: "Aussagenlogik", author: "Danilo Skyba", titlepage: true)

== Aufgabe 1

Entscheide, ob es sich um eine Aussage handelt. Wenn ja: wahr oder falsch?
+ $7$ ist eine Primzahl.
+ $x + 3 = 5$.
+ Jede gerade Zahl größer als $2$ ist die Summe zweier Primzahlen.
+ Rechne $2 dot 3$ aus!
+ $sqrt(2) in QQ$.

=== #ul[Lösung]:

1. Es ist eine Primzahl, weil 7 hat ein Form von $2n + 1$ mit #ul[$n = 3$].
2. Keine Aussage, weil $x$ unbekannt ist.
3. Es ist eine Aussage. Ob es wahr oder falsch ist: weiß ich nicht.
4. Es ist keine Aussage.
5. Falsche Aussage, weil $sqrt(2) in RR$ ist.

== Aufgabe 2

Es sei $A$: „$6$ ist gerade“, $B$: „$6$ ist durch $4$ teilbar“, $C$: „$6 < 10$“. \
Bestimme den Wahrheitswert von: (a) $A and B$, #h(0.5em) (b) $A or B$, #h(0.5em) (c) $not B -> C$,
#h(0.5em) (d) $B -> not C$, \ (e) $(A <-> B) or not C$.

=== #ul[Lösung]:
#truthtable(($A$, $B$, $C$),
  ($lnot A$, "ffffwwww"),
  ($lnot B$, "ffwwffww"),
  ($lnot C$, "fwfwfwfw"),
  ($A and B$, "wwffffff"),
  ($A or B$, "wwwwwwff"),
  ($lnot B -> C$, "wwwfwwwf"),
  ($B -> lnot C$, "fwwwfwww"),
  ($A <-> B$, "wwffffww"),
  ($(A <-> B) or lnot C$, "wwfwfwww")
)

a) Falsch. 6 ist gerade, aber nicht durch 4 teilbar. \
b) Wahr. 6 ist gerade, aber immernoch nicht durch 4 teilbar. \
c) Wahr. 6 ist #ul[nicht] durch 4 teilbar (w) und 6 ist immer < 10 (w). $w -> w = w$ \
d) Wahr. 6 ist durch 4 teilbar (f) und 6 ist immernoch < 10 (w). $f -> w = w$ \
e) Falsch. $A = w, B = f, land C = f$ -> $A <-> B = f$, $f or f = f$

