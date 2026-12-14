# GODISH · Oberfläche und Bauteile

Stand 14.12.2026 · [Start](../../README.md) · [Küstenstil](../game-design/art-bible.md)

![Spielansicht mit Schnellleiste und Vorräten](../screens/ui-hud.png)

## Bedienung

Die linke Tafel trägt das Augensiegel und zeigt Glaube, Respekt und Angst. Rechts stehen Holz und Essenz. Das Segelschiff öffnet die Sturmwacht. Die kleine Tafel darunter nennt Insel und Tag. Bei einer Fahrt zeigt die Schiffstaste die Zahl der Geretteten und die verbleibende Brennzeit. Der Zeiger über einem Symbol erklärt dessen Bedeutung. Mit der Hand über einer Baustelle lässt sich der Fortschritt ablesen.

| Eingang | Funktion |
| --- | --- |
| Buch oder Tab | Kräfte nach Hand und Gelände, Bauen, Wundern und Seefahrt. Eintrag wählen, Bedingungen und Kosten lesen und ausrüsten. |
| Ziffern 1 bis 0 im Buch | Die ausgewählte Kraft einem Platz zuordnen. Belegt sie bereits einen Platz, tauschen die beiden Plätze. Eine neue Kraft ersetzt die bisherige Belegung. Alle Kräfte bleiben im Buch verfügbar. |
| Ziffern 1 bis 0 auf der Insel | Zugewiesene Kraft verwenden. Eine gesperrte Kraft öffnet ihre Bedingungen. Die Standardbelegung lässt sich im Buch wiederherstellen. |
| Siegel oder I | Inselvolk mit Dorfstand, Erinnerung, Hunger, Kraft und Bindungen. Eine Person auswählen und ihr mit der Kamera folgen. |
| R | [Inselrat](../game-design/inselrat.md) mit Anliegen, Traditionen und Festen. |
| Schiff oder J | Logbuch, Leuchtfeuer und Seekarte. Die Karte reagiert direkt auf Kursbefehle. |
| Esc | Schließt die aktuelle Ansicht oder öffnet die Pause. Der lokale Gastgeber simuliert während eines Besuchs weiter. |
| Einstellungen | Die Spielanzeige auf 85, 100 oder 118 Prozent stellen. Fünf oder zehn Plätze anzeigen. Hinweise, Ziele, Kontrast, Menüanimationen und Kamerabewegung getrennt einstellen. F2 blendet die Spielanzeige aus. |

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
| `art/`, `emblem.gd` | 17 eigene SVG-Symbole sowie gezeichnetes Siegel, Statuszeichen und Linien. Für neue Aktions-IDs einen Eintrag in ART oder STROKES ergänzen. |
| `portrait.gd`, `engraving.gd` | Eigenes SubViewport mit Modell aus der Spielbibliothek, Licht und Kompassgravur. Bei reduzierter Bewegung wird das Modell einmalig gerendert. |
| `hud.gd`, `ledger.gd`, `logbook.gd` im Spielordner | Spielanzeige und Buchseiten. Die ersten beiden Dateien liegen unter `interface/`. Die Seekarte bleibt eine eigenständige Eingabefläche. |

Die Oberfläche verwendet installierte Systemschriften über Godots SystemFont. Unter Windows sind Georgia und Segoe UI die erste Wahl. Es werden keine Schriftdateien verteilt. Deutsche und englische Texte stehen in `game/data/words.json`. Die gezeichneten Quellen stammen aus dem Projekt. Die Holzflächen lassen sich aus dem Projektstamm mit `_engine\Godot_v4.7.2-stable_win64_console.exe --headless --path game --script F:/Godish/tools/timber.gd` neu erzeugen. Danach Godot importieren. Bei einem anderen Projektpfad den absoluten Skriptpfad anpassen.

## Prüfung und Grenzen

Die frühere Vorratsleiste begann rechts nahe der Fensterkante und wuchs nach außen. Der Rahmen ist nun rechts verankert und wächst nach links. Das Fenster erweitert bei abweichenden Seitenverhältnissen die nutzbare Fläche. Der Maßstab der Spielanzeige bleibt von den Menüs unabhängig.

- `tools/check.ps1` prüft Spielablauf, Simulation, Neustart und lokalen Besuch. In 31 Szenenprüfungen sind die Grenzen der Schaltflächen, Schnellplatztausch, Sprachwechsel, Kameraverfolgung, Testwelt und Mausklicks auf Logbuch sowie Karte enthalten. Die rechte Leiste wurde in zwölf Kombinationen aus Sprache, Größe und Platzanzahl geprüft.
- Der Grafiklauf über `GODISH.cmd --resolution 1920x1080 --disable-vsync --quit-after 1500 -- capture ui` schreibt sieben UI-Ansichten in `docs/screens/`. Die zusätzlichen Aufnahmen bei 1280 × 720, 1280 × 960, 1600 × 720 und 1920 × 1080 liegen lokal in `.run`. Am rechten Rand blieben bei Standardgröße rund 17 bis 25 Pixel frei. Die vier Bildpuffer wurden visuell kontrolliert. `capture watch` erneuert zusätzlich die Aufnahmen der Seefahrt und `capture full` die gesamte Serie.
- Die letzte Kamerafahrt über 300 Bilder auf See erreichte bei 1920 × 1080 mit RTX 3060 Laptop und Vulkan Forward+ im Mittel 140,19 FPS. Die mittlere Bildzeit lag bei 7,13 ms, das 95. Perzentil bei 8,50 ms und das Maximum bei 9,41 ms. Das ist eine kurze Messung im Spiel mit sichtbarem HUD. Offene Modellvorschauen und der Bildexport waren außerhalb des Messintervalls.
- Noch offen sind vollständige Controllerbedienung, ein unabhängiger Lesbarkeitstest, alternative Systemschriften und zusätzliche Sprachen. Die Oberfläche bleibt auf Maus und Tastatur ausgelegt. Zahlenfelder und Auswahllisten nutzen weiterhin die Godot-Eingabelogik.
