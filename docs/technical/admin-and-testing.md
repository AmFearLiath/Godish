# Götterwerkstatt · Administration und Spieltests

**F3** startet im Solospiel mit der lokalen Godot-Entwicklungsversion eine Testkopie der laufenden Insel. **F3** wechselt zwischen Werkstatt und Testinsel. **Esc** schließt die Werkstatt und lässt die Kopie aktiv. **Test verwerfen** bringt dich zur ursprünglichen Insel zurück. Das kleine Schild in der Spielansicht zeigt die aktive Testwelt und den Zeitfaktor.

![Testfälle nach Ereignissen durchsuchen](../screens/workshop-cases.png)

## In einer Minute ausprobieren

Wähle **F3 → Szenarien → Yrsa zu Tisch → Szenario starten**. Öffne vor dem ersten Essen mit **F3** die Werkstatt und setze einen Prüfpunkt. Auf der Testinsel öffnet **L** das Dorfleben. Stelle die Küche auf **Zehnt**. Nach dem Essen kannst du unter **F3 → Protokoll** nach `seat.refuse` suchen. Lade den Prüfpunkt und lass die Küche dieses Mal teilen. Das Ereignis `seat.learn` zeigt, dass Yrsa die Feuerwache anbietet. Für den direkten Vergleich auf See gibt es das Szenario **Yrsas Feuerwache**.

## Das erste Licht

1. **F3 → Szenarien → Das erste Licht** lädt eine Kopie mit einer fertigen Langhütte, Holz und bekannten Bewohnern. Die Dorfküche ist das nächste Ziel. Unter **Aktionen** fehlt die Navigation noch. Setze einen Prüfpunkt.
2. Öffne mit **J** die Sturmwacht. Wähle das Leuchtfeuer und platziere es auf flachem Küstenland mindestens acht Meter vom Zentrum entfernt. Während des Baus zeigt das Hauptziel die Baustelle. Sobald sie fertig ist, erscheinen die Kurswahl und die Aufforderung zur Abfahrt. Im Protokoll stehen `unlock` und `done`.
3. Starte die erste Rettung mit **J**. Jetzt ist auch die Schiffsverfolgung sichtbar. Prüfe `watch.depart`. Kehre zum Prüfpunkt zurück und richte stattdessen mit **L** die Küche ein. Für den Engpass mit wenig Holz starte eine neue Testinsel und baue die erste Hütte.
4. Unter **Inhalte** sind bei `watch:guide` und `watch:track` die Werte **Leuchtfeuer fertig** 0 und 1 möglich. 0 hebt diese Voraussetzung auf. Für den Rückweg den Prüfpunkt vor der Freischaltung laden. Erlerntes bleibt auch nach Abriss erhalten. **Direkt zum Test** dieser Werkzeuge startet bereits auf See.

[Reihenfolge der Freischaltungen und geplante Geschichten](../game-design/fortschritt.md)

## Brack und Monumentbau testen

Alle vier Einstiege liegen unter **F3 → Szenarien**. Sie verwenden eine eigene Testkopie. [Geweih und Krone](../game-design/brack-und-monument.md) erklärt Kosten, Freischaltungen und die beiden Wege.

| Einstieg | Versuch | Erwartete Wirkung |
| --- | --- | --- |
| Ein Denkmal für mich | Im Editor die Etagenzahl mit **+** ändern. Sockel und Krone durchschalten, Widmung wählen, Vorschau drehen. **Bauplatz auf der Insel wählen**, mit **Esc** abbrechen und mit **O** zurückkehren. Dann südlich vom Opferkreis platzieren. | Beim Abbruch bleibt das Holz erhalten. Erst der Bauauftrag bucht zwei Holz je Teil. Die Siedler bauen von unten nach oben. **O** zeigt Häkchen, Erbauer und Tageswirkung. |
| Brack · Gut und Böse | Über **N** jemanden auswählen, den Hunger stillen oder Holz eintreiben. Nach der Pause erneut unterrichten. Den Hirsch selbst handeln lassen und später zurückrufen. | Die erste erfolgreiche Lektion ändert seine Geweihfarbe. Zwei Lektionen auf demselben Pfad ermöglichen hier selbstständige Einsätze. Das vorbereitete Dorf hat bereits gegessen. |
| Brack · Schutz im Stollen | Im Alarmfenster Bracks Schutz aktivieren. | Die Schicht gewinnt bis zu zwölf Kraft, zwei Respekt und Zuversicht. Es gibt keine Steine. |
| Brack · Vortrieb im Stollen | Bei demselben Angriff Brack antreiben lassen. | Vier Steine, zehn Kraft weniger und vier Furcht mehr. Kein zweiter Zugriff auf die Beute. |

