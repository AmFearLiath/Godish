# GODISH · Die Sturmwacht

Spielbarer Stand vom 14.12.2026 · Code und Quellen in `f0fa56f` · [Grundspiel und Installation](spielstand.md) · [Verbindliche Art Bible](../game-design/art-bible.md)

![Anfahrt zum Notfloß](../screens/watch-rescue.png)

## Der erste Einsatz

Starte **GODISH.cmd** und öffne eine Insel. Baue eine Langhütte. Sobald die Bewohner ein Gebäude vollendet haben, öffne **J** und wähle **Leuchtfeuer bauen**. Der Turm kostet neun Holz. Ziehe gesammeltes Holz mit der Hand zum Mittelkreis, wenn der Vorrat zu klein ist. Wähle eine ebene, zugängliche Stelle am Rand der Hauptinsel. Auf Insel 73 eignet sich der Boden südlich des Ritualplatzes, etwa auf halbem Weg zum Strand. Das Dorf baut den Turm selbst.

1. Wähle nach der Fertigstellung unter **J** den Eintrag **In See stechen**. Kamera und Werkzeug wechseln zum Segler.
2. Öffne **J** und klicke auf ein rotes Signal. Alternativ wähle die Schaltfläche für das nächste Signal. Jeder neue Kurs ersetzt den vorigen. Mit dem Lotsenwerkzeug kannst du auch direkt ins tiefe Wasser klicken.
3. **H** bringt dich zurück zum Schiff und aktiviert das Lotsenwerkzeug. Über die Bewegungstasten löst du die Verfolgung. Durch Drehen und Zoomen kannst du den Bug im Blick behalten.
4. Bei Annäherung nimmt der Segler Schiffbrüchige automatisch auf. Wenn alle an Bord sind, steuere den goldenen Ankerplatz an. **J** zeigt nach der Heimkehr den Bericht. **Pos1** bringt die Kamera zurück ins Dorf.

Die Karte pausiert im Solospiel. Während eines lokalen Besuchs läuft die Welt weiter. **F5** speichert auch mitten auf See. Im Solospiel startet **F3 → Sturmwacht testen** eine vorbereitete Fahrt auf Insel 73. Dabei wird die aktuelle Werkstattkopie durch ein neues Testszenario ersetzt. Die reguläre Insel bleibt beim Verlassen der Werkstatt erhalten.

![Logbuch und Seekarte](../screens/watch-chart.png)

## Drei Fahrten

| Reise | Voraussetzungen bei fertigem Turm | Rettungen | Lohn und bleibende Wirkung |
| --- | --- | --- | --- |
| Nebelbank | Ein fertiger Bau schaltet den Turm frei | 1 | 8 Holz. Bewohner liefern zwei Holz pro Gang zum Ritualplatz. |
| Vor dem Riff | Erste Heimkehr, zwei Bauten und ein Sonnenauge | 2 | 12 Holz. Die Takelage erhöht die Fahrtgeschwindigkeit um 25 Prozent. |
| Schwarze See | Zweite Heimkehr, drei Bauten, alle drei Sonnenaugen und ein zugestellter Brief der Schneckenpost | 3 | 16 Holz. Hafenruhe wird im Logbuch zwischen den Fahrten verfügbar. |

Der Turm zählt als Bau. Die dritte Fahrt lässt sich mit wechselnden Signalpositionen wiederholen. Die beste Zeit bleibt im Spielstand. Die Zeit läuft auch beim Warten in der offenen Welt. Abbruch über **J → Fahrt abbrechen** behält frühere Erfolge. Die laufende Fahrt bringt dann keinen Lohn, eingesetzte Mittel bleiben verbraucht.

**Hafenruhe** kostet zehn Essenz. Personen im Umkreis von 5,5 Metern erhalten bis zu 36 Energie, verlieren persönliche Furcht und beenden eine Flucht. Gibt es keine geeignete Person, bleibt die Essenz erhalten.

## Eine Entscheidung mit Zeugen

Die Person auf Wache wechselt nach jeder Heimkehr. Sie geht zum Turm und hält nach dem Schiff Ausschau. Essen, Schlaf, Bauarbeit und Gebet behalten Vorrang. Das Logbuch nennt den Namen und die aktuelle Tätigkeit. Damit kann ein Blitz andere Folgen haben, wenn die Wache gerade unterwegs ist.

Das Feuer hält anfangs 24 Sekunden unter Segeln. Unterhalb von rund zwei Dritteln des Startvorrats kannst du drei Holz aus dem gemeinsamen Lager oder sieben eigene Essenz für einen Blitz einsetzen. Personen im Umkreis von sechs Metern können sich dabei erschrecken. Die persönliche Erinnerungssperre gilt auch hier. Bei der Heimkehr können Zeugen am Turm und im Dorf Respekt für die zuletzt steuernde Gottheit gewinnen. Bei erloschenem Feuer wartet das Schiff auf seinem Kurs.

![Turm bei Dämmerung](../screens/watch-beacon.png)

## Umsetzung

