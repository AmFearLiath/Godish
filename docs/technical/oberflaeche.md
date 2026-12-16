# GODISH · Oberfläche und Bauteile

Stand 16.12.2026 · [Start](../../README.md) · [Küstenstil](../game-design/art-bible.md)

![Baukatalog und Ausbauvorschau](../screens/wild-plans.png)

## Götterwerkstatt und Hain

**F3** nutzt die Holzrahmen, Schriften und Aktionssymbole der übrigen Bücher. `interface/workbench.gd` hält Welt, Inhalte, Bewohner, Szenarien, Protokoll, Klang und Natur in einem Fenster. Testinsel und Prüfpunkt bleiben über die untere Leiste erreichbar. `workshop.gd` bereitet die Versuche vor. [Bedienung](admin-and-testing.md)

Der Atlas zeigt nach Abschluss aller Küsten die Geschichte des siebten Gedecks auf der vorhandenen Seite des Hains. Der Kompass nennt den neuen Anlass. Die Bewohnerliste aktualisiert sich auch beim Besuch, sobald die siebte Person eintrifft. Die Feuerwache nutzt dieselbe Anzeige im Logbuch wie der Hinweis zum Nachlegen.

## Zwei Leisten am selben Platz

**Alt kurz antippen** oder die Wechseltaste neben dem Buch anklicken. Die Beschriftung der Taste nennt das Ziel. Kategorien mit Untermenüs reagieren auf den Mauszeiger. Die Schnellleiste zeigt die eigenen Plätze mit ihren Ziffern. Beide nutzen denselben Mittelpunkt. Zifferntasten funktionieren in beiden Ansichten. Der Eingabehandler wartet auf das Loslassen und verwirft den Wechsel bei Tastenkombinationen und Fokusverlust. `main.switch_key` definiert die Taste für Eingabe und Beschriftung gemeinsam.

![Schnellplätze in kompakter Darstellung](../screens/ui-compact.png)

## Popup-Leiste

**Bauen** öffnet den Baukatalog und **Terraformen** den Geländemodus. Über **Aktionen, Zauber, Bewohner und Natur** erscheint die Auswahl beim Überfahren mit der Maus. Die kurze Schließverzögerung erlaubt den Wechsel in die nächste Zeile. Nach einer Auswahl bleibt das Werkzeug für weitere Anwendungen aktiv. Das rote Holz zeigt die geöffnete Kategorie, die kleine goldene Spitze die Kategorie des ausgerüsteten Werkzeugs. Im geschlossenen Zustand steht der Werkzeugname über der Leiste. Ein Schloss verweist auf fehlende Freigaben, Mittel oder Voraussetzungen. Der Hinweis nennt den konkreten Grund. Ein Klick auf eine noch unbekannte Kraft zeigt ihre Bedingungen im Buch.

Eine türkise Raute markiert neue Werkzeuge und ihre übergeordneten Kategorien bis zur Auswahl oder für höchstens eine Minute. Unter **Aktionen → Seefahrt** erscheint nach dem ersten Bau die Navigation. „An Bord“ folgt dem Segler, sobald er da ist. **Bewohner → Untersuchen** führt von Personen und Patenbäumen zur jeweiligen Biografie, von Gebäuden zur Detailkarte und vom Schiff zur Seekarte. Bei Gegenständen erscheint ein Hinweis zur Verwendung. „Folgen“ richtet die Kamera auf eine angeklickte Person. „Patenschaft“ öffnet nach der ersten persönlichen Bindung das [Kernrecht](../game-design/kernrecht.md).

**Esc** oder der Rückpfeil geht eine Ebene zurück. Ein Klick in die Welt schließt das Popup und verbraucht diesen Klick. Beim Ablegen über der Leiste bleibt der Gegenstand am Ausgangsort. Bei vielen Einträgen blätterst du mit Pfeilen. Die Menüanimationen lassen sich in den Einstellungen abschalten.

[Grundansicht](../screens/ui-hud.png) · [Gelände](../screens/bar-terrain.png) · [Patenschaft](../screens/oath.png)

## Bedienung