Setze nach der zweiten Bauetage einen Prüfpunkt. Prüfe, dass nach dessen Wiederherstellung nur die unteren beiden Teile stehen. Für den Vergleich beider Widmungen das Szenario neu starten. Nach Abschluss einen Spieltag verstreichen lassen. Die Zuflucht senkt Hunger und Furcht, die Herrschaft liefert zwei Steine und erhöht die Furcht. Abtragen erfordert eine Bestätigung und gibt einmalig die Hälfte der Baukosten zurück.

Die beiden Stolleneinstiege führen die Lektionen über die Spielregeln aus. Die Testkopie verkürzt Anlaufweg und Erholung. Der normale Spielstand bleibt beim Verwerfen der Testinsel unverändert.

## Die letzte Glocke testen

Öffne **F3 → Szenarien** im lokalen Solospiel. Die Testkopie hat eigene Fortschritte. **C** öffnet die Chronik, **X** den Stollen. Zum Vergleichen vor der Entscheidung einen Prüfpunkt setzen oder das Szenario neu starten. Die [Kampagnenanleitung](../game-design/die-letzte-glocke.md) enthält die regulären Voraussetzungen.

| Einstieg | Versuch | Erwartete Wirkung |
| --- | --- | --- |
| Hungrige Eydis | Öffne C, kehre mit Esc zurück und gib Eydis einen Apfel. Versuche nach dem Neustart des Szenarios stattdessen **Stupsen** im Porträt. | `toll.witness` erscheint einmal. Ein zweites Zeichen darf den Namen und die Erinnerung in der Chronik nicht ersetzen. |
| Dorf und Dienste | Ziehe jemanden zur Mühle und halte Strg beim Loslassen. Versuche es sofort erneut. | `town.help` gibt fünf Sekunden Fortschritt. Der Vertrag bleibt unverändert. Der zweite Einsatz wartet auf das Ende der Schichtpause. |
| Die letzte Glocke · Stollen | Der Versuch hat die Holzlieferung bereits über die Hand ausgeführt. Zähle ab links oben ab eins. Wähle auf Insel 73 nacheinander Zeile/Spalte **3/2, 3/3, 2/3, 2/4**. | Eine Kiste enthält fünf Holz. Beim Angriff stoppen die Züge. Schutzlicht kostet vier Essenz und rettet zwei Steine. Rückzug ist kostenlos. Danach führen **2/5, 2/6** zur Glocke. |
| Die letzte Glocke · Urteil | Dieser Versuch startet nach Yrsas Mahlzeit und drei Briefen, ohne Grabung. Klicke den Ruf an, wechsle die Auswahl und bestätige erst dann. Kehre mit einem Klick auf den Glockenkörper zur Chronik zurück. | Erst die Bestätigung legt den Ruf fest. Tischruf gibt bis zu 20 Kraft und einen Punkt Respekt pro Kopf. Tribut gibt sechs Holz und einen Punkt Furcht pro Kopf. Ein Spieltag trennt zwei Rufe. |

Unter **Bewohner** lassen sich Neugier, Trittsicherheit, Hilfsbereitschaft und Wachsamkeit getrennt ändern. Vergleiche bei gleicher Übung die Grabungskosten vor und nach einer Änderung der Trittsicherheit. Ab 75 Wachsamkeit belastet ein Rückzug die nächste Schicht weniger stark. Schließe die Werkstatt vor der Erprobung auf der Testinsel. **Test verwerfen** bringt dich zum echten Spielstand zurück.

## Hühnerholm und Zuzug testen

