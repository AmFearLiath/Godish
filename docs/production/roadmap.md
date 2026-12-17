# Roadmap – vertikale, testbare Meilensteine

**Stand 17.12.2026** · [Geweih und Krone](../game-design/brack-und-monument.md) führt Brack und den frei platzierbaren Monumentbau ein. Für weitere Entscheidungen gehören Handlung, Kosten, sichtbare Folgen und ein eigener Testweg für beide Richtungen zum Entwurf. Die nächste Verbindung zwischen Bewohnern und Unterwelt soll aus Lehrlingen und Vorarbeitern entstehen.

**Stand 16.12.2026** · [Die letzte Glocke](../game-design/die-letzte-glocke.md) verbindet die ersten Begegnungen, das Dorf, die Rettung, den Stollen und die Schneckenpost mit einem bleibenden Urteil. [Hühnerholm](../game-design/huehnerholm.md) bleibt freiwillig. Die [Götterwerkstatt](../technical/admin-and-testing.md) begleitet jeden Schritt mit einem eigenen Testweg.

**Nächster Versuch** · Zwei Spieler sollen unabhängig voneinander vom ersten Zeichen bis zum Urteil kommen. Einer sucht die Glocke unter Tage, der andere folgt der Post. Beobachte, wo sie zum ersten Mal Hilfe brauchen und ob sie ohne Erklärung sagen können, wer ihre erste Tat gesehen hat. Danach soll die erste erfahrene Bergarbeiterin eine zweite Person einlernen können. Das schafft einen Anlass, eine Beziehung zu pflegen, bevor weitere Berufe hinzukommen.

## Längerfristiger Ausbau aus dem [Umbauplan](../game-design/umbau.md)

1. **Das erste Licht** ordnet die ersten Freischaltungen. Das Leuchtfeuer gibt die Navigation frei. Hauptziel, Dorf und Inselrat erklären unterschiedliche Aufgaben. Der nächste Test mit neuen Spielern soll zeigen, ob sie den Weg vom ersten Holz bis zur Rettungsfahrt selbst finden.
2. **Hand und Bewohner** vereinheitlichen Greifen, Ablegen, Werfen und Probeschicht. [Veranlagung und Lernen](../game-design/siedlerlogik.md) beginnen bei den Gründern. Der Fall Bettwäsche prüft, ob die Beteiligten sich nach einem Umzug und nach dem Laden an die Folgen einer Entscheidung erinnern.
3. **Wem gehört der Apfel?** testet den lernenden Moorhirsch Brack. Die erste Übung unterscheidet einen Menschen von seinem Wohnort. Ein Zeuge kann der Küche daraus einen Brauch vorschlagen. [Was du vormachst, wird Religion](../game-design/goettertier.md) beschreibt die neue Richtung und ihre Abnahme.
4. **Hof und Tierpflege** verbinden die Futterstelle mit den Reserven der Küche. Sichtbare Wege, freiwillige Handarbeit und eine verlässliche Bezugsperson kommen vor der nächsten Nutztierart.
5. **Spezialisierte Berufe** entstehen aus geleisteter Arbeit. Die Lehrhalle macht daraus eine Wahl. Tierpflege, Küche, Wegebau und Lotsendienst übernehmen jeweils eine konkrete Routine.
6. **Unter der Schieferkrone** gibt es bereits Funde, Angriffe und Rückzug auf der Karte. Als Nächstes sollen sichtbare Träger die Schichten mit der Logistik im Dorf verbinden.
7. **Salzwiesen** beginnen mit einem Proviantkorb und einer gestrandeten Schäferin. Bei der nächsten Flut konkurriert der Spieler mit einer anderen Gottheit um die Zukunft des Salzdorfs.
8. **Inselbund und freies Weiterspielen** brauchen Lasttests, örtliche Suche, abgestufte Simulation und die Übernahme älterer Spielstände. Die bisher angedachten 60–80 Stunden Hauptgeschichte und mindestens 120 Stunden mit Nebengeschichten sind langfristige Inhaltsziele. Es gibt bisher keine entsprechende Spielzeitmessung.