Die Iconleiste oben links öffnet Atlas, Rat, Sturmwacht, Dorfleben, Kräfte, Baukatalog, Wegeditor, Flug und Pause. Hinweise zeigen Tasten und aktuelle Werte. Rechts stehen Titel, Tag, Einfluss und Vorräte. Darunter erscheinen Ziele und angeheftete Aufgaben. Leise Meldungen stehen ohne Tafel unten rechts. Erfolge erscheinen mittig, gleichzeitige Freischaltungen werden zusammengefasst. Die Hand öffnet kompakte Karten für Bewohner und Bauten.

Unten links stehen die Tasten des aktuellen Werkzeugs direkt auf der Landschaft. **K** zeigt die erste Holzlieferung. **B** öffnet den Baukatalog, **Q/E** drehen Gebäude, **P** schaltet die linke Wegleiste ein. **V** bindet die Lichtgestalt an den Cursor. [Anleitung zu Gelände und Natur](../game-design/wald-und-weide.md) · [Dorfhandwerk](../game-design/dorfhandwerk.md)

| Eingang | Funktion |
| --- | --- |
| Alt antippen | Zwischen Kategorien und Schnellplätzen wechseln. |
| Rechtsklick in der Welt | Werkzeug und offenen Entwurf ablegen. Ziehen dreht die Kamera. Bei getauschten Tasten folgt dies der Kamerataste. |
| V | [Lichtgestalt und Geländebedienung](../game-design/lebenswege.md) |
| Buch oder Tab | Kräfte nach den sechs Kategorien der Leiste. Eintrag wählen, Bedingungen und Kosten lesen und ausrüsten. |
| Ziffern 1 bis 0 im Buch | Die ausgewählte Kraft einem Platz zuordnen. Belegt sie bereits einen Platz, tauschen die beiden Plätze. Eine neue Kraft ersetzt die bisherige Belegung. Alle Kräfte bleiben im Buch verfügbar. |
| Ziffern 1 bis 0 auf der Insel | Zugewiesene Kraft verwenden. Eine gesperrte Kraft öffnet ihre Bedingungen. Die Standardbelegung lässt sich im Buch wiederherstellen. |
| Siegel oder I | Inselvolk mit Eigenarten, Erinnerung, Hunger, Kraft, Bindungen und persönlichen Beziehungen. Eine Person auswählen und ihr mit der Kamera folgen. |
| M oder Kompass | [Gezeitenatlas](../game-design/gezeitenatlas.md) mit Küstenwahl, Gebietszielen und Werkzeugen. Der Hinweis am Kompass zeigt den Stand der Besiedlung und den Baufortschritt am aktuellen Ziel. |
| L | [Dorfleben](../game-design/geruechtekueche.md) mit Chronik, Hauswahl, Küchenausbau und Tischruf. |
| R | [Inselrat](../game-design/inselrat.md) mit Anliegen, Traditionen und Festen. |
| Schiff oder J | Logbuch, Leuchtfeuer und Seekarte. Die Karte reagiert direkt auf Kursbefehle. |
| Esc | Schließt die aktuelle Ansicht oder öffnet die Pause. Der lokale Gastgeber simuliert während eines Besuchs weiter. |
| Einstellungen | Die Spielanzeige auf 85, 100 oder 118 Prozent stellen. Fünf oder zehn Plätze anzeigen. Menütöne und Welteffekte separat regeln. Hinweise, Ziele, Kontrast, Menüanimationen und Kamerabewegung getrennt einstellen. F2 blendet die Spielanzeige aus. |

Unter **R** lässt sich das Leitziel am oberen Rand anheften. Neben offenen Anliegen steht jeweils ein eigener Stift. Ein Klick auf den Stift in der Spielansicht löst die Verfolgung wieder. Neue Hinweise und Änderungen erscheinen vorübergehend. Abgeschlossene Anliegen erhalten ein Häkchen und verschwinden. Bei abgeschalteten Hinweisen für neue Ziele bleiben eigene Markierungen und dringende Warnungen der Sturmwacht sichtbar. Das Profil unterscheidet Insel-ID und Ratsrunde. Die Werkstatt hält ihre Markierungen separat im Arbeitsspeicher.

Die Einstellungen und Schnellplätze gelten für das lokale Profil. Die Einstellungen speichern in `user://settings.cfg`. Jede Einstellungsseite hat eine eigene Rücksetzfunktion. Das Ersetzen einer belegten Welt verlangt eine zusätzliche Bestätigung.