Unter **F3 → Szenarien** gibt es vier zusätzliche Einstiege. Zwischen zwei Versuchen kannst du einen Prüfpunkt setzen. Auch Belag, Betten, Arbeitsplätze und Hildes Bindung gehören zur Kopie.

| Szenario | Versuch | Erwartete Wirkung |
| --- | --- | --- |
| Dorf und Dienste | Eine Person kurz anklicken, unter **Zuhause** auf der Karte ein Dach wählen. Dann die Person mit Schwung ins Meer ziehen und loslassen. | Goldene Ringe zeigen freie Plätze. Im Protokoll stehen `town.home` und `town.drop`. Außerhalb der Reaktionspause erscheint bei Wasser auch `town.splash`. Die Person kehrt an Land zurück. |
| Hildes Seekarte | Vor der Fütterung jemanden am Trog einsetzen. Den Trog anklicken, einen Apfel verfüttern. Mit **J** die nächste Fahrt erst abbrechen, dann abschließen. Stall bauen und wieder füttern. | Beim Abbruch bleibt die Küste unverändert. Bei der Heimkehr folgt `town.holm`. Nach der zweiten Fütterung und bis zu 34 Sekunden Inselzeit meldet `town.egg` das Frühstück. |
| Bodenpinsel | Zwei Beläge malen, **Strg+Z** und **Strg+Y** vergleichen. Mit **T** einen Hügel formen und mit **P** einen Weg darüber ziehen. | Das Malen lässt die Höhe unverändert. Bestätige den Weg mit **Enter** und beobachte den Höhenausgleich. |
| Die letzte freie Matratze | Mit **I** oder **Esc** aus der Übersicht ins Spiel wechseln und mindestens sechs Sekunden laufen lassen. **I** erneut öffnen und zu Hedda scrollen. | Die Vorgeschichte enthält fünf Fahrten, drei Briefe, einen Hof und 17 Bewohner. Der letzte Zuzug folgt den normalen Regeln. Jetzt sind 18 von 18 Plätzen belegt. |

![Goldener Ring über einer freien Hütte](../screens/haven-map.png)

Für einen Versuch ab Gründung eine frische Testinsel wählen. Mit einer fertigen Hütte, einem Essen, einem Ausbau und der ersten Rettungsfahrt lassen sich die Ankünfte vier bis sechs verfolgen. **Dorf und Dienste** eignet sich auch für die Erlasse. Setze eine Baustelle für die Doppelschicht, lass ein Essen für den Regentanz servieren und verbrauche vor der Seelensteuer etwas Essenz. Für den Hafentest schütte nach einer abgeschlossenen Fahrt den Ankerplatz zu. Prüfe, ob das Schiff versetzt wird und ein neuer Kurs möglich ist.

Unter **F3 → Inhalte → Direkt zum Test** startet die Futterstelle nach einer Mahlzeit und einer Fahrt. Der Hühnerstall startet mit der entdeckten Insel und einer bereits gefütterten Hilde. Im Szenario **Wald und Weide** erntet die normale Hand mit **Strg + Klick**. [Freischaltungen und Bedienung](../game-design/huehnerholm.md)

## Dorfhandwerk gezielt testen

- **Bündel ins Lager** zeigt die erste Lieferung. Ziehe das umreifte Holz zweimal mit der Hand in den Ring. Prüfe den Ratszähler, pro Bündel zwei Holz und die nächste Markierung. **K** setzt die Kamera zurück.
- **Bauen und Unterricht** bietet Holzlager, Kräuterhaus und Lehrhalle. Klicke zwei verschiedene Personen an und vergleiche die Wartezeit nach einer Zuwendung. Versetze eine ausgebaute Lehrhalle. Mit dem Geländepinsel lässt sich hier auch der Bereich bis 200 Prozent testen.
- **Yrsas Holzlieferung** öffnet die ausgebaute Mühle. Schließe die Karte, damit die Zeit läuft. Die Suche im Protokoll nach `craft.load` und `craft.stored` trennt Abholung und Ankunft.
- **Holzmangel** startet ohne Holz. Fülle den Vorrat auf oder warte auf die Produktion. **Lieferweg unterbrochen** trennt den Zielort vom Wegenetz. Hebe eine Verbindung an oder versetze das Lager. **Volles Holzlager** erlaubt die sofortige Freigabe. Für die Verwendung auf See aktiviere die Wache im Hain und setze bei aktivem Kurs die Glut auf 20 Prozent.
- **Klang** spielt alle Geräuschtypen mit den aktuellen Einstellungen. Die Vorschau unterdrückt das zusätzliche Klickgeräusch. Wiederholungen unterliegen denselben Pausen wie im Spiel.

