# GODISH · Spielstand und Prüfbericht

## 17.12.2026 · Geweih und Krone · Speicherformat 13

[Brack und Bildhauerei](../game-design/brack-und-monument.md) · [Testwege über F3](../technical/admin-and-testing.md) · [Editor](../screens/idol-editor.png) · [Baustelle](../screens/idol-work.png) · [Vollendetes Monument](../screens/idol-finished.png)

**Spielstand.** O und der Baukatalog öffnen die Werkstatt. Die Vorschau und die Insel verwenden dieselben zwölf Bauteilformen. Auf der Insel wird von unten nach oben gebaut. Je nach Widmung unterscheiden sich Arbeitsgeschwindigkeit, Kraftaufwand, Respekt, Furcht und die tägliche Wirkung. N führt zu Brack. Ein Klick auf eine Person ermöglicht einen gezielten Auftrag. Die erste Erinnerung, zwei Lektionen pro Pfad, freiwillig aktivierbare selbstständige Aufträge und zwei Ausgänge eines Stollenangriffs sind spielbar.

**Ergebnis unter Windows mit Godot 4.7.2.** `tools/check.ps1` endete mit `GODISH OK` und 1.155 PASS-Zeilen. Der zusätzliche Vulkan-Lauf auf der RTX 3060 Laptop GPU ergab 104 PASS-Zeilen einschließlich Bildschirmaufnahmen. Keine fehlgeschlagenen Prüfungen und keine Skript- oder Shaderfehler im Abschlusslauf. Die bekannte, vom Prüfskript ausgenommene Meldung zum Windows-Stammzertifikatspeicher erscheint weiterhin. 38 F3-Szenarien, 117 Ereignisse mit Testweg und 1.183 deutsch-englische Textpaare mit übereinstimmenden Platzhaltern wurden geprüft.

| F3-Einstieg | Geprüfte Wirkung |
| --- | --- |
| Ein Denkmal für mich | Katalog, Pfeile, zusätzliche Etage, Drehung, Widmung, Abbruch, Platzierung per Mausklick. Im Bildtest standen nach dem zweiten Teil genau zwei von fünf Etagen. Beide Widmungen wurden gebaut, nach zwei Teilen gespeichert und wiederhergestellt. Ungeeigneter Platz, beschädigter Sockel, Gastzugriff, doppelte Tageswirkung und doppelte Erstattung sind abgesichert. |
| Brack · Gut und Böse | Übernahme eines Spielstands aus Format 12, bezahlter Auftrag, Laden unterwegs, Rückruf und Erstattung, Wechsel beider Pfade, Wahl des Ziels und Abschalten der Automatik. |
| Brack · Schutz im Stollen | Schutz über die Oberfläche gewählt. Kraft und Zuversicht steigen. Die Beute bleibt zurück. |
| Brack · Vortrieb im Stollen | Vier Steine, Kraftverlust und negative Erfahrung. Nach dem Laden ist der Angriff erledigt. |

**Grenzen.** Ein Monument pro Insel mit drei bis sechs Teilen. Der Entwurf wird erst mit dem platzierten Auftrag dauerhaft gespeichert. Die Werkstatt erlaubt keine freie Geometriebearbeitung. Brack lernt zwei vorgegebene Verhaltensweisen. Der Gastgeber erteilt Bau- und Ausbildungsaufträge. Die Netzwerkprüfung deckt den lokalen Besuch ab. Die Langzeitbalance beider Widmungen und eine komplette Kampagne mit neuen Spielern sind noch offen.

## 16.12.2026 · Die letzte Glocke · Speicherformat 12

[Kampagne und Bedienung](../game-design/die-letzte-glocke.md) · [Testwege über F3](../technical/admin-and-testing.md) · [Stollen im Spiel](../screens/bell-alarm.png) · [Glocke in der Dorfmitte](../screens/bell-home.png)

**Spielstand.** Die Chronik führt von der ersten Gabe oder Kränkung über Gebäude, Mahlzeit und Rettung zur verschollenen Glocke, zu Yrsa und zum Urteil. Der erste Zeuge bleibt erhalten. Der dritte Brief ist eine Alternative zur Grabung. Im freien Spiel löst der gewählte Ruf einmal pro Spieltag seine Wirkung aus. Alte bebaute Inseln erhalten Eydis als Zeitzeugin, bereits erfüllte Ziele zählen weiter. Für gemeinsame Besuche müssen beide Seiten den neuen Stand verwenden.

**Geprüft mit Godot 4.7.2 unter Windows.** `tools/check.ps1` endete mit `GODISH OK` und 1.072 PASS-Zeilen einschließlich Import, Spiellogik, UI, Speichern, Wiederherstellung, Neustart und lokalem ENet-Besuch. Kein fehlgeschlagener Prüfpunkt und kein Skript- oder Shaderfehler im Abschlusslauf. Die bekannte Meldung zum Windows-Stammzertifikatspeicher erscheint in den Headless-Prozessen weiterhin. Die Prüfroutine nimmt genau diese Meldung aus.

| Versuch | Ergebnis |
| --- | --- |
| F3 und Text | 34 vorbereitete Starts, 103 Ereignisse mit Testweg. Alle 1.103 Textpaare enthalten Deutsch und Englisch mit übereinstimmenden Platzhaltern. |
| Hungrige Eydis und Dorf und Dienste | Stupsen bleibt nach einer späteren Gabe und erneutem Laden als erste Tat erhalten. Strg beim Ablegen auf der Mühle gibt einmal fünf Sekunden Fortschritt und erhält den Arbeitsvertrag. Die Wiederholung während der Pause scheitert. |
| Stollen | Randübertritt, fremder Auftrag und doppelte Beute abgewiesen. Holzfund, Steingewinn, Übung, Angriff, Schutzlicht und Rückzug geprüft. Alarm und Glocke überstehen das Laden. Doppelte Felder und ein Bericht ohne Besatzung werden abgelehnt. |
| Urteil | Beide Rufe über Spielregeln geprüft, einschließlich Sperrzeit, erneutem Laden und späterem Ruf. Die UI verlangt Bestätigung. Nach einem Inselwechsel verschwindet die Glocke. |
| Grafik und Bedienung | Zwei erfolgreiche Vulkan-Durchläufe auf der RTX 3060 Laptop GPU mit je 71 PASS-Zeilen einschließlich Aufnahmen. C, X, Grabungsfelder, Schutzlicht, Tischruf, Rückkehr zur Insel und Klick auf die 3D-Glocke geprüft. Der Glockenkörper erhält beim Anklicken Vorrang vor überlappenden Personen. Die Screenshots zeigen 1920 × 1080. |
| Langlauf | Vier simulierte Stunden mit je zwei Küchen auf vier Inseln, je 60 Speicherprüfungen und 189 bis 193 Mahlzeiten. Das prüft den Küchenbetrieb, die Dauer der Kampagne bleibt offen. |