[Hauptmenü](../screens/ui-menu.png) · [Kompakte Leiste](../screens/ui-compact.png) · [Einstellungen](../screens/ui-settings.png) · [Inselvolk](../screens/ui-island.png) · [Sturmwacht](../screens/ui-chart.png)

![Kräfte mit Bauvorschau und Platzwahl](../screens/ui-powers.png)

## Weitere Ansichten bauen

Die gemeinsame Gestaltung liegt in `game/interface/`. `ui.gd` steuert Seiten, Profil und Benachrichtigungen. Neue Seiten können dieselben Methoden über die übergebene UI-Instanz verwenden. Das folgende Beispiel setzt die vorhandene Navigation zur Sturmwacht in eine kleine Tafel.

```gdscript
var frame = ui.panel(parent, 14, "oak")
var column = ui.stack(frame, false, 8)
ui.heading(column, ui.t("watch"), 24)
ui.row_button(column, "watch:guide", ui.t("ui.watch"), ui.show_page.bind("watch"))
```

| Quelle | Wiederverwendbare Teile |
| --- | --- |
| `skin.gd` | Theme, Schriften, Rahmen, Schilder, Beschriftungen, Balken, Schaltflächen, Zeilen und Kacheln. `tile` verbindet ein Symbol mit einer Beschriftung und einem Befehl. |
| `tile.gd` | Horizontale und vertikale Kacheln mit Fokus, Mausreaktion, Auswahl und Sperrsymbol. `set_locked` ist ein sichtbarer Hinweis. Die Simulation prüft die tatsächliche Berechtigung. |
| `timber.gd`, `wood/` | Zehn vorberechnete Holzflächen. Godots StyleBoxTexture teilt sie in neun Bereiche. Die Ecken bleiben erhalten. Kanten und Flächen kacheln mit Anpassung. Der Cache teilt Ressourcen nach Stil, Innenabstand und Kontrast. |
| `art/`, `emblem.gd` | 31 eigene SVG-Symbole sowie gezeichnetes Siegel, Statuszeichen und Linien. Für neue Aktions-IDs einen Eintrag in ART oder STROKES ergänzen. |
| `portrait.gd`, `engraving.gd` | Eigenes SubViewport mit Modell aus der Spielbibliothek, Licht und Kompassgravur. Bei reduzierter Bewegung wird das Modell einmalig gerendert. |
| `works.gd` | Kontextregler, Höhengitter, Auswahl und Bearbeitung von Wegen sowie Abbruch eines Entwurfs. |
| `action_bar.gd` | Liest den Kategoriebaum, filtert leere Zweige, baut die jeweilige Seite und verwaltet Eingabeflächen, Markierungen und Übergänge. |
| `atlas.gd`, `chart.gd` | Sechste Buchseite mit demselben Höhenfeld wie die Seekarte. Die Karte wählt Gebiete im Atlas und setzt Kurse im Logbuch. |
| `village_page.gd` | Dorfleben mit eigenen Küchenregeln. Die Chronik behält beim Aktualisieren die Scrollposition. Siegel führen direkt zur Biografie. Der Tischruf verwendet die bestehende Werkzeugauswahl. |
| `hud.gd`, `ledger.gd`, `logbook.gd` im Spielordner | Spielanzeige und Buchseiten. Die ersten beiden Dateien liegen unter `interface/`. Die Seekarte bleibt eine eigenständige Eingabefläche. |

Die Oberfläche verwendet installierte Systemschriften über Godots SystemFont. Unter Windows sind Georgia und Segoe UI die erste Wahl. Es werden keine Schriftdateien verteilt. Deutsche und englische Texte stehen in `game/data/words.json`. Die gezeichneten Quellen stammen aus dem Projekt. Die Holzflächen lassen sich aus dem Projektstamm mit `_engine\Godot_v4.7.2-stable_win64_console.exe --headless --path game --script F:/Godish/tools/timber.gd` neu erzeugen. Danach Godot importieren. Bei einem anderen Projektpfad den absoluten Skriptpfad anpassen.

## Inhaltspakete erweitern

Das Paket meldet Gruppen in `groups` an. Schlüssel tragen den Paketnamen als Präfix. Eine Gruppe ohne `parent` ist eine Hauptkategorie. Eltern zuerst deklarieren oder als Abhängigkeit laden. Ein Eintrag in `actions` verweist mit `group` auf genau eine Gruppe. So bindet die Sturmwacht ihre Unterkategorie ein.