- `data/watch.json` enthält das dritte Inhaltspaket. Kosten, Freischaltungen, Wind, Schiffsgeschwindigkeit und Brenndauer sind Daten. Die Werkstatt erlaubt die Bearbeitung der Aktionsparameter. Fahrtregeln erfordern derzeit eine Änderung der Paketdatei. Deutsch und Englisch liegen in `data/words.json`.
- `watch.gd` verwendet ein eigenes A*-Gitter mit 55 × 55 Punkten. Der Pilot prüft Wassertiefe und Abstand zu Untiefen und berechnet bei geänderter Höhenkarte die Route neu. Eine Landbrücke kann einen Umweg erzwingen. Bei blockiertem Kurs den Meeresgrund senken und neu lotsen. Die Seekarte in `chart.gd` und `chart.gdshader` zeigt das aktuelle Höhenfeld, den Kurs und die Positionen. Der Sicherheitsabstand kann auch optisch freie Ufer sperren.
- `tools/kiln.py` erzeugt Mauerwerk und Bronzegalerie, Plankenrumpf, Takelage, gestreiftes Segel mit Augensiegel sowie das Floß mit Signallaterne. `seascape.gd` steuert Winken, Passagiere, Rollen und Stampfen, Laternen, Licht und Regen. Die Wellenbewegung entspricht der Grundbewegung des Wassershaders. `fire.gdshader` erzeugt die Flammen. `tools/score.py` synthetisiert Wind und Horn. Regenpartikel folgen dem hohen Grafikprofil.
- Das Speicherformat 2 enthält Besatzung, Kurs, Brennstoff, Fahrtfortschritt und Bestzeit. Alte Welten mit passendem Paketstand lassen sich aus Format 1 übernehmen. Beim nächsten Speichern greift die normale rotierende Sicherung. Frühere Werkstattentwürfe mit anderer Paketliste werden abgelehnt.
- Der lokale Host prüft die Befehle. Das Recht **Schiff und Leuchtfeuer** erlaubt das Starten, Steuern, Nachlegen und Blitzschlagen. Bauen und Wunder haben eigene Rechte. Nur der Host darf eine Fahrt abbrechen. Beide Spieler sehen dieselbe Fahrt. Der letzte gültige Kurs gilt.

[Segler am Ankerplatz](../screens/watch-ship.png) · [Rückfahrt mit Spieloberfläche](../screens/watch-return.png)

## Geprüft

`.\tools\check.ps1` meldete **GODISH OK**. Die Godot-Sandbox meldet beim Start weiterhin einen Fehler beim Lesen des Windows-Stammzertifikatspeichers. Die Tests nutzen lokale Dateien und Loopback.

- 55 erfolgreiche Prüfungen der Grundlogik einschließlich 36.000 Simulationsschritten, dazu Neustart mit geladenem Spielstand.
- 62 erfolgreiche Prüfungen der Seefahrt im lokalen Lauf, davon eine mit der gesicherten alten Testdatei aus `.run`. Ohne diese Datei prüft der Test die Migration zusätzlich über einen im Test erstellten Altstand. Alle drei Fahrten, Reisebedingungen, Gastrechte, Stranden, Wiederfreikommen, Brennstoff, Wache, Wiedereinstieg, Bonus und Wunder wurden geprüft. Für die Folgefahrten setzt der Test die Bau-, Relikt- und Postzähler gezielt. Die dritte Route konnte auf sieben Seeds erzeugt werden.
- 22 erfolgreiche Prüfungen im Szenendurchlauf einschließlich Mausklick auf der Karte, Heimkehr, englischer Berichtsgröße und Trennung der Testwelt. Zwei ENet-Prozesse prüften gesperrten Zugriff, Freigabe, gemeinsamen Kurs, erneuten Beitritt und Rechteverlust.
- Grafiklauf mit Godot 4.7.2 stable, Forward+ Vulkan, RTX 3060 Laptop, i7-12700H, 2× MSAA, Schatten und SSAO. `GODISH.cmd --resolution 1920x1080 --disable-vsync --quit-after 1500 -- capture watch` schreibt die fünf Aufnahmen dieses Berichts. Mit `capture full` werden auch die bisherigen Referenzbilder erneuert.
- Beim letzten Schwenk auf der Heimfahrt der ersten Reise auf Insel 73 wurden vor und nach 300 Frames 1920 × 1080 Pixel geprüft. **138,79 FPS**, Mittel 7,21 ms, 95. Perzentil 8,47 ms, Maximum 9,65 ms. Am Ende 213 Zeichenaufrufe und 316,23 MiB vom Renderer gemeldeter Grafikspeicher. Stichproben im Grafiklauf ergaben bis zu 898 MiB Prozessarbeitsspeicher, 7,5 Prozent CPU über alle logischen Prozessoren und 98 Prozent GPU insgesamt. Die Messung erfasst eine kurze Kamerafahrt ohne Import und Bildexport. Sie ist keine Garantie für andere Hardware oder Spielsituationen.

## Grenzen und nächste Schritte

Schiff und Treibgut verwenden eine vereinfachte Wellenbewegung. Die Flöße bleiben an festen Kartenpositionen. Die Geretteten erscheinen als Passagiere und im Fahrtbericht, die Dorfbevölkerung bleibt bei sechs Personen. Schiffsbesatzung, schmale Durchfahrten und individuelle Animationen beim Übersetzen verdienen eine eigene Überarbeitung. Als Nächstes sollen Spieltests mit Menschen zeigen, wie gut sich die Seekarte entdecken lässt und wie oft Holz oder Blitz gewählt wird. Ein kompletter Koop-Langzeittest und ein unabhängiger Hörtest stehen aus.

Der Stand liegt lokal auf `main`. Die automatische Freigabeprüfung hat den früheren GitHub-Push abgelehnt, weil das externe Ziel nicht als vertrauenswürdig bestätigt war. Die lokalen Commits bleiben erhalten. Es gab keinen erneuten Übertragungsversuch.