**Grundplanung vom 13.12.2026** · P0 bis P5 sind im spielbaren Entwicklungsstand unterschiedlich weit umgesetzt. Die folgenden Punkte sind Abnahmekriterien. Der [aktuelle Bericht](spielstand.md) trennt geprüfte Funktionen und offene Arbeit.

## P0: Technische Grundlage
- Godot-Version festlegen, Godot-Projekt initialisieren.
- Game-Core mit klaren Modulgrenzen, Registry/Event-System aufbauen.
- Mehrsprachigkeit (`de`, `en`) integrieren.
- Savegame-Schema v1 und Welt-ID vorbereiten.
- God Mode in Minimalversion: Overlay, Debuglog, Testkommando, Zeitskala.
- Lokaler autoritativer Host als gemeinsamer Pfad für Solo und Netzwerkbetrieb.
- Zwei Instanzen kommunizieren und führen eine autorisierte Testaktion konsistent aus.

**Abnahme:** Godot-Projekt startet; beide Sprachen wechseln im laufenden UI; ein Testkommando wird lokal und über Netzwerk gültig ausgeführt; ein Zustand kann gespeichert/geladen werden.

## P1: Formbare wunderschöne Insel
- Seedbasierte kleine 3D-Insel, Startbiome und validierte Spawnzone.
- Agent erstellt eigene Assetpipeline und eine spielbare visuelle Referenzszene gemäß Art Direction; Profiling und dokumentierte Qualitätsabnahme vor Ausweitung des Inhaltsumfangs.
- Kamera, Wasserdarstellung, professionelle Lichtinszenierung, eigene hochwertige Vegetation, Soundambience.
- Terraforming: Heben, Senken, Glätten inklusive Brush-Vorschau.
- Collision, Navigation und veränderte Meshbereiche aktualisieren.
- Admin: Seed, Werkzeugwerte und Terrain-Inspector.
- Persistenz und Zwei-Client-Synchronisation für Terraindeltas.

**Abnahme:** Zwei Spieler können dieselbe kleine Insel sehen und jeweils verändern; Änderungen sind sichtbar, begehbar und nach Neustart erhalten.

## P2: Erste lebendige Mythlets
- 5–10 eigenständig gestaltete Charaktere mit Varianten und einem kleinen, professionell ausgearbeiteten Animationsrepertoire.
- Hunger/Energie/Sicherheit, begrenzte Persönlichkeitsunterschiede.
- Erkunden, Sammeln, Essen, Ruhen, einfache Baureaktion.
- Hütte, Lager, Schrein – nur minimal notwendige Bauabläufe.
- Inspector mit aktuellem Ziel/Entscheidungsgrund.
- Erste direkte Nahrungsgabe.

**Abnahme:** Ein Spieler kann ohne Debugtools einen Bewohner gezielt beeinflussen, eine sichtbare Reaktion beobachten und ein einfaches Bauereignis auslösen.

## P3: Der erste Gott
- Wahrnehmungsereignisse/Respekt/Angst/Glaube und getrennte Essenz.
- Zwei erste Freischaltungen: Fruchtsegen (Respekt), Schreckensimpuls (Angst); beide Pfade aus demselben Seed testen.
- Persönliche Aura, lokale Resonanz, zwei Reaktionssets und Schreinvarianten; Wechsel der Identität und Wiedergutmachung.
- Eindeutiges Effektfeedback und verständliche Anleitung.
- Balancing-Editor für wenige Kernparameter.
- Erste humorvolle Missverständnis-Reaktion.

**Abnahme:** Vom ersten Kontakt bis zur ersten göttlichen Fähigkeit existiert für beide Pfade ein zusammenhängender, spaßiger Spielabschnitt; Wechsel, Save/Load und visuelle Unterschiede sind nachgewiesen.