```json
"groups": {
  "watch:sea": { "glyph": "watch:guide", "parent": "core:acts" }
}
```

| Feld am Werkzeug | Verhalten |
| --- | --- |
| `group`, optional `glyph` | Elternkategorie und gemeinsames Symbol. Ohne Symbol greift die Aktions-ID. Das Buch ordnet nach der obersten Kategorie. |
| `need` | Mindestwerte für Respekt, Angst, Glaube, fertige Gebäude, Heimkehrten, Patenschaft, gelernte Traditionen oder zugestellte Briefe. Die Prüfung in `belief.gd` gilt für alle Zugänge. |
| `preview`, `quick` | Vor Entdeckung im Popup sichtbar beziehungsweise Teil der Standardbelegung. Gespeicherte persönliche Plätze haben Vorrang. |
| `context` | `resident` und `inspect` betreffen Weltziele. `plot` prüft die Patenschaft, `unique` den bestehenden Turm, `course` die Navigation und `ship` den Segler. |
| `type`, `effects` | Lokale Ansichten laufen über `view`. Weltänderungen prüft der Gastgeber anhand von Aktion, Recht, Ziel, Kosten und Freischaltung. Die Anzeige erhält Rechte mit dem Weltzustand. |

Gruppen und Werkzeuge benötigen deutsche und englische Namen in `data/words.json`. Werkzeuge brauchen zusätzlich `.tip`. Neue Kombinationen bekannter Effekte können die Daten nutzen. Ein neuer Effekttyp braucht eine Prüfung in `catalog.gd`, die Ausführung und einen Test. Die Werkstatt zeigt den Gruppenpfad zur ausgewählten Aktion. Der Profilabgleich beim Besuch umfasst die Gruppen. Ältere Werkzeugentwürfe behalten beim Einlesen die neuen Gruppenzuordnungen.

## Prüfung und Grenzen

Die frühere Vorratsleiste begann rechts nahe der Fensterkante und wuchs nach außen. Der Rahmen ist nun rechts verankert und wächst nach links. Das Fenster erweitert bei abweichenden Seitenverhältnissen die nutzbare Fläche. Der Maßstab der Spielanzeige bleibt von den Menüs unabhängig.

- `tools/check.ps1` prüft Spielablauf, Simulation, Neustart und lokalen Besuch. Die Szenenprüfungen umfassen die Grenzen der Schaltflächen, Schnellplatztausch, Sprachwechsel, Kameraverfolgung, Testwelt und Mausklicks auf Logbuch und Karte. Hinzu kommen dynamische Freischaltungen bei offenem Popup, auslaufende Markierungen, die Vorschau, 20 zusätzliche Testwerkzeuge, Abbruch beim Ablegen über der Leiste und die Patenschaft per Maus. Die rechte Leiste wurde in zwölf Kombinationen aus Sprache, Größe und Platzanzahl geprüft.
- Der Grafiklauf über `GODISH.cmd --resolution 1920x1080 --disable-vsync --quit-after 1500 -- capture ui` schreibt sieben UI-Ansichten in `docs/screens/`. Die zusätzlichen Aufnahmen bei 1280 × 720, 1280 × 960, 1600 × 720 und 1920 × 1080 liegen lokal in `.run`. Am rechten Rand blieben bei Standardgröße rund 17 bis 25 Pixel frei. Die vier Bildpuffer wurden visuell kontrolliert. `capture council` erneuert den Rat, `capture watch` zusätzlich die Aufnahmen der Seefahrt und `capture full` die gesamte Serie.
- Die Kamerafahrt vom 14.12.2026 über 300 Bilder auf See erreichte bei 1920 × 1080 mit RTX 3060 Laptop und Vulkan Forward+ im Mittel 137,65 FPS. Die mittlere Bildzeit lag bei 7,26 ms, das 95. Perzentil bei 8,89 ms und das Maximum bei 9,72 ms. Das ist eine kurze Messung im Spiel mit sichtbarem HUD. Offene Modellvorschauen und der Bildexport waren außerhalb des Messintervalls.
- Noch offen sind vollständige Controllerbedienung, ein unabhängiger Lesbarkeitstest, alternative Systemschriften und zusätzliche Sprachen. Die Oberfläche bleibt auf Maus und Tastatur ausgelegt. Zahlenfelder und Auswahllisten nutzen weiterhin die Godot-Eingabelogik.