**Grenzen.** Die Tests verbinden echte Eingaben mit vorbereiteten Spielzuständen. Ein ununterbrochener Durchgang durch beide Kampagnenwege mit neuen Spielern steht aus. Die Mine ist eine rundenweise Karte mit 24 Feldern. Bewohner erben Anlagen aus regionalen Profilen. Geburten und Stammbäume, eine frei begehbare Unterwelt und konkurrierende Gottheiten sind weiter geplant.

## 16.12.2026 · Entwurfsprüfung für Hand, Bewohner und Schieferkrone

Der [Umbauplan](../game-design/umbau.md) und die [Siedlerlogik](../game-design/siedlerlogik.md) beschreiben die nächste Entwicklung. Spielcode, Speicherformat 11 und F3-Szenarien bleiben in diesem Schritt unverändert. Die vorgeschlagenen neuen F3-Fälle haben noch keine spielbare Umsetzung.

Der unabhängige [Versuch mit zwei Geschwistern](../game-design/geschwister.html) lässt sich lokal im Browser öffnen. Jonna erkundet den Gang, Leif hilft. Nach „Jonna hatte Pech“ helfen beide. Mit gleichem Erbe und unterschiedlichen Erlebnissen hilft Jonna, Leif erkundet. „Lange Schicht“ führt bei beiden zur Pause. In Edge wurden die Ausgangsansicht bei 1280 × 1024 sowie die Bedienung und Breite in 360 und 412 Pixel breiten Rahmen geprüft. Die Gegenproben, Zurücksetzen und Regler bestanden. Der Versuch setzt die Erwartung direkt und berechnet eine Wahl. Vererbung über Generationen und Lernen im Spiel müssen separat implementiert und geprüft werden.

Der Ausgangsstand `a3ff9dc` bestand `tools/check.ps1` mit `GODISH OK` und 1.024 PASS-Zeilen. Die bekannte Sandbox-Meldung zum Windows-Zertifikatsspeicher blieb bestehen. Der Lauf prüft das bisherige Spiel einschließlich Bedienung und lokalem Besuch. Die Zeitfenster und Abnahmewerte im neuen Entwurf sind noch keine Spielergebnisse.

## 16.12.2026 · Das erste Licht

**Spielstand 11 bleibt erhalten.** [Vom ersten Dach zum Inselbund](../game-design/fortschritt.md) ordnet die vorhandenen Freischaltungen. Die erste Etappe ist spielbar. Die persönliche Geschichte nach dem Ei, die Tierpflege als erlernter Beruf und die Fahrt zu den Salzwiesen stehen als Nächstes im Entwurf.

### Was sich beim Spielen ändert

* Nach der ersten Langhütte führt das Hauptziel zur Küche. Es zeigt fehlendes Holz und erklärt bei Bedarf, wie man es bekommt. Während des ersten Essens nennt es Koch und Gast. Wer gleich an die Küste geht, kann mit **J** das Leuchtfeuer bauen. Erst der fertige Turm bringt die beiden nautischen Werkzeuge. Die Schiffsverfolgung erscheint, sobald ein Schiff da ist.
* Die nächste Fahrt nennt den tatsächlich benötigten Stand der Sonnenaugen. Nach Essen und Heimkehr weist der Hof bereits vor der zweiten Rettung auf die erste Fütterung hin. Ein Trog ist keine Voraussetzung für die Fahrt. Für Proviant gibt es jetzt eigene Antworten aller 18 Bewohner.
* Gleichzeitige Entdeckungen stehen gemeinsam im Erfolgsbanner. Die Leiste markiert weiterhin jedes neue Werkzeug. Bei den Aufgaben unterscheidet der Dorfhinweis Zuzug und Hof vom aktuellen Hauptziel. Die Friedensroute verlangt keine Entdeckung aller Furchtwunder.

### Prüfung und Grenzen

**F3 → Szenarien → Das erste Licht** startet mit einer Hütte und genügend Vorräten. Der [Testweg](../technical/admin-and-testing.md) vergleicht Küche und frühe Seefahrt. Die Tests bauen mit echten Spielbefehlen, schalten erst nach Fertigstellung für Gastgeber und Besucher frei, retten eine Besatzung und laden danach die Insel. Ein nachgebildeter älterer Stand mit bereits bekannten Werkzeugen behält beide. Die Prüfungen decken auch fehlende Holzbündel, die erste Fütterung und das erste Ei ab.

**Gesamtlauf** mit `tools/check.ps1` endet nach Korrektur einer Typangabe in der Benachrichtigung mit `GODISH OK` und 1.024 PASS-Zeilen. Darunter sind 32 Werkstattszenarien, 92 zugeordnete Ereignisnamen, Bedienung per Tastatur und Maus, Wiederherstellung und ein lokaler ENet-Besuch mit Kurswahl und erneutem Beitritt. Keine Skript- oder Shaderfehler im abschließenden Lauf. In der Sandbox meldet Godot weiterhin den bekannten Lesefehler für den Windows-Zertifikatsspeicher. Alle 1.025 Einträge der Sprachdatei enthalten deutsche und englische Texte mit passenden Platzhaltern.

**Grafiklauf** mit Godot 4.7.2, Forward+, RTX 3060 Laptop und 1920 × 1080. 52 erfolgreiche Prüfungen mit `capture haven` einschließlich Bildschirmaufnahmen, Logbuch vor Kursfreigabe, Zielwechsel, Futterstelle und Hof. Die Aufnahmen der neuen Testszene liegen lokal in `.run/firstlight.png` und `.run/firstlight-ready.png`. Nach Sichtung wurden mehrere Belohnungen zusammengefasst. Die letzte Kürzung der Mengenangabe auf +N ist im automatischen Oberflächentest erfasst.