## P4: Koop konsolidieren
- Synchronisierte Wesen, Aktionen, Wunder und Terrain.
- Einladung, lesender Besuch und explizite Mitbaurechte; Entzug und konkurrierende Aktionen testen.
- Join/Rejoin, Snapshot, Autorisierungs- und Sprachtests.
- World-Host-Berechtigungen und Admin-Audit.

**Abnahme:** Mindestens zwei Clients spielen denselben P3-Loop ohne divergenten Weltzustand.

## P5: Erster vertikaler Spielstand
- Kleine, geschlossene Einführungssession.
- Balancing, Audiofeedback, Animationen und visuelle Identität schärfen.
- Lokalisierung und Adminfunktionen vollständig für den tatsächlich vorhandenen Umfang.
- Save/Load, Multiplayer und Terrain-Replay-Regression.
- Spieltest: neue Spieler verstehen Interaktion und probieren freiwillig weiter.

**Abnahme:** Ein kompakter, vorzeigbarer Vertical Slice, der seine Kernidee ohne lange Erklärtexte beweist.

## Priorisierung
**Must:** drei Terrainbrushes, Bewohnerreaktion, je eine erste Freischaltung für Respekt und Angst, funktionierende Admin-/L10n-/Netzwerkbasis.
**Should:** kleine Bausystemreaktion, leichtes Wettersystem, mehrere Charaktervarianten.
**Later:** komplexe Mythologie, Tiere/Ökosysteme, Wirtschaft, Diplomatie, besondere Inselgeometrie, ausgedehnte Serverwelten.

## Anti-Overengineering-Regel
Kein neues abstraktes Framework, wenn ein einzelnes stabiles Modul oder eine konkrete Schnittstelle reicht. Sobald ein System ein zweites Mal erweitert werden muss, Schnittstelle prüfen; nicht prophylaktisch Dutzende ungenutzte Optionen implementieren.

## Nach P5: Vernetzte Welten
P6: Erkundungsregionen und persistentes Streaming. P7: Freunde, Einladungen, öffentliches Weltverzeichnis mit Leserechten und Moderation. P8: Clans und gemeinsame Ziele. P9: erste kleine Eventinstanz mit Mythlets, anschließend Dungeons und Bosskämpfe. Hosting, Authentifizierung und Online-Integrität vor öffentlichem Betrieb entscheiden. Keine dieser Erweiterungen blockiert den Solo-Vertical-Slice.

## Göttliche Megaprojekte und individuelle Megabauwerke
Siehe [Pantheon Wonders](../game-design/pantheon-wonders.md). Seltene Weltevents aktivieren ein Megaprojekt; der erste bestätigte Abschluss durch Clan oder Einzelspieler gewinnt das dauerhafte Gebäude als Clanzentrale bzw. persönliches Gebäude. Individuelle Megabauwerke bleiben nicht kompetitive Langzeitprojekte. Wettbewerbskategorien, Frequenz und Nebenbelohnungen sind Vorschläge; Umsetzung nach Clan-/Eventbasis und Online-Integritätsprüfung, kein MVP-Blocker.

## Modulare Erweiterungen
Siehe [Modular Expansion & Content Studio](../technical/modular-expansion.md). Internes Basispaket, typisierte Definitionen und Handler, stabile IDs, validierte Abhängigkeiten, getrennte Testdaten. P3-Erweiterungstest mit zweitem Contentpaket ohne Kerncodeänderung; keine externe Mod-Plattform im MVP.

## Verbindliche kreative Identität
Siehe [Beautiful Madness – Creative Identity](../game-design/creative-identity.md). Visuell witzig, grafisch atemberaubend, eigenständiger bissiger/schwarzer Humor und durchgängiger Stil sind verbindliche Qualitätsanforderungen für Grundspiel und alle Erweiterungen. Art Bible und Humor Bible konkretisieren die gemeinsame Identität; spielbare Referenzszene und kreative Qualitätsprüfung sind erforderlich. Gute und böse Ausprägungen bleiben Teil derselben Formensprache. Konkrete Stilparameter und Altersfreigabe bleiben offen.