## Wald und Weide

Über **F3 → Natur** wählst du eine Tierart und beobachtest sie aus der Nähe. Die Kamera springt zum Tier. Es hält fünf Sekunden an. Der Regler für die Simulationszeit betrifft die Spielwelt. Die Tiere nutzen eine eigene lokale Animationsuhr. **Steinvorrat auf 3 setzen** bereitet genau einen Ausbau vor. **Wald und Weide** startet eine frische Testwelt mit allen Werkzeugen. Die bestehenden Prüfpunkt- und Rückkehrregeln gelten weiterhin.

Teste **Wald säen**, **Felsruf**, **Verpflanzen**, **Verwerten** und **Entfernen**. Setze einen Prüfpunkt vor der Ernte und lade ihn anschließend. Die ursprünglichen Bäume und Steine müssen wieder da sein. Vergleiche mit der Hand gesetzte Gebäude an gedrehten Weganschlüssen. Unter **B** lassen sich Stufe I und II vergleichen. **P** führt direkt zum Wegeditor. [Versuche mit der Landschaft](../game-design/wald-und-weide.md)

## Die sieben Bereiche

| Reiter | Was du dort tun kannst |
| --- | --- |
| Welt & Zeit | Tageszeit in Prozent des Tages einstellen, Holz, Stein und Essenz auffüllen, alle Werkzeuge freischalten, eine Ratsrunde mit drei Siegeln abrechnen, Gelände zurücknehmen oder wiederholen. Respekt, Angst, Glaube und Hunger wirken hier auf alle Bewohner. Bei laufender Fahrt kannst du die Glut ändern. |
| Inhalte | Werkzeuge nach Name, Gruppe oder ID suchen, einzeln freischalten und benutzen oder mit passender Ausgangslage starten. Die Auswahl zeigt je nach Werkzeug Kosten, Stärke, Radius und Voraussetzungen. |
| Bewohner | Eine Person auswählen, ihr folgen, Hunger, Kraft, Respekt, Angst und Glauben verändern, Zuneigung zu einer zweiten Person einstellen, Gegenstände ablegen und Reaktionen auslösen. Zuneigung wirkt nur in der gewählten Richtung. |
| Szenarien | 38 vorbereitete Starts nach Name oder Ereignis-ID durchsuchen. Die rechte Seite nennt den Versuch und die zugehörigen Ereignisse. Eine neue Testinsel akzeptiert eine eigene Inselzahl. |
| Natur | Einzelne Tierarten beobachten, den Steinvorrat für einen Ausbau setzen und Wald und Weide starten. |
| Klang | Menü, Seitenwechsel, Greifen, Ablegen, Gelände, Bau, Feedback und Signalhorn einzeln anhören. |
| Protokoll | Die letzten 300 Einträge dieser Testumgebung filtern. Wähle eine Zeile für Nummer, Position und Details. Die Welt speichert weiterhin höchstens 48 letzte Ereignisse. |

![Werkzeugwerte und direkter Einstieg](../screens/workshop-tools.png)

**Freischalten & benutzen** lernt ein Werkzeug in der aktuellen Kopie. Ein Patenbaum braucht weiterhin eine Patenschaft, eine Fahrt ein Schiff. **Direkt zum Test** ersetzt die Kopie durch eine dafür eingerichtete Insel mit Werkzeugen und Vorräten. Beim Baulied steht eine Baustelle bereit. Beim Pflanzen ist bereits eine Patin bestimmt. **Übernehmen** ändert Werte in der laufenden Kopie. Ein Entwurf lässt sich ausdrücklich als `user://draft.json` exportieren und später in der Werkstatt wieder laden.