**Grenzen** · Der Grafiklauf benutzt eine vorbereitete Insel. Die Tests ersetzen keinen beobachteten Durchgang neuer Spieler. Tempo, Verständlichkeit über mehrere Spielstunden und die späteren Zuzugsschwellen sind weiter zu prüfen. Das neue Zielsystem berät, die vorhandenen Bauregeln und Bedingungen für Zuzug und Rettung gelten weiterhin. Bei Besuchen müssen beide Seiten denselben Werkzeugkatalog verwenden.

## 16.12.2026 · Hühnerholm und die letzte freie Matratze

**Spielstand 11** ab `208ff63`, ergänzt in `f921195`. [Spielanleitung und Freischaltungen](../game-design/huehnerholm.md) · [Versuchsaufbauten der Götterwerkstatt](../technical/admin-and-testing.md)

### Abnahme

1. **Dorf und Dienste** prüft Tragen, Absetzen, Wurf, Schichten und [Zuweisung über ein markiertes Dach](../screens/haven-map.png). Die [Arbeitskarte](../screens/haven-job.png) nennt die persönliche Vorliebe und den Effekt. Die Bevölkerung wächst auf neuen Inseln von drei auf bis zu 18 Personen. Frühere Inseln behalten ihre Bewohner und die Plätze von Yrsa und den sechs ersten Figuren.
2. **Hildes Seekarte** beginnt nach dem ersten Essen und einer Fahrt. Nach einer weiteren Rettung führt eine Landbrücke zum Hühnerholm. Der Stall bietet eine zweite Baustufe. Futter, Bindung, Eier und die nächste Fälligkeit bleiben im Spielstand erhalten.
3. **Bodenpinsel** stellt alle zwölf Palettenfelder bereit. Aufgewertete Wegabschnitte erlauben steilere Passagen. Die Wegvorschau verändert keine Höhen. Die Ernte ist zusätzlich mit der Hand und **Strg + Klick** erreichbar.
4. **Die letzte freie Matratze** bereitet die Vorgeschichte bis zur vorletzten Ankunft vor. Der Test lässt Hedda einziehen, prüft den letzten Eintrag der scrollbaren Liste und lädt einen Stand mit 18 Personen.

### Prüflauf unter Windows mit Godot 4.7.2

- `tools/check.ps1` endete mit `GODISH OK`. Die 982 PASS-Zeilen verteilen sich auf Logik, Schifffahrt, Rat, Obstgärten, Wege, Küsten, Werkstatt, Küchen, Wiederherstellung, Neustart, Bedienung und zwei lokale ENet-Instanzen. Der Lauf prüfte auch den Belag bei Übertragung und erneutem Beitritt. Die isolierte Windows-Umgebung meldete beim Start den bekannten Lesefehler für den Stammzertifikatspeicher. Es gab keine weiteren Engine-, Skript- oder Shaderfehler.
- Die Werkstatt prüfte 31 Szenarien und die Zuordnung von 92 Ereigniskennungen. Zusätzliche Ablaufprüfungen deckten Blockade und Freigabe von Betten, Umzug, Abriss, Dienstzeiten, Erlasse, Wasserlandung, Rettung, Ei, falsche Tierbindung, benachbarte Steine, Beläge, Rückgängig und Wiederholen ab. Ein Grenztest hob alle Höhenzellen auf einen Meter. Das Schiff brach über die äußere Fahrrinne auf und nahm einen Kurs zum Floß an.
- Vier einstündige Küchentests mit sechs vorbereiteten Bewohnern und zwei Küchen lieferten 189 bis 193 Essen. Pro Insel wurden 60 Speicherprüfungen ausgeführt. Diese Messung beschreibt den Küchenbetrieb. Das Spieltempo einer vollständigen Kampagne mit 18 Personen bleibt separat zu beurteilen.
- Grafiklauf `-- capture haven` mit Vulkan Forward+ auf einer RTX 3060 Laptop GPU bei 1920 × 1080. 45 PASS-Zeilen einschließlich zwölf gespeicherter Ansichten. Geprüft wurden unter anderem Klick und Ziehen, Karte, Wurf mit Schwung, acht per Maus aufgetragene Beläge, Füttern, Fahrt, Bau und die letzte Listenzeile.

### Grenzen

Die elf weiteren Figuren haben eigene Namen, Textstimmen, Vorlieben und Varianten bestehender Körpermodelle. Die nasse Landung und das Schwimmen werden lokal animiert. Die Simulation sichert sofort eine begehbare Position und sperrt den nächsten Griff vorübergehend. Das Ei wirkt als Frühstück und Beziehungsereignis. Ein separates transportierbares Ei und weitere Hoftiere mit eigener Produktion stehen aus. Hildes Weg ist lokal animiert, ihr Hofzustand wird gemeinsam übertragen. Der Gastgeber verwaltet Zuweisungen, Erlasse und Beläge. Beim Entfernen eines Wegs bleibt die modellierte Böschung bestehen. Das Hafenverfahren verlegt Ankerplatz und betroffene Flöße, ein auf offener Fahrt absichtlich eingeschlossenes Schiff kann weiterhin stranden.

## 16.12.2026 · Wald und Weide, Dorfhandwerk und Klang

**Spielstand 10** ab `480545a` mit dem [Dorfhandwerk](../game-design/dorfhandwerk.md) aus `b865531`. Autorisierte Tests starten über **GODISH.cmd**. [Wald und Weide](../game-design/wald-und-weide.md) zeigt den neuen Baukatalog, Stein, Waldpinsel, Tiere und die Steuerung. Alte Inseln werden beim Laden ergänzt. Der Generator muss seine Reihenfolge beibehalten, damit veränderte Originalobjekte zugeordnet bleiben.

### Kurze Abnahme

1. **K** zeigt Bündel und Zielkreis. Zweimal vom Boden ins Zentrum ziehen. Den ersten Ausbaupfad unter **B** verfolgen. Zwei Häuser vollenden und eines mit 6 Holz oder 3 Stein verbessern. **Q/E** drehen Neubauten und Umzüge.
2. **F3 → Szenarien** bietet 27 Testwelten. Neu sind Bündel ins Lager, Bauen und Unterricht, Yrsas Holzlieferung, Holzmangel, Volles Holzlager, Lieferweg unterbrochen und Wald und Weide. **F3 → Natur** springt zu einer Tierart. **F3 → Klang** spielt einzelne Geräusche. [Alle Testwege](../technical/admin-and-testing.md)
3. **Natur** per Maus aufklappen. Einen Baum setzen, versetzen und verwerten. Die Ablage im Dorf und das Abholverhalten der Bewohner vergleichen. Mit **P** einen Weg zur gedrehten Tür legen. Die Wirkung von Strg, Umschalt und nach Freischaltung Alt am Geländepinsel prüfen.

