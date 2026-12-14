# GODISH · Spielstand und Prüfbericht

**14.12.2026** · [Das Kernrecht](../game-design/kernrecht.md) bringt persönliche Patenschaften, wandelbare Obstbäume und Spielstandformat 4. Die [Popup-Leiste](../technical/oberflaeche.md) ordnet Werkzeuge nach den fünf Hauptkategorien. Die unten aufgeführten Messungen des Grundstands bleiben als Vergleich erhalten.

### Abnahme von Popup-Leiste und Kernrecht

Der [getestete Spielcode 081031b](https://github.com/AmFearLiath/Godish/commit/081031b) basiert auf `34943e1` auf `main` im [Testrepository](https://github.com/AmFearLiath/Godish). Vier neue, selbst gezeichnete Symbole kennzeichnen Bewohner, Folgen, Patenschaft und Pflanzung. Die Kacheln verwenden die bestehenden Holzflächen. Ein Wechsel der Auswahl blendet das neue Fach in 140 ms ein und hebt es in 160 ms an. Das Schließen dauert 100 ms. Die drei Baumvarianten entstehen aus demselben verzweigten Stamm mit gefalteten Blättern, variierter Belaubung und gegebenenfalls Früchten. Das Wachstum, die Windbewegung, der Weg zum markierten Ort und die Pflanzgeste sind im Spiel sichtbar.

[Erste Ernte](../screens/oath.png) · [Bauauswahl](../screens/bar-build.png) · [Kräftebuch](../screens/ui-powers.png) · [Kompaktansicht](../screens/ui-compact.png)

| Prüfung am 14.12.2026 | Ergebnis |
| --- | --- |
| `tools/check.ps1` | 57 Logikprüfungen, 62 zur Sturmwacht, 84 zum Rat und 79 zum Kernrecht. 61 Prüfungen im Szenenlauf. Neustart sowie lokaler Gastgeber und Gast bestanden. |
| Spielstände | Alte Welten aus den Formaten 1 bis 3 eingelesen. Im neuen Format bleiben die Patenschaft, der Ort und die bisherige Ernte erhalten. Ein ungültiger Standort wird abgelehnt. |
| Lokaler Besuch | Rechte werden im Gastfenster aktualisiert. Der Gast konnte nach Erlaubnis pflanzen. Der Baum blieb beim Wiederbeitritt erhalten und der Gast begann wieder ohne Änderungsrechte. |
| Grafik | 64 erfolgreiche Prüfungen mit `GODISH.cmd --resolution 1920x1080 --disable-vsync --quit-after 1500 -- capture`. Popup und rechte Tafel bei 1280 × 720, 1280 × 960, 1600 × 720 und 1920 × 1080 im Bild. |
| Kamerafahrt | 300 Bilder mit sichtbarem HUD bei 1920 × 1080 und Vulkan Forward+ auf der RTX 3060 Laptop. 137,65 FPS im Mittel, 7,26 ms je Bild, 8,89 ms beim 95. Perzentil, maximal 9,72 ms. Am Ende 330 Zeichenaufrufe und rund 297 MiB gemeldeter Grafikspeicher. |

Die Kamerafahrt misst die Rückkehr auf See. Es fehlt eine Langzeitmessung mit sechs Bäumen, vielen Gebäuden und zwei aktiven Spielern. Die Erfahrung mit der Erntefolge und die Spielzeit bis zur letzten Freischaltung brauchen Spieltests mit Menschen. Der nächste Entwurf verbindet die erste Postlieferung mit Veredelung. Dieser Teil ist noch offen.

### Frühere Entwicklungsstände

**14.12.2026** · [Der Inselrat](../game-design/inselrat.md) ergänzt Anliegen, neun Traditionen und drei Feste. Die Veröffentlichung im öffentlichen GitHub-Repository dient nur autorisierten Tests und dem Entwicklungsworkflow. [Proprietäre Bedingungen](../../LICENSE)

**14.12.2026** · [Oberfläche, Steuerung und Bildprüfung](../technical/oberflaeche.md) dokumentiert die Holzrahmen, das Buch und die neue Schnellleiste.

**14.12.2026** · [Die Sturmwacht](sturmwacht.md) ergänzt diesen Grundstand um Seefahrt, eine Feuerwache und drei Rettungsfahrten. Der Küstenstil ist vom Auftraggeber freigegeben.

**Historischer Grundstand 8e29fbe** auf dem Zweig `main`, aufgebaut auf GitHub-Stand `f3ff20c`. Das ist der erste gemeinsam spielbare Inselabschnitt. Ein einstündiger Spieltest mit Menschen und die Freigabe für öffentliche Netzwerke stehen aus.

![Eydis vor dem Kiefernwald](../screens/pip.png)

## Beginnen

1. Unter Windows im Projektordner **GODISH.cmd** doppelklicken. Das Skript importiert Modelle und Audio und startet die Hauptszene. Die Installation in `_engine` bleibt lokal. Nach einem Klon alternativ `game/project.godot` in Godot 4.7.2 öffnen, Import abwarten, F5 drücken.
2. Einen der drei Plätze wählen. „Neue Insel“ mit der Inselzahl 73 zeigt die Referenzlandschaft. „Erschaffen“ belegt diesen Platz sofort. Eine gültige Vorgängerversion bleibt als Sicherung erhalten, bis sie beim nächsten Speichern ersetzt wird.
3. Links eine Gruppe Äpfel greifen und dicht bei der winkenden Eydis loslassen. Wenn sie isst, wächst ihr Respekt. Ein direkter Klick auf eine Person kann sie erschrecken. Beobachte die Werte oben und die Reaktion. Bei einer gesperrten Aktion verrät die Maus darüber, was zum Freischalten fehlt.
4. Zum Bauen eine grüne Vorschau auf zugänglichem, ebenem Boden suchen. Holz aus dem Wald in den Mittelkreis ziehen oder den Bewohnern beim Sammeln zusehen. Für drei abgeschlossene Bauvorhaben lohnen sich anschließend die drei schwebenden Sonnenaugen. Ins Zentrum bringen, dann der Postschnecke Obst liefern und ihr einen Weg bauen.

| Eingabe | Wirkung |
| --- | --- |
| WASD, alternativ ZQSD oder Pfeile | Verschieben, beendet Verfolgung |
| Rechts ziehen, Rad | Umkreisen, neigen und zoomen |
| Links klicken oder ziehen | Werkzeug anwenden, Gegenstand greifen und ablegen |
| Umschalt + Linksklick mit Greifen am Boden eines eigenen Gebäudes | Als Gastgeber rückbauen, halbe Holzkosten abgerundet zurück |
| Kategorie anklicken | Zweite Leiste öffnen, wechseln oder schließen. Esc geht eine Ebene zurück. |
| Bewohner → Patenschaft | Eine bekannte Person wählen und den Pflanzort bestimmen. Die Personenseite im Buch bietet dieselbe Auswahl. |
| 1 bis 0 oder Schnellplatz anklicken | Frei belegbare Plätze. Die Standardbelegung endet mit Letzte Ernte. |
| Tab, I | Kräfte und Schnellplätze, Inselvolk und Kameraverfolgung |
| F über einer Person, Pos1, G | Folgen, zurück zur Mitte, nächstes Sonnenauge oder Kurier |
| R | Inselrat, Anliegen, Traditionen und Feste |
| J, H | Logbuch und Seekarte öffnen oder schließen, Schiff verfolgen |
| F2, F3, F5 | Oberfläche umschalten, Werkstatt im Solo-Debugbuild, manuell speichern |
| Esc | Zurück oder Pause. Beim Hosten läuft die Simulation für den Gast weiter |

Kameraempfindlichkeit, Bewegungsbelegung, Maustasten, Sprache, Ton und das Profil für Schatten und Kantenglättung sind unter Einstellungen erreichbar. Deutsch ist voreingestellt. Drei Welten, Sicherungen und Einstellungen liegen unter `user://`, gewöhnlich in `%APPDATA%\Godot\app_userdata\GODISH`. Autosave nach 60 Sekunden aktiver Laufzeit sowie beim regulären Beenden. Ein fehlgeschlagener Ladevorgang verändert die laufende Welt nicht.

## Spiel und Inszenierung

Die Welt startet mit sechs maskierten Mythlets, einem Ritualplatz, Äpfeln, Holz und drei Relikten. Eydis ist die erste Zeugin. Orin wird schneller hungrig, Hald reagiert stärker auf Schreck. Die übrigen Figuren unterscheiden sich vor allem durch Erscheinung und Ausgangsbedürfnisse. Sie laufen, suchen, essen, tragen Holz, ruhen, bauen, beten, fliehen, winken und jubeln. Das Modell speichert die letzte prägende Erfahrung je Person und Gottheit. Freie Eingriffe können Wege unterbrechen. Verdrängte Personen suchen einen begehbaren Punkt. Bei wiederholter Isolation dient das Zentrum als Rückfallort.

- Die Langhütte verbessert den Schlaf. Die Windmühle liefert Holz und Obst, der Augenaltar Essenz. Geleistete Bauarbeit zählt auch nach einem Rückbau. Der Altar spiegelt die stärkere Bindung zu seinem Erbauer wider.
- Respekt, Angst und Glaube werden getrennt je Bewohner geführt und je Spieler gemittelt. Die gleiche Person kann helfen und einschüchtern. Unter vier Sekunden Abstand wertet eine Person die nächste Tat derselben Gottheit nicht erneut. Gebete regenerieren Essenz.
- Fruchtsegen und Donnerwort werden bei jeweils 9 Respekt bzw. Angst und 5 Glauben entdeckt. Der Segen erzeugt Obst, Donner löst Flucht aus und liefert Holz. Das zweite Paket kombiniert nach drei Bauten und 18 Glauben Flucht mit nahrhaften Pflaumen. Entdeckte Fähigkeiten bleiben bestehen.
- Bei der Schneckenpost reicht eine optische Verbindung zwischen den Inseln nicht aus. Ein zusammenhängender begehbarer Weg muss das Dorf erreichen. Das Glätten von beiden Ufern aus hilft an steilen Hängen. Lieferungen bringen Holz und Essenz. Danach bleibt die Insel frei gestaltbar.

### Einstieg als Designziel

| Zeitfenster | Erlebnisse, Entscheidungen und Rückmeldung |
| --- | --- |
| Bis 5 Minuten | Eydis begegnen, Essen anbieten oder erschrecken. Ein Apfelkern wird zur Vorsorge gegen die nächste Hungersnot. |
| Bis 15 Minuten | Die ersten Wunder und den Bauplatz entdecken, Holz tragen lassen, Landschaft formen. Die erste Hütte bringt Ruhe und ein regenfestes Glaubensbekenntnis. |
| Bis 30 Minuten | Mühle und Altar errichten, die Wirkung gegensätzlicher Handlungen ausprobieren, Sonnenaugen bergen und eine Eilzustellung auf einer Schnecke auslösen. |
| Bis 60 Minuten | Die drei Zustellungen durch eigene Landbrücken ermöglichen, Klippen umformen und eine zweite Siedlungsfläche gestalten. Die letzte Lieferung beschwert sich über die Lieferzeit. |

Das sind Zielzeiten. Im automatisierten Test lassen sich die Ziele deutlich schneller erreichen. Die tatsächliche Spieldauer und Motivation nach dem dritten Brief sind offen.

## Werkstatt und lokaler Besuch

F3 kopiert die laufende Solowelt. „Kernrecht testen“ bereitet Eydis und den ersten Kern vor. Im Reiter Inhalte stehen die Kategorien der Werkzeuge, die Reichweite der Patenschaft, die Kosten der Pflanzung und die Freischaltbedingungen. Im Protokoll lassen sich Pflanzungen und Erntewechsel mit `orch.` finden. Die Kopie ist klar gekennzeichnet und kann keine regulären Welten speichern. Bewohnerzustände, letzte Erinnerung, Uhrzeit, Lager, Hunger, Beziehungen, Essenz, Simulationsgeschwindigkeit und Performance lassen sich prüfen. Eingriffe in die Beziehungen betreffen die ganze Gruppe. Zehn Geländeoperationen sind bis zur nächsten Bauänderung rücknehmbar. Der Ereignisverlauf umfasst 48 Einträge und lässt sich nach Ereignis-ID filtern. Das Protokoll enthält technische IDs.

Im Reiter Inhalte ein Werkzeug, einen Bauplan oder ein Wunder auswählen. Passende Parameter und vorhandene Schwellen ändern, übernehmen und direkt ausprobieren. „Entwurf exportieren“ schreibt die Aktionsdefinitionen nach `user://draft.json`. Laden prüft Schema, Paketstand, Typ, Effekte und Werte. Test verwerfen stellt die ursprünglichen Definitionen und die Solowelt wieder her. Kein allgemeiner Asset- oder Übersetzungseditor. Bestehende Freischaltungen bleiben auch bei angehobenen Schwellen erhalten.

Für Koop zwei Prozesse auf einem Rechner starten. Der Besitzer öffnet über Esc einen lokalen Besuch, die andere Instanz wählt „Lokal besuchen“. ENet ist an 127.0.0.1, Port 35462 gebunden. Der Gast startet lesend. Der Host gibt Greifen samt Antippen, Bauen, Gelände, Wunder, Patenschaften sowie Schiff und Leuchtfeuer einzeln frei. Entzug beendet einen laufenden Griff. Ein Wiederbeitritt erhält die Welt und die Beziehung der einzelnen Gastrolle ohne die vorherigen Rechte. Der Host speichert. Keine Konten, LAN-Freigabe, Einladungscodes oder öffentliche Dienste.

## Quellstand und Produktion

| Datei im Ordner game | Zuständigkeit |
| --- | --- |
| main.gd, ui.gd | Spielablauf, Eingaben, Audio, Menüs, Werkstatt und HUD |
| sim.gd, belief.gd, mind.gd, mail.gd | Autoritative Aktionen, Ereignisse, Freischaltungen, Entscheidungen, Kurier und Wegprüfung |
| land.gd | Seed und Höhenkarte mit 97 × 97 Stützpunkten, 36 Chunks, AStarGrid2D und lokale Änderungen |
| watch.gd, chart.gd, logbook.gd, seascape.gd | Schifffahrt, Navigation, Logbuch, Sturm und Feuerwache |
| stage.gd und Shader | Kamera, Raycasts, Trimesh-Kollision, MultiMesh, Gelenkanimation, Licht, Wasser und Materialschichten |
| catalog.gd und data | Versionierte JSON-Pakete, Schlüssel, Bedingungen, Effekte und Übersetzungen |
| interface/action_bar.gd | Kategoriebaum, Untermenüs, Seitenwechsel, Markierungen, Mausflächen und Schnellplätze |
| orchard.gd, pip_tree.gd | Patenschaften, Wegprüfung, Erntegeschichte, drei eigene Baumvarianten mit Blattwerk und Früchten |
| archive.gd | Version 4 mit Übernahme der Versionen 1 bis 3, vollständige Höhen, Spielzustand und Zufallsgenerator. Temporäre Datei schreiben, rücklesen, gültigen Vorgänger kopieren, umbenennen |
| visit.gd | ENet, gemeinsames Aktionsmodell, Rollen, Griffsperre, Sequenzprüfung, Zustand bis zehnmal pro Sekunde, vollständige Höhen bei Änderung |

Die zweite interne Definition `vesper:vespers` nutzt vier bestehende Bausteine einschließlich Zielradius und die Effekte `scare`, `grow` und `plum`. Das Kernpaket ist separat ladbar. Die Daten erlauben Kombinationen der registrierten Effekte. Eine neue Pflanzenart mit eigener Mechanik braucht weiterhin Code. Sprachtexte werden per Schlüssel in `data/words.json` mit benannten Feldern ausgewählt. Die englische Fassung ist der Rückfall. Die Oberfläche verwendet Systemschriften mit Rückfall auf verfügbare Schriften. Registrierungs- und Darstellungscode referenzieren keine fremden Modellpakete.

- `F:\_blender\blender.exe -b --factory-startup --python-exit-code 1 -P tools/kiln.py` baut mit Blender 4.2.3 LTS die editierbare, skriptbasierte Modellbibliothek als GLB neu. Sie enthält sechs Körper, vier Gelenkmodule, drei Nadelbaumvarianten, Gräser, Farn, Fels, Holz, Früchte, Langhütte, Mühle, zwei Altarformen, Siegel, Ring und Postschnecke. Die Bewegungen sind in Godot prozedural erzeugt. Die Materialien nutzen Vertexfarben und eine zur Laufzeit erzeugte nahtlose Rauschtextur für Oberfläche, Licht und Wasser.
- `python tools/score.py` mit Python 3.10 und NumPy 1.26.2 erzeugt die eigene 48-Sekunden-Komposition mit Rauschbett und acht Klangsignale. Kein Samplepaket oder fremdes Musikstück. Die Hörqualität wurde nicht durch einen unabhängigen Hörtest bestätigt.
- Blender (GPL), Python (PSF-Lizenz) und NumPy (BSD) dienen nur der Produktion. Die Godot-Engine ist MIT-lizenziert. Für eine spätere Binärauslieferung sind die [Godot-Lizenzhinweise](https://godotengine.org/license/) einschließlich der eingebauten Drittkomponenten beizulegen. Es werden keine externen Schriften oder Engine-Binärdateien im Repository mitgeliefert.
- Der Desktopaufbau folgt der [Renderer-Übersicht](https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html) und dem [MultiMesh-Verfahren](https://docs.godotengine.org/en/stable/tutorials/3d/using_multi_mesh_instance.html). Getestet wurde die tatsächlich installierte Engine. Dynamische Schatten, SSAO, Filmic-Tonemapping und Nahbereichstiefenschärfe ersetzen auf dieser verformbaren Insel eine statische Lichtberechnung.

## Prüfungen und Messungen des Grundstands vom 13.12.2026

`.\tools\check.ps1` aus PowerShell im Projektordner führt Import, Logik, Sturmwacht, Inselrat, Kernrecht, Prozessneustart, Spielablauf und ENet aus. Logs liegen in `.run`. Der Starter wurde zudem mit `GODISH.cmd --headless --quit-after 2000 -- smoke` ausgeführt. Die Testwelt nutzt eigene Dateinamen.

| Prüfung | Beobachtung |
| --- | --- |
| Automatisierter Durchlauf | Gesamtskript meldete GODISH OK. 55 positive Prüfungen in logic.gd. Darunter gleiches Seed-Ergebnis, beide Pfade und Übergang, abgewiesene Platzierung, Besitzerprüfung beim Rückbau, Mehrfachgriff, Sperrentzug, Objektlimit, drei Werkzeuge, Rücknahme, drei Kurierrouten, Unterbrechung und Reparatur. |
| Inhaltsprüfung | Kern allein, Ergänzung mit Pflaumen und Panik, unbekannter Effekt, fehlendes Modell, fehlende Übersetzung, doppelte ID und zyklische Abhängigkeit geprüft. |
| Speichern | Zweimal geschrieben und rückgelesen, verglichen, zweiter Prozess lud Bau- und Geländestand. Fehlendes Paket, unvereinbare Version, ungültige Höhen und verkürzte Datei wurden abgelehnt. Kein Migrationstest einer ausgelieferten Altversion. |
| Spielszene | Synthetische Eingabe über den Viewport für Aufheben, Ablegen, Essen und Gelände-Raycast. Sprachwechsel, Parametereditor für drei Typen, drei fertige Gebäude, Entwurf erneut laden und Rückkehr zur unveränderten Welt. Getestet ohne Grafik und mit Vulkan. |
| Netzwerk | Zwei getrennte Godot-Prozesse auf demselben Rechner. Änderung abgelehnt, explizit erlaubt, auf beiden Seiten sichtbar, nach Wiederbeitritt erhalten und Rechte wieder entzogen. Der gesamte Koop-Spielverlauf wurde noch nicht durchgespielt. |
| Langlauf | 36.000 Schritte zu 0,1 Sekunden nach den Briefen. Zustand blieb validierbar, Personen auf begehbarem Grund. Beschleunigter Logiktest ohne Rendering oder menschliche Spielbewertung. |
| Einschränkung der Umgebung | Beim Headless-Start im eingeschränkten Windows-Konto meldete Godot fehlenden Zugriff auf den Systemzertifikatsspeicher. Lokale Tests liefen durch. Beim grafischen Lauf außerhalb der Sandbox trat die Meldung nicht auf. |

**Grafiklauf des Grundstands** mit `GODISH.cmd --resolution 1920x1080 --disable-vsync --quit-after 1500 -- capture`. Der Test überschreibt die Referenzbilder in `docs/screens`. Maschine mit i7-12700H, 31,7 GiB RAM und RTX 3060 Laptop mit 6144 MiB VRAM. Windows, Godot 4.7.2 stable ed1daf0bf, Vulkan Forward+, Schatten, SSAO, 2× MSAA. Vor und nach der Messung per Bildpuffer exakt 1920 × 1080 geprüft. Bei 300 Frames eines Kameraschwenks über Seed 9103 nach Aufwärmen ergaben sich **97,51 FPS** im Mittel, **10,26 ms** mittlere Framezeit, **11,72 ms** beim 95. Perzentil und **12,78 ms** als Maximum. Am Messende 203 Zeichenaufrufe, 110,15 MiB statischer Godot-Speicher und 313,14 MiB vom Renderer gemeldeter Grafikspeicher. Die Messung schließt Import, Speichern, Screenshot-Auslesen und dauerndes Formen des Bodens aus.

Ergänzende Stichprobe im vorherigen Grafiklauf mit derselben Modellbibliothek vor dem letzten Kamerafeinschliff. In der Lastphase 5,8 bis 6,7 % Prozess-CPU über alle logischen Prozessoren, 914 bis 921 MiB Arbeitssatz und 98 % Auslastung der gesamten NVIDIA-GPU über nvidia-smi. Keine isolierte GPU-Zeit pro Frame. Ein zweiter Rechner, 50/100 Bewohner und längere Lastspitzen sind noch nicht vermessen.

### Bilder aus dem Spiel

[Menü](../screens/menu.png) · [Erster Kontakt](../screens/first.png) · [Nahaufnahme](../screens/pip.png) · [Anheben](../screens/lift.png) · [Dorf](../screens/village.png) · [Respekt](../screens/sun.png) · [Angst](../screens/moon.png) · [Gemischter Pfad](../screens/island.png) · [Küste](../screens/coast.png) · [Kurier](../screens/post.png) · [Seed 9103](../screens/arch.png) · [Inspektor](../screens/lab.png) · [Inhalte](../screens/studio.png)

Die Referenzbilder mit fortgeschrittenen Bauten und Beziehungen entstehen in der Werkstatt. Die menschlicheren Figuren sind stilisiert. Anatomie, Textilbewegung, Hände und Detailtexturen vertragen weitere Arbeit. Die Kamera verkleinert störende Baumkronen. Im Nahbereich können kleine Teile von Kleidung, Gebäuden und Felsen weiterhin ineinandergreifen.

## Fortsetzung nach Priorität

1. Vom aktuellen Stand auf main ausgehen und `tools/check.ps1` ausführen. Für die nächste Serie Eydis, Dorf, Küste und die Sturmwacht als verbindliche Referenzen verwenden.
2. Den Erstkontakt mit neuen Spielern beobachten. Minuten bis zur ersten Reaktion, beiden Wundern, Gebäudeabnahme und erster Post dokumentieren. Motivation bis Minute 60 und wiederholte Tätigkeiten auswerten. Bisher fehlt dieser Nachweis.
3. Wechsel von Gelände, Hausbau und Save unter Last profilieren. Die Welt hält alle Chunks im Speicher. Mesh und Kollision aktualisieren lokale Bereiche, die Vegetationslisten werden beim Editieren noch insgesamt neu gebündelt. Mit Level-of-Detail und getrennten Vegetationsbereichen nach Messung nachbessern.
4. Audioübergänge, Wetter, fortgeschrittene Animation, Pfadverhalten an Dekorationen, frei belegbare Einzeltasten, kombinierte Schreinvariante und Textprüfung vertiefen. Werkstatt um Paketbearbeitung samt Diff, Balanceregler, Verlauf und Übersetzungsprüfung erweitern. Profilierte Langzeittests des vollständigen Koop-Spielablaufs fehlen.
5. Später weitere Regionen, verifizierte Spieleridentitäten, Einladungen und granulare Rechte umsetzen. Pantheons, Abenteuer und beide Arten von Megaprojekten bleiben entsprechend der Roadmap Zukunftsthemen. Kein öffentlicher Serverbetrieb oder veröffentlichter Windows-Export.

Git enthält die Generatoren und kleinen Laufzeitdateien direkt. Engine, Caches, lokale Vorgaben, Git-Sicherung und Messzwischenstände sind ausgeschlossen. Die Versionsfolge ist über `git log` nachvollziehbar. Der Stand des letzten Abgleichs ist mit `git status -sb` und `git rev-parse origin/main` prüfbar.
