# Der Inselrat

Spielbarer Stand vom 14.12.2026 · [Start und Nutzungsbedingungen](../../README.md) · [Die Sturmwacht](../production/sturmwacht.md)

![Inselrat im Spiel](../screens/council.png)

## Die erste Entscheidung

**R** öffnet den Rat, auch vor dem ersten Gebäude. Lege Eydis einen Apfel hin und warte, bis sie ihn isst. Mit dem ersten Siegel kannst du Zimmerleute lernen und die erste Hütte schneller bauen. Alternativ kannst du sparen, ein Sonnenauge ins Zentrum bringen und früher den Morgengesang wählen.

Links stehen jeweils drei Anliegen. Jedes bringt genau ein Siegel. Nach zwei erfüllten Anliegen kannst du die nächste Runde beginnen. Wer das dritte auslässt, verliert nur dessen noch offenen Fortschritt. Bereits verdiente Siegel bleiben erhalten. Die Runde wechselt ausschließlich durch deine Entscheidung und hat kein Zeitlimit.

Rechts sind die drei Entwicklungswege zu sehen. Wähle eine Kachel, um Effekt, Kosten und fehlende Voraussetzungen zu prüfen. Das Schloss kennzeichnet eine offene Bedingung, die rote Fläche die Auswahl und der Haken die aktive Tradition. Pro Weg wirkt eine Tradition. Die nächste Stufe erfordert die vorherige. Lernen aktiviert die neue Stufe. Der Wechsel zwischen bekannten Traditionen ist kostenlos. Auf See bleibt die Wahl bis zur Rückkehr oder zum Abbruch fest.

## Freischaltungen

| Weg | Tradition | Siegel | Zusätzliche Bedingung | Wirkung |
| --- | --- | ---: | --- | --- |
| Dorf | Zimmerleute | 1 | – | 25 % mehr Baufortschritt je Arbeitsschritt. Ein Haus braucht 13 statt 16 Schritte. |
| Dorf | Feuerstelle | 3 | Zwei fertige Bauten | 35 % schnellere Erholung im Schlaf. |
| Dorf | Lange Tafel | 5 | Zwei Briefe | Jede produzierende Mühle senkt zusätzlich den Hunger der hungrigsten Person um 24 Punkte, sobald er 65 erreicht. |
| Glaube | Morgengesang | 2 | Ein Sonnenauge | Ein persönliches Gebet liefert eine zusätzliche Essenz. |
| Glaube | Runenkreis | 3 | Zwei Sonnenaugen | 25 % mehr Radius bei allen Wundern. Auch das Donnerwort erreicht mehr Zeugen. |
| Glaube | Widerhall | 5 | Drei Briefe | Jedes dritte erfolgreiche Wunder mit Widerhall gibt die Hälfte der Kosten zurück. Jede Gottheit zählt getrennt. |
| Seefahrt | Lampenöl | 2 | Ein fertiger Bau | 18 % weniger Verbrauch unter Segeln. Die erste Füllung reicht für rund 29,3 statt 24 Sekunden. |
| Seefahrt | Lotsengilde | 3 | Eine Heimkehr | Nach einer Rettung nimmt der Segler Kurs auf das nächste Floß oder den Ankerplatz. Du kannst weiterhin umsteuern. |
| Seefahrt | Stille See | 6 | Drei Heimkehrten | Ohne Blitz bekommt die zuletzt steuernde Gottheit bei Ankunft sechs Essenz pro geretteter Person bis zur Obergrenze. |

## Nach der letzten Tradition

Auf drei einführende Runden folgen sechs wiederkehrende Kombinationen. Die zehn Arten von Anliegen erfordern unter anderem verteilte Wunder, unterschiedliche Baupläne, verschiedene Zeugen oder eine Heimkehr ohne Blitz beziehungsweise ohne neues Holz. Ein durch Geschenke entstandenes Dankesereignis zählt einmal je Person und Runde. Dasselbe gilt für die einzelnen Zeugen von Hilfe oder Furcht. Für ein Ritual müssen die Mittelpunkte der gewerteten Wunder jeweils mindestens fünf Meter voneinander entfernt sein.

Nach dem Lernen aller neun Traditionen lassen sich drei weitere Siegel für ein Fest einsetzen. Es wirkt einen Inseltag, standardmäßig 360 Sekunden Spielzeit. Feste lassen sich nicht stapeln. Währenddessen kannst du weiter Anliegen erfüllen.

- Beim **Erntefest** sinkt der Hunger aller um 35. Gebäude kosten 20 % weniger Holz, auf ganze Bündel gerundet.
- Beim **Lichterfest** erhalten alle 30 Kraft und verlieren 25 Hunger. Persönliche Gebete bringen eine zusätzliche Essenz.
- Zur **Flutwende** entfällt die Geschwindigkeitsstrafe des Sturms. Brennstoff und Untiefen bleiben wichtig.

Im Koop tragen beide Spieler bei. Der Gastgeber gibt Siegel aus, wechselt Traditionen und schließt Runden ab. Die Testkopie im Solospiel bleibt separat. Ein Spielstand im Format 3 enthält Siegel, erfüllte Anliegen, gelernte und aktive Traditionen, Wunderzähler und Festdauer. Vorhandene Inseln aus Format 1 und 2 starten mit der ersten Ratsrunde. Erreichte Meilensteine bleiben gültig.