### Prüfung unter Windows mit Godot 4.7.2

- `tools/check.ps1` meldete **GODISH OK** mit 878 bestandenen Einzelprüfungen einschließlich Testinseln, Neustart, Wiederherstellung und zwei lokalen ENet-Instanzen. Der bekannte Hinweis zur Zertifikatssammlung des isolierten Kontos wurde vom vorhandenen Prüflauf ausgenommen. 38 Katalogwerkzeuge haben einen Testeinstieg. Beide Sprachen, sieben Werkstattseiten und zwölf HUD-Konfigurationen wurden geprüft.
- Die Szenenprüfungen benutzen Eingabeereignisse für die beiden Holzlieferungen, Unterricht, Ausbau, Versetzen, Auswahl per Mausbewegung, Baumpinsel, Greifen und Ablegen, Ernte, Gebäudedrehung und Mausfang im Flug. Die Simulation prüft abgebrochene und fortgesetzte Lieferungen, ausbleibende Wege und Yrsas Einsatz bei 20 Prozent Glut ohne verfügbares Holz. Drei Werkzeugeingaben bei 200 Prozent Stärke in drei Simulationsschritten und Rücknahme bestanden.
- Vier simulierte Stunden mit je zwei Küchen ergaben 189, 191, 190 und 193 Mahlzeiten. Je Lauf wurden 60 Speicherprüfungen durchgeführt. Die Verträglichkeit der Kosten über eine lange menschliche Partie bleibt offen.
- Zwei zusätzliche Vulkan-Läufe auf der RTX 3060 Laptop bei 1920 × 1080 ergaben 33 bestandene Prüfungen für `capture craft` und 26 für `capture wild`, einschließlich Bildausgabe. Die Nahaufnahmen führten zu einem Sichtschutz für kameranahe Felsen. Eine belastbare Bildratenmessung über lange Partien steht aus.
- Die vierzehn neuen Einzeleffekte aus `tools/score.py` haben leise Endpunkte und freie Pegelreserve. Die drei Holzanschläge dauern jeweils 104 ms. Pegel, Wiedergabe und Einstellungen wurden technisch geprüft. Ein subjektiver Hörvergleich auf Lautsprechern und Kopfhörern steht aus.

### Grenzen und Fortsetzung

Die Tierbewegungen sind lokales Ambiente, unabhängig vom Simulationszufall. Beim Laden entstehen neue Wege. Dekorativer Kies ist Teil des Bodens. Bis zu 320 zusätzliche Setzlinge und Felsen können gleichzeitig bestehen. Eingriffe in die Landschaft und persönliche Dorfaktionen bleiben beim Gastgeber. Der lokale Besuchstest prüft die vorhandene Replikation, aber keinen mehrstündigen Netzbetrieb mit maximalem Wald.

Als Nächstes [den ersten Hof](roadmap.md) mit einem einzigen wiedererkennbaren Huhn erproben. Zuerst dauerhafte Identität, Bezugsperson und Verhalten bei fehlendem Futter testen. Erst danach die Haushaltswirtschaft erweitern. Zu jedem Schritt gehören die Szenarien und die Bedienungsprüfung gemäß [Projektregel](../../AGENTS.md).

## 15.12.2026 · Götterwerkstatt und das siebte Gedeck

**Spielbar auf main** ab `94c5875`, aufbauend auf `51c0610`. Für autorisierte Tests gelten die [proprietären Bedingungen](../../LICENSE). Starte **GODISH.cmd**, öffne eine Insel und drücke **F3**. Die [Anleitung zur Werkstatt](../technical/admin-and-testing.md) erklärt Prüfpunkte, Einstellungen und Grenzen. [Yrsas Geschichte](../game-design/siebtes-gedeck.md) beginnt nach dem Küstenbund unter **M → Hain der Sieben**.

### Was sich testen lässt

* Die [Götterwerkstatt](../screens/workshop-cases.png) verwaltet eine getrennte Testinsel. Über **Inhalte** lässt sich jedes der 27 Werkzeuge einzeln freischalten oder mit passender Ausgangslage starten. Die [Werkzeugansicht](../screens/workshop-tools.png) verwendet den Spielkatalog. Die fünf Reiter unterstützen auch Zeitsteuerung von 0 bis 20×, feste Simulationsschritte, Ressourcen, Beziehungen, Bedürfnisse, Erinnerungen, Gelände und einen durchsuchbaren Verlauf.
* 20 Szenarien erschließen 67 Ereigniskennungen. Ein Szenario stellt die Ausgangslage bereit. Der Ausgang hängt weiterhin von Entscheidungen und Simulation ab. Die [Pflegepflicht](../../AGENTS.md) und die Prüfungen unter `tools/check.ps1` gehören zu jeder Erweiterung. Dynamisch zusammengesetzte Namen brauchen eine ausdrückliche Zuordnung.
* [Yrsa](../screens/yrsa.png) kommt nach einer bestätigten Reservierung und erfolgreicher Rettungsfahrt dauerhaft an Land. Vier verschiedene Tischgäste und ein Brief sind nötig. Ein Essen ohne Zehnt schaltet die freiwillige Feuerwache frei. Der Gastgeber entscheidet über die Automatik. Yrsa verwendet eine abgewandelte Version des vorhandenen Figurenmodells. Die Werkstatt nutzt die Holzrahmen, Schriften und Symbole des Spiels.

### Prüfung unter Godot 4.7.2 auf Windows

**752 erfolgreiche Einzelprüfungen** im vollständigen lokalen Lauf mit `GODISH OK`. Darin enthalten sind 143 Prüfungen in `tests/workshop.gd`, 118 in der Spielszene und 13 beim lokalen ENet-Besuch. Zusätzlich verliefen 28 Prüfungen in einem separaten Grafiklauf auf der RTX 3060 Laptop GPU bei 1920 × 1080 erfolgreich, einschließlich sieben Bildschirmaufnahmen. Die Werkzeuge und Szenarien waren bei leerem Suchfeld vollständig sichtbar. Die Layoutprüfung umfasst beide Sprachen und alle Werkzeugansichten. Bei der Textprüfung stimmten die Platzhalter der 722 deutschen und englischen Einträge überein.