**Zeitfaktor 0** hält die Testinsel an. Die Obergrenze ist 20×. In der Werkstatt selbst steht die Uhr. Die vier Tasten rechnen 0,1, 1, 10 oder 60 Sekunden in festen Zehntelsekunden vor. Dabei laufen die Spielregeln weiter. Effekte und Klänge der übersprungenen Zeit werden unterdrückt. Das Protokoll bleibt aktiv.

**Prüfpunkt setzen** merkt sich eine Insel mit Landschaft, Bewohnern, Zufallszustand, Werkzeugdefinitionen, Aktionszeiten und Zeitfaktor im Speicher. **Prüfpunkt laden** funktioniert auch nach einem Szenariowechsel. **Zur Startkopie** setzt die Testwelt auf den ursprünglichen Stand zurück. Kamera, Gelände-Rückgängigliste, Protokoll, Besuchsrechte und persönliche Einstellungen gehören nicht zum Prüfpunkt. Ein neuer Prüfpunkt ersetzt den vorherigen. Beim Verlassen verfällt er.

## Grenzen

Reguläres Speichern und automatische Spielstandsicherung sind auf der Testinsel gesperrt. Persönliche Einstellungen wie Sprache, Schnellplätze und ausdrücklich exportierte Entwürfe können erhalten bleiben. Bei einem echten Netzwerkbesuch ist die Werkstatt gesperrt. **Besuchsrechte** probiert die Schalter lokal aus. Den tatsächlichen Austausch auf zwei Instanzen prüft `tests/visit.gd` im normalen Testlauf.

Die Werkstatt bereitet echte Spielzustände vor. Eine Suche nach einem Ereignis öffnet den passenden Versuch. Das gewünschte Ergebnis hängt von den beschriebenen Handlungen ab. Einzelne Erinnerungen können direkt ausgelöst werden. Ein Ereigniseintrag allein ersetzt keine abgeschlossene Rettungsfahrt.

## Verbindliche Pflege

Die [Projektregel](../../AGENTS.md) gilt für jede weitere Änderung. `game/workshop.gd` liest die Werkzeuge aus dem Katalog, die Fahrten aus den Kapiteln und die Poststationen aus den Inselkoordinaten. Neue Abhängigkeiten bekommen einen Einstieg in `trial`. Neue Situationen erhalten einen Eintrag in `ROUTES`, einen Start in `prepare`, passende Texte in beiden Sprachen und einen Wirkungsnachweis. Die Oberfläche liegt in `game/interface/workbench.gd`.

`tools/check.ps1` startet `tests/workshop.gd` und die Szenenprüfung `tests/play.gd`. Sie prüfen unter anderem alle registrierten Werkzeuge, die vorbereiteten Welten, fest benannte Ereignisse in den Simulationsskripten, Erinnerungen, Übersetzungen, Mausbedienung und die Trennung von Test und Spiel. Bei frei zusammengesetzten Ereignisnamen oder neuen Systemen außerhalb der geprüften Dateien muss die Zuordnung ausdrücklich ergänzt werden. Ein bestandener Katalogtest beweist keine vollständige Abdeckung aller möglichen Kombinationen.

[Das siebte Gedeck](../game-design/siebtes-gedeck.md) · [Prüfbericht](../production/spielstand.md)

## Langfristiger Entwurf

Die folgenden Bereiche beschreiben die weitere Planung. Der heutige Funktionsumfang steht oben.

## Zugriffsmodell
- Entwicklungsbuild: Debugwerkzeuge direkt aufrufbar.
- Spielbuild: Adminoberfläche je Welt/Server ausdrücklich aktiviert und rollenbasiert geschützt.
- Multiplayer: Autorisierung **immer auf Host/Server**, niemals nur UI-seitig.
- Aktionen protokollieren: Nutzer/Spieler, Zeit, Welt, Kommando, Ergebnis.
- Öffentliche Server aktivieren Debug-Funktionen standardmäßig nicht.

