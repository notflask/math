<h2><img src="./assets/math.svg" alt="" width="40" align="absmiddle" />&nbsp;&nbsp;math</h2>

**Meine mathematischen Arbeiten und Bibliotheken für Typst**

Du schreibst eine Mitschrift zu Analysis I. Mit zwei Zeilen bekommst du Titelseite, nummerierte Sätze und Definitionen und Graphen, alles in Schwarz-Weiß.

### So funktioniert’s

- `lib/math.typ` setzt Seite, Titelseite und durchnummerierte Kästen für Sätze und Definitionen.
- `lib/plot.typ` zeichnet 2D- und 3D-Graphen, `lib/cs.typ` ergänzt Befehle für Informatik.
- In `papers/` liegen fertige Arbeiten, zum Beispiel zur Aussagenlogik.

### Benutzung

```typst
#import "lib/math.typ": *
#show: notes.with(title: "Analysis I", author: "Name")
```

```bash
typst compile --root . papers/aussagenlogik.typ
```

[Bibliothek](lib/) · [Arbeiten](papers/)