* Ein erster Szenenlauf deckte einen Namenskonflikt mit dem Küchenmodell auf. `hearth.gd` ist wieder unverändert für die Küche zuständig. `seventh.gd` verwaltet die neue Geschichte. Eine weitere Korrektur sorgt dafür, dass der vorbereitete Tischruf erst nach sechs verschiedenen Gästen erfolgt.
* Eine separate, bereits erweiterte Inselkopie aus Format 7 mit zwölf Gebäuden und 54 Mahlzeiten erreichte bei zwei Fahrten alle fünf Flöße. Yrsa kam beim ersten Mal mit, erhielt eine Mahlzeit und legte auf der zweiten Fahrt Holz nach. Nach Speicherung und erneutem Laden stimmte der Zustand überein. Das Original blieb unberührt.
* Format 8 prüft Bewohnerzahl, soziale Daten und Dienststatus gemeinsam. Die Tests umfassen Abbruch, Zehnt und Teilen, eine fehlende Holzreserve sowie den Schutz gegen doppeltes Nachlegen nach dem Laden. Der lokale Besuch prüft weiterhin Berechtigungen und Wiedereinstieg. Eine vollständige siebte Geschichte in zwei verbundenen Fenstern wurde nicht manuell durchgespielt.
* Die bestehende einstündige Grundsimulation mit 36.000 Schritten benötigte in diesem Lauf rund 934 ms. Die vier Langzeittests mit je zwei Küchen erreichten 189 bis 193 Essen pro Spielstunde und je 60 erfolgreiche Speicherprüfungen. Diese Zahlen gelten für das Gründungsdorf. Der neue GPU-Lauf prüfte Bedienung und Darstellung ohne gesonderte Bildratenmessung. Im eingeschränkten Headless-Prozess blieb die bekannte Meldung zum Windows-Zertifikatsspeicher bestehen.

**Nächster Schritt** · Die [Roadmap](roadmap.md) sieht eine Holzreserve an der Windmühle und sichtbare Lieferungen vor. Heute greift die Wache auf den gemeinsamen Vorrat zu. Der Prüfpunkt lebt bis zum Verlassen der Werkstatt im Speicher. Die Verwaltung öffnet nur im lokalen Solospiel der Entwicklungsversion.

## 15.12.2026 · Der Gezeitenatlas

**Spielbar auf main** ab `8cff8ce`, aufbauend auf `0726134`. Weiterhin gelten die [proprietären Bedingungen](../../LICENSE). Starte **GODISH.cmd** und drücke auf der Insel **M**. Im Solospiel führt **F3 → Küstenausbau testen** zu einer eigenen Welt mit Holz, einer Langhütte und den vorbereiteten Dorfzielen. [Spielregeln und Bedienung](../game-design/gezeitenatlas.md) · [Karte](../screens/coast-atlas.png) · [Bauplatz](../screens/coast-cape.png) · [Küstenbund](../screens/coast-union.png)

**Fortschritt** entsteht in zwei Schritten. Das Heben einer Küste bringt nutzbare Fläche und eine neue Kraft. Ein örtliches Ziel öffnet den Weg zur folgenden Küste oder zum dauerhaften Tempobonus. Am Fuchskap zählt jedes fertige Gebäude, an der Schieferkrone eine Windmühle. Im Hain der Sieben zählen die Ernte eines Patenbaums oder ein Augenaltar. Im Atlas werden bestehende Erfolge berücksichtigt. Ein Kompass links oben zeigt die Zahl der erreichten Siedlungsziele oder den aktuellen Baufortschritt. Die Kräfte Landzunge, Baulied und Frühlese verwenden die vorhandene Werkzeugleiste und die persönlichen Schnellplätze.

### Umsetzung und Gestaltung

* `coast.gd` prüft die Voraussetzungen, erhebt einmalig Holz und vergibt die Inselziele. Der Gastgeber prüft den Zugang über das gemeinsame Wegeraster. Bei einer unterbrochenen Verbindung wird die Geländeänderung zurückgenommen. Die Navigation auf See bleibt während einer Rettungsfahrt vor einer Gebietsöffnung geschützt.
* Das Höhenfeld in `land.gd` wuchs von 97 × 97 auf 129 × 129 Stützpunkte, weiterhin in Schritten von einem halben Meter. Format 7 übernimmt ältere Inseln an denselben Weltkoordinaten. Die Prüfung vergleicht jeden der 9.409 alten Höhenwerte. Beim Aktivieren einer Welt werden die Geländemodelle erneuert, ohne die Gebäude aus dem Wegeraster zu löschen.
* Drei prozedurale Küsten mit Landbrücken, Buchten, Felsrücken und unterschiedlichem Bewuchs nutzen die vorhandenen Pflanzen- und Gebäudemodelle. Die Küste erhält einen goldenen Zielkreis am Boden und eine ergänzende Kontur über verdeckenden Ästen. Kamera, Gelände- und Wasseroberfläche, Straßenmaske, Kurse und Seekarte unterstützen die größere Fläche. Die Grafiken für Kompass, Landzunge, Baulied und Frühlese sind vier neue eigene SVG-Dateien. Die Rückmeldungen verwenden vorhandene Klänge, Partikel und Kamerabewegungen.
* Beim Nachstellen eines unzuverlässigen Strg-Klicks auf einen Weg verfehlten 70 von 1.200 Strahlen die Geländeoberfläche an Dreieckskanten. Ein leerer Treffer wird nun mit einem minimal versetzten Strahl überprüft, bevor die Wasserfläche als Ziel gilt. Beim gleichen Versuch blieben alle 1.200 Messungen unter drei Millimetern Abweichung. Die automatische Szenenprüfung kontrolliert sechs Positionen aus jeweils 200 Blickrichtungen mit drei Zentimetern Toleranz sowie Bearbeiten und Löschen des Wegs.

### Tests und Grenzen

**Godot 4.7.2 unter Windows** · `tools/check.ps1` endete mit **GODISH OK**. 588 erfolgreiche Einzelprüfungen im lokalen Lauf, davon 62 Küstenprüfungen, 97 in der Spielszene und 13 im lokalen ENet-Besuch. Einzelne ältere Spielstände für optionale Tests sind nur lokal vorhanden. Der eingeschränkte Headless-Prozess meldete weiterhin fehlenden Zugriff auf den Windows-Zertifikatsspeicher.