## Vorgesehene Bereiche
| Bereich | Kernfunktionen |
| --- | --- |
| Dashboard | Weltstatus, Seed, Zeit, Bevölkerungszahl, Glaube, FPS, Logs |
| World Editor | Weltgenerator-Presets, Seed, Terrainbrushes, Klima/Vegetation |
| Mythlet Inspector | Bedürfnisse, Persönlichkeit, aktuelles Ziel, letzte Entscheidung |
| Entity Spawner | Bewohner, Pflanzen, Ressourcen, Gegenstände |
| Content Editor | Definitionen anlegen, bearbeiten, duplizieren, deaktivieren |
| Miracle Editor | Kosten, Effekte, Abklingzeiten, Unlocks |
| Balancing | Konfigurierbare Werte zur Laufzeit ändern und vergleichen |
| Localization | Übersetzungsschlüssel suchen, bearbeiten, Vollständigkeit |
| Multiplayer | Clients, Autorität, Roundtrip, Netzwerkevents, Rejoin |
| Test Lab | Szenarien laden, Ereignisse auslösen, Simulation beschleunigen |
| Event Monitor | Eventtypen, Payloads, Filter, Ursache/Wirkung |
| Performance | Profiler, Chunk-/Nav-Updatezahlen, Framebudget |

## Hot-Reload-Regeln
- Temporäre Änderungen im Sandbox-/Testmodus sofort anwenden, sofern sicher.
- „Entwurf“ vs. „persistente Definition“ klar unterscheiden; Speichern muss explizit sein.
- Änderungen, die Save-Schema, Generatorversion oder Netzwerkprotokoll verändern, **nicht** blind zur Laufzeit ersetzen.
- Rückgängig/Wiederherstellen bei Terrain- und Konfigurationsänderungen, wo machbar.

## Test Lab – erste Szenarien
1. `mythlet_hungry`: Hungriger Mythlet neben Apfel; sucht und isst.
2. `divine_gift`: Spieler platziert Nahrung, Bewohner reagiert, Glaubens-/Vertrauensevent wird protokolliert.
3. `terrain_blocked_path`: Neuer Hügel versperrt Route; Navigation passt sich an.
4. `terrain_saved`: Terrain modifizieren, speichern, laden, Zustand identisch.
5. `faith_unlock`: Bedingungen werden erfüllt und das erste Wunder freigeschaltet.
6. `multiplayer_same_object`: Zwei Spieler greifen ein Objekt; nur ein Besitzer.
7. `multiplayer_terrain`: Gleichzeitige Brush-Aktionen an einem Chunk; konvergenter Zustand.
8. `localization_switch`: Deutsche/englische UI in derselben Spielsitzung.
9. `rejoin`: Später Client erhält Snapshot inkl. Terraforming.

## Erste Adminversion (P0)
Nur das, was für reale P0/P1-Tests nötig ist:
- Toggle/Shortcut für Dev-Overlay, Statusanzeige, Welt-Seed, Zeitskalierung.
- Debug-Eventlog mit Filter.
- Ein testbares, sicher abgegrenztes Admin-Kommando.
- Später Terrain-Parameter und Entity Inspector, sobald ihre Systeme implementiert sind.

Keine leeren Editor-Screens als angeblich fertige Funktionen ausliefern; jede sichtbare Aktion muss wirklich funktionieren oder ausdrücklich als nicht verfügbar markiert sein.

## Validierung
- Jede Adminänderung löst denselben kanonischen Zustandsänderungspfad wie normale Aktionen aus.
- Alle Eingaben werden typ- und berechtigungsgeprüft.
- Replaybare Szenarien und standardisierte Testberichte.
- Keine versteckten Admin-Sonderfälle, die das normale Gameplay ungültig machen.

## Divine Identity – Pflichtwerkzeuge ab P3
[Gesinnungskonzept](../game-design/divine-identity.md): Respekt, Angst, Glaube und Essenz pro Gottheit inspizieren und verändern; Outcome-Regeln, Schwellen, Unlocks und visuelle Profile testen. Identischen Seed für beide Pfade laden, lokale Resonanz einfrieren, Übergänge und Wiedergutmachung prüfen. Änderungen serverseitig autorisieren und auditieren.