## Wie die Balance geprüft wurde

Die Preise ergeben zusammen 30 Siegel. Im ersten Entwurf hätten alle drei Einstiegstraditionen zusammen drei Siegel gekostet. Nach dem Test kosten sie eins, zwei und zwei. Der Morgengesang setzt zusätzlich ein Sonnenauge voraus. Zwei spätere Stufen sind je ein Siegel günstiger geworden. Dadurch bleibt die Gesamtsumme gleich.

`game/tests/council.gd` verwendet zwei getrennte Versuche. Ein automatisierter Einstieg auf den Inseln 1, 73, 9103 und 9999999 brauchte für Geschenk, manuelle Holzeinlagerung und Langhütte 14,3 bis 15,3 simulierte Sekunden. Das Skript kann Gegenstände ohne Mauswege verschieben. Eine weitere Simulation über eine Stunde ohne Eingriffe lieferte null Siegel.

Im zweiten Versuch errechnet das Spiel seine Belohnungen aus vorgegebenen, unterschiedlichen Nachweisen. Die späteren Weltvoraussetzungen werden hierfür gezielt gesetzt. In diesem Versuch lernt der Test zuerst günstige Stufen, bei gleichem Rang in der Reihenfolge Dorf, Glaube, Seefahrt.

| Erfüllte Anliegen je Runde | Runde mit neuer Tradition, einschließlich Mehrfachkauf | Alle neun finanzierbar |
| --- | --- | --- |
| Zwei | 1, 2, 3, 4, 6, 7, 10, 12, 15 | Runde 15 |
| Drei | 1, 1, 2, 3, 4, 5, 7, 8, 10 | Runde 10 |

Das misst die Siegelverteilung. Die tatsächliche Dauer, Spielermotivation und Stärke der einzelnen Wege müssen Menschen im Spiel bewerten. Der Rat hat derzeit neun dauerhafte Freischaltungen und wiederkehrende Feste. Die folgenden Erweiterungen sind Vorschläge.

## Nächste Spielmechaniken und Testziele

1. **Nach dem ersten Brief** könnte die Schneckenpost eine Entscheidung zwischen Saatgut und einem Küstenplan anbieten. Saatgut eröffnet einen Obstgarten mit Standortwahl. Der Plan zeigt natürliche Ankerplätze, an denen ein Handelspartner anlegen kann. Beide Angebote kehren wieder, damit eine frühe Entscheidung den anderen Weg offenlässt.
2. **Nach der zweiten Heimkehr** könnten Nachbarinseln Tauschangebote machen. Eine Lieferung bindet den einzigen Segler. Im Notfall darf er umkehren. Die Ware kommt zurück, der Handelsgewinn entfällt. Das gibt der Wahl des Abfahrtszeitpunkts Gewicht.
3. **Nach drei Briefen und drei Heimkehrten** könnte ein gemeinsamer Hafen in Etappen entstehen. Eine Werft schafft Platz für ein zweites Schiff, ein Archiv speichert eine alternative Landschaftsplanung. Beide Etappen sollen neue Handlungen eröffnen und das Sammeln weiterer Prozentboni begrenzen.
4. **Langzeitprobe** mit hilfsbereitem, furchtorientiertem und gemischtem Spielstil. Zielwerte für die nächste Abstimmung sind eine erste bewusste Wahl innerhalb von fünf Minuten und danach eine neue Wahl oder ein sichtbarer Teilerfolg innerhalb von zehn Minuten aktiver Spielzeit. Bei langen Lücken zuerst die Ziele und ihre Verständlichkeit prüfen. Wenn eine Tradition bei fast allen Testpersonen dauerhaft aktiv bleibt, die Alternativen im gleichen Spielabschnitt gegeneinander messen. Die Zielwerte sind noch nicht durch Spieltests mit Menschen belegt.

## Technik und Nachweis

`game/data/council.json` enthält Reihenfolge, Kosten, Schwellen und Anliegen. `game/council.gd` prüft die Daten, verarbeitet Ereignisse und gleicht verdiente, ausgegebene und übrige Siegel ab. `game/interface/council_page.gd` verwendet die Holzrahmen und Kacheln der gemeinsamen Oberfläche. Die Paketprüfung für den lokalen Besuch bezieht die Ratsregeln ein.

Der automatisierte Lauf über `tools/check.ps1` prüft auch den Rat, die Übernahme älterer Spielstände, Rechte und Neustart. Der Grafiklauf mit `GODISH.cmd --resolution 1920x1080 --disable-vsync --quit-after 1500 -- capture` schreibt das Bild dieser Seite. Im letzten Schwenk über 300 Bilder auf See ergaben sich bei 1920 × 1080 mit RTX 3060 Laptop und Vulkan Forward+ im Mittel 140,79 FPS, 7,10 ms pro Bild und 8,84 ms beim 95. Perzentil. Die Messung gilt für die Rückfahrt mit eingeblendetem HUD.