* Auf sieben unbebauten Testinseln kamen nach allen drei Hebungen rund 582 bis 624 Quadratmeter begehbares Land hinzu. Gezählt wurden begehbare Rasterzellen zu je 0,25 m². Hänge, Postinseln, Bebauung und eigene Eingriffe beeinflussen, welcher Teil davon sich als Baugrund eignet. Auf allen sieben Karten waren die drei Ortsmitten bebaubar, ein äußerer Weg und eine Fahrt mit drei Flößen möglich.
* Eine separate Kopie einer bestehenden Insel durchlief alle drei Siedlungsziele über den Bauweg, wurde gespeichert und erneut geladen. Anschließend erreichte der Segler in zwei weiteren Fahrten alle fünf Flöße und kehrte jeweils nach Hause zurück. In einem zweiten Durchlauf wurde eine Patenschaft vergeben, ein Baum im Hain gepflanzt und der Küstenbund durch Frühlese erreicht. Eine eigene Prüfung deckt den Ernteweg mit einem veredelten Baum ab.
* **92 erfolgreiche Prüfungen im separaten Grafiklauf** mit Vulkan Forward+, RTX 3060 Laptop GPU und deaktiviertem VSync. Die Kamera am Schiff erreichte bei 1920 × 1080 über 300 Bilder durchschnittlich 224,1 Bilder/s. Die mittlere Bildzeit lag bei 4,46 ms, das 95. Perzentil bei 4,93 ms und der höchste Wert bei 5,18 ms. Am Ende wurden 372 Zeichenaufrufe und rund 305 MiB Grafikspeicher gemeldet. Die Messung lief parallel zu Headless-Prüfungen. Für die Leistung bei großer Bevölkerung stehen Messungen noch aus.

**Grenzen und nächster Schritt** · Die drei Küsten erweitern dieselbe Insel mit sechs Bewohnern und gemeinsamem Vorrat. Getrennte Siedlungen, Zuzug und die Geschichte um das siebte Gedeck sind geplant. Vor weiterem Wachstum sollen Spieltests zeigen, ob die zusätzlichen Laufwege und der Küstenbonus im Alltag gut zusammenspielen.

## 15.12.2026 · Die Gerüchteküche und sichere Spielstände

Auf `main` bauen die Spielstände ab `f5cecd8` und das Dorfleben ab `7461889` auf `87218c6` auf. [Proprietäre Lizenz für autorisierte Tests und Entwicklung](../../LICENSE) · [Anleitung und Regeln](../game-design/geruechtekueche.md) · [Entscheidungen](decisions.md) · [Roadmap](roadmap.md)

**Start** über `GODISH.cmd` mit Godot 4.7.2 in `_engine`. Bei einem frischen Klon lässt sich `game/project.godot` direkt im Editor importieren und mit F5 starten. Auf der Insel öffnet **L** das Dorfleben, **I** das Inselvolk. Unter **F3 → Gerüchteküche testen** lässt sich im Solospiel eine isolierte Testinsel mit allen vier Tischordnungen öffnen. Im Labor bleibt Speichern gesperrt.

**Spielbar** sind ein optionaler Küchenausbau an einzelnen Langhütten, das Holen und Teilen von Obst, sechs unterschiedliche Verhaltensweisen, persönliche Reaktionen auf Zeugenschaft, Kochpraxis und ein Tischruf für ausgewählte Paare. Die Beziehung zwischen zwei Menschen hat zwei Richtungen. Die Chronik zeigt an, wer wem etwas übel nimmt. Ein strenger Zehnt belohnt die Gottheit, während der Koch den Groll abbekommt. **Bewohner → Tischruf** wird nach sechs verschiedenen Gästen verfügbar. Zwei Klicks wählen Koch und Gast, danach ist die Hand wieder aktiv.

[Aufnahme am Herd](../screens/life-kitchen.png) · [Chronik und Auswahl](../screens/life-chronicle.png) · [Persönliche Beziehungen](../screens/life-person.png) · [Kräfte](../screens/ui-powers.png)

### Start, Speichern und Beenden

Der Import im Startskript hat ein eigenes Editorprofil unter `.run/importer`. Anschließend gilt wieder das normale Spielerprofil. Die globalen Editoreinstellungen bleiben unverändert. Ein direkter Editorstart verwendet weiterhin das globale Profil.

In älteren Spielständen konnte die Addition gerundeter Teilwerte einen Mittelwert minimal über 100 ergeben. Die Berechnung in `belief.gd` summiert jetzt vor dem Teilen. `archive.gd` toleriert beim Lesen der drei abgeleiteten Werte bis zu 0,0000000001 Punkte Überhang und berechnet sie aus den persönlichen Beziehungen neu. Die Obergrenze für Essenz bleibt strikt. Die Ausrichtung des Schiffs bleibt auch nach vielen Drehungen im gültigen Winkelbereich.

Eine gültige neuere Zwischenfassung derselben Insel erscheint als **Neueren Spielstand fortsetzen**. **F5** übernimmt sie. Der nächste reguläre Speichervorgang prüft den Zustand vor dem Schreiben und liest die neue Datei vor dem Ersetzen zurück. Die bisherige gültige Hauptdatei wird als Sicherung erhalten. Bei einem Fehler im Pausenmenü oder beim Schließen kann man den Versuch wiederholen, zum Spiel zurückkehren oder ausdrücklich ohne Speichern gehen. Beim Verwerfen gehen Änderungen seit der letzten erfolgreichen Speicherung verloren.

### Aufbau und Gestaltung

* `village.gd` plant auf Inselzeit, reserviert Zutaten und Personen und wertet Begegnungen aus. `mind.gd` verwendet dieselben Wege wie für andere Aufträge. Bei wiederholten Fehlschlägen versucht ein Spaziergänger ein nahes Ziel und legt eine Pause ein. Der frühere Sprung zur Inselmitte entfällt.
* Das Objektlimit berücksichtigt getragene Zutaten. Bei Panik, Abbruch oder Abriss wird eine bereits geholte Frucht wieder abgelegt. Das Wegeraster berücksichtigt den Tresen auch nach Geländeänderungen und beim lokalen Besuch. Ein Gast kann keine Küchenregeln ändern.
* Format 6 übernimmt Formate 1 bis 5 schrittweise. Es speichert Beziehungen, letzte Ereignisse, Einladung, Zeiten und laufende Küchenaufträge. Alte Langhütten behalten ihre Funktion. Die Eigentümer entscheiden einzeln über den Ausbau.
* `hearth.gd` erzeugt einen eigenen 3D-Anbau mit Holztresen, gestreiftem Dach, Kessel, Obst, Laterne, wechselndem Licht und Dampf bei Betrieb in der höheren Darstellung. `stage.gd` zeigt die getragene Zutat und Armbewegungen der vorhandenen Figuren. Die Buchseite in `interface/village_page.gd` verwendet die Holzrahmen und das eigene neue Symbol `art/kitchen.svg`. Keine neuen externen Modelle, Schriftarten oder Tonquellen.

### Prüfungen unter Windows mit Godot 4.7.2

`tools/check.ps1` endete mit **GODISH OK**. 511 erfolgreiche Einzelprüfungen im lokalen Lauf, einschließlich optionaler Prüfungen an separat gesicherten alten Inseln. Ein frischer Klon enthält keine persönlichen Spielstände. Der Start über das Startskript mit isoliertem Testprofil bestand den Wiederherstellungslauf zusätzlich ohne Parse-Fehler. Im eingeschränkten Windows-Konto meldete Godot bei Headless-Läufen weiterhin fehlenden Zugriff auf den Zertifikatsspeicher.

| Prüfung | Erfolge |
| --- | ---: |
| Grundlogik und Neustart | 57 + 2 |
| Sturmwacht, Inselrat und Kernrecht | 62 + 84 + 79 |
| Wege, Lichtgestalt und Versorgung | 81 |
| Dorfleben samt vier Langläufen | 38 |
| Wiederherstellung, Grenzwerte und Beenden bei simuliertem Speicherfehler | 13 |
| Spielszene einschließlich Einladungen per Mausklick | 83 |
| Lokaler ENet-Gast und Gastgeber | 10 + 2 |

In zehn Minuten mit einer Küche gelangen 17 gemeinsame Essen mit sechs verschiedenen Gästen. In einer frühen Fassung blieb ein häufiger Koch ohne eigene Einladung. Seit der Korrektur genügt für den ersten Besuch ein kleinerer Appetit. Überflutung, erneute Freigabe des Wegs, Abriss bei vollem Objektbestand, Unterbrechung und Laden bei laufender Lieferung wurden getrennt geprüft.

Vier weitere Inseln liefen jeweils eine simulierte Stunde mit zwei Küchen. Je 60 Stichproben prüften die Wiederherstellung und begehbare Standorte der Bewohner. Alle 240 bestanden. Die folgenden Zeiten laufen ab Inselgründung, einschließlich der Bauphase mit vorgegebenen Vorräten und Kontakten.

| Testinsel | Essen | Tischruf nach Spielsekunden |
| --- | ---: | ---: |
| 1 | 189 | 165,4 |
| 73 | 191 | 188,5 |
| 9103 | 190 | 175,3 |
| 9999999 | 193 | 194,0 |

**Separater Grafiklauf** mit Vulkan Forward+, RTX 3060 Laptop GPU, deaktiviertem VSync und 1920 × 1080. 82 Prüfungen, darunter Bildschirmränder bei vier Fenstergrößen, beide Sprachen, Aufnahmen aus dem Spiel und beide Klicks für den Tischruf. In der 300-Bilder-Kamerafahrt beim Schiff wurden durchschnittlich 221,7 Bilder/s gemessen. Mittlere Bildzeit 4,51 ms, 95. Perzentil 5,01 ms, Maximum 5,30 ms. Am Ende 342 Zeichenaufrufe und rund 304 MiB gemeldeter Grafikspeicher. Parallel liefen Headless-Tests. Diese kurze Szene erlaubt keine Aussage zur Last großer Siedlungen.

**Offen** bleiben Tests mit unangeleiteten Spielern, das langfristige Verhältnis von Opferbrot zu Zehnt, große Bevölkerungen, dauerhafte Familienchroniken, automatisierte Lager und die geplante Geschichte „Das leere Gedeck“. Die persönliche Erinnerung ist bisher auf aktuelle Beziehungen, Erfahrungswerte und eine kurze Chronik begrenzt. Besuche sind weiterhin auf einen lokalen Gast beschränkt.

## 15.12.2026 · Lichtgestalt und Lebenswege

Spielcode auf `main` ab `79cc151`, aufbauend auf `de80d42`. Weiterhin gelten die [proprietären Bedingungen](../../LICENSE) für autorisierte Tests und Entwicklung. Start über **GODISH.cmd**. [Spielanleitung und Freischaltungen](../game-design/lebenswege.md) · [Kernrecht und Proviant](../game-design/kernrecht.md) · [Bedienung](../technical/oberflaeche.md)

**Spielbar** sind der Wechsel zwischen zwei Leisten, Zielverfolgung im Inselrat, ein Abbruch mit der Kamerataste, zwei Wegmaterialien, Geländeregler mit Höhengitter, Veredelung, Versorgung und der Flug als Lichtgestalt. **F3 → Versorgungsfahrt und Steinweg testen** lädt im Solotest eine Insel mit Turm, Weg, Baum und einer Kiste. Die sechs Paten haben unterschiedliche Rückmeldungen. Längere persönliche Geschichten und Entscheidungen über die Verteilung von Obst im Rat bleiben Entwürfe.

[Flug durch das Dorf](../screens/bar-flight.png) · [Schären](../screens/bar-sea.png) · [Nacht](../screens/bar-night.png) · [Weggriffe](../screens/bar-path.png) · [Höhengitter](../screens/bar-brush.png) · [Versorgungsfahrt](../screens/bar-supply.png)

### Technik und Gestaltung

* `roads.gd` hält einen eigenen A*-Planer für den Wegebau und überträgt die Laufkosten ins gemeinsame Raster für Bewohner und Kurier. Die Vorschau und die Materialmaske nutzen dieselbe gerundete Linie. Wiederverwendbare Pinsel malen Erde und Pflaster für `earth.gdshader`. Unveränderte Verläufe und Materialien lassen die Maske bestehen.
* `interface/works.gd` steuert Entwürfe und Regler. `land.plan` liefert die Vorschau und die tatsächlichen Höhen. Bei einer lokalen Bearbeitung folgen Mesh, Kollision und Pflanzen dem betroffenen Bereich. Bei geänderten Wegverläufen oder Standorten werden die Pflanzengruppen erneut aufgebaut. Das See-Raster wird bei einer Geländerevision und aktiver Schifffahrt weiterhin vollständig geprüft.
* `watch.gd` begrenzt Beschleunigung und Drehung, liest voraus und rundet Kurven innerhalb freier Zellen. `sailing_motion.gd` interpoliert zwischen den Simulationsschritten. Schiff, Kielwasser und Verfolgung teilen dieselbe Position.
* `spirit.gd` animiert Auge, Lichtringe, Partikel und Umgebungslicht. Bewohner verwenden vorhandene Gesten für Gruß, Gebet, Freude und Flucht. `skerries.gd` erzeugt zwei entfernte Felszüge, `vault.gdshader` zeichnet Himmel, Wolken, Sonne, Mond und Sterne. Hinzu kommen fünf eigene SVG-Symbole. Die bisherigen Figuren und Gebäude bleiben erhalten.
* Format 5 speichert Weggriffe, Materialien, Veredelung, Herkunft der Vorräte, Ladung und Schiffstempo. Formate 1 bis 4 werden beim Lesen schrittweise übernommen. Karten und Spielregeln bleiben beim Gastgeber. Der Gast bekommt eine eigene Freigabe für Wege, für persönliche Begegnungen gilt das Handrecht. Übergänge zwischen unterschiedlichen Spielversionen im selben Besuch sind ausgeschlossen.

### Prüfungen des aktuellen Stands

**Windows, Godot 4.7.2, 15.12.2026** · `tools/check.ps1` endete mit `GODISH OK`. 451 erfolgreiche Einzelprüfungen im Lauf einschließlich lokaler älterer Spielstände. Die Anzahl kann bei einem neuen Klon ohne diese Dateien abweichen. Die Meldung zum Zertifikatsspeicher unter dem eingeschränkten Windows-Konto trat beim Headless-Start erneut auf.

| Lauf | Erfolgreiche Prüfungen |
| --- | --- |
| Logik und Neustart | 57 und 2 |
| Sturmwacht, Inselrat und Kernrecht | 62, 84 und 79 |
| Wege, Lichtgestalt und Proviant | 81 einschließlich einer vorhandenen Datei aus Format 4, Flutung und Wiederherstellung auf drei Inseln, Rückruf, Versorgung und Rückkehr |
| Spielszene | 76 einschließlich Doppelmarkierung von Zielen, Pinselwechsel, Abbruch, Ziehen und Löschen von Wegpunkten, Bewohnerziel im Flug und Testfahrt |
| Zwei lokale ENet-Prozesse | 2 auf dem Gastgeber und 8 beim Gast, einschließlich Wegbau, Rückkehr und Rechteentzug |

**Grafiklauf** mit `GODISH.cmd --resolution 1920x1080 --disable-vsync --quit-after 1500 -- capture` und 82 erfolgreichen Prüfungen. Popup und Versorgungstafel lagen bei 1280 × 720, 1280 × 960, 1600 × 720 und 1920 × 1080 innerhalb des Bilds. Das Prüfskript bewegt die Kamera und bedient das Spiel über Eingaben und direkte Testbefehle. Die Aufnahmen stammen aus Godot. Bei der Aufnahme der Pinselvorschau wird die Zeigerposition für das Bild festgehalten.

Auf der RTX 3060 Laptop mit Vulkan Forward+, SSAO, Schatten und 2× MSAA erreichte die abschließende Kamerafahrt über 300 Bilder auf See **178,52 FPS** bei bestätigten 1920 × 1080. Mittelwert 5,60 ms, 95. Perzentil 6,65 ms, Maximum 7,02 ms. Am Ende 336 Zeichenaufrufe, 119,07 MiB statischer Speicher und 303,43 MiB gemeldeter Grafikspeicher. Der kurze Schwenk misst weder laufendes Terraforming noch einen Langzeittest mit vielen Wegen.

**Grenzen** · Der Flug schützt vor Gelände und weicht Gebäuden näherungsweise aus. Felsen, Zweige und Personen können die Kamera kurz verdecken. Entfernte Schären sind Kulisse. Die Simulation nutzt ein Raster und zehn Schritte pro Sekunde. Die Versorgungsfahrt ist eine Option der bestehenden Sturmwacht. Weitere Schiffe, vollständig freie Tastenbelegung und ein öffentlicher Server stehen aus. Die Motivation über mehrere Abende und die wahrgenommene Qualität der Steuerung brauchen menschliche Spieltests.

### Vergleich vom Vortag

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
| Alt kurz antippen, V | Leiste wechseln, Flug ein- oder ausschalten |
| Rechts klicken, rechts ziehen, Rad | Werkzeug abwählen, Blick drehen, Zoom oder Flugtempo |
| Strg + Klick im Wegwerkzeug, Enter, Entf | Bestehenden Weg öffnen, bestätigen, entfernen |
| Strg + Z oder Y im Geländewerkzeug | Rückgängig oder wiederherstellen als Gastgeber |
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
| archive.gd | Version 5 mit Übernahme der Versionen 1 bis 4, vollständige Höhen, Spielzustand und Zufallsgenerator. Temporäre Datei schreiben, rücklesen, gültigen Vorgänger kopieren, umbenennen |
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
3. Wechsel von Gelände, Hausbau und Save unter Last profilieren. Die Welt hält alle Chunks im Speicher. Mesh und Kollision aktualisieren lokale Bereiche, Pflanzen sind in Bereiche unterteilt. Die Kosten einer Umleitung bei 32 bestehenden Wegen gezielt messen.
4. Audioübergänge, Wetter, fortgeschrittene Animation, Pfadverhalten an Dekorationen, frei belegbare Einzeltasten, kombinierte Schreinvariante und Textprüfung vertiefen. Werkstatt um Paketbearbeitung samt Diff, Balanceregler, Verlauf und Übersetzungsprüfung erweitern. Profilierte Langzeittests des vollständigen Koop-Spielablaufs fehlen.
5. Später weitere Regionen, verifizierte Spieleridentitäten, Einladungen und granulare Rechte umsetzen. Pantheons, Abenteuer und beide Arten von Megaprojekten bleiben entsprechend der Roadmap Zukunftsthemen. Kein öffentlicher Serverbetrieb oder veröffentlichter Windows-Export.

Git enthält die Generatoren und kleinen Laufzeitdateien direkt. Engine, Caches, lokale Vorgaben, Git-Sicherung und Messzwischenstände sind ausgeschlossen. Die Versionsfolge ist über `git log` nachvollziehbar. Der Stand des letzten Abgleichs ist mit `git status -sb` und `git rev-parse origin/main` prüfbar.
