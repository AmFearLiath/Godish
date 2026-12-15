# Roadmap – vertikale, testbare Meilensteine

**Stand 15.12.2026** · [Das siebte Gedeck](../game-design/siebtes-gedeck.md) führt vom [Gezeitenatlas](../game-design/gezeitenatlas.md) über die [Gerüchteküche](../game-design/geruechtekueche.md) und die Schneckenpost zur ersten dauerhaften Zuwanderung. Yrsa übernimmt auf Wunsch eine begrenzte Feuerwache. Neue Mechaniken erhalten ab sofort im selben Schritt einen spielbaren Einstieg in der [Götterwerkstatt](../technical/admin-and-testing.md).

1. **Eine Reserve für die nächste Fahrt** soll das erste dezentrale Lager an einer bestehenden Mühle ermöglichen. Nach der ersten automatischen Feuerladung wird sichtbar, wie viel Holz beim Bau fehlt. Der Spieler entscheidet, ob die nächste Ladung für die Rettung reserviert bleibt oder für einen Neubau freigegeben wird. Die Bewohner sollen sie auf vorhandenen Wegen tragen. Ziel des ersten Versuchs ist, dass Spieler den Grund für eine Lieferverzögerung ohne Nachschlagen erkennen. Die Werkstatt braucht dafür einen Engpass, einen abgeschnittenen Weg und ein Vergleichsszenario mit voller Reserve.
2. **Speicher und Haushalte** sollen auf Wunsch Vorräte schützen. Wege und Lieferungen entstehen automatisch. Ein Assistent darf nach einer einfachen Vorgabe Aufgaben übernehmen. Engpässe müssen am betroffenen Ort lesbar sein. Parallel sollen Bewohner ohne ständige Eingriffe Nahrung, Schlaf und gegenseitige Hilfe organisieren.
3. **Familien und Feste** sollen Gastgeber, Rivalen und Nachkommen über mehrere Geschichten miteinander verbinden. Ein Eingriff bei einem persönlichen Ereignis prägt die Beteiligten und anwesende Zeugen. Erzählenswerte Erinnerungen brauchen eine dauerhafte Auswahl über die kurze Chronik hinaus.
4. **Siedlungen und Epochen** brauchen Lasttests, örtliche Suche, abgestufte Simulation, robuste Wege und nachvollziehbare Übernahme alter Spielstände. Neue Baustile, Berufe, Schiffe, Maschinen und Produktionsketten werden pro Ort gewählt. Alte Häuser und Identitäten bleiben spielbar. Die spätere Wirtschaft soll mehrere Inseln verbinden.
5. **Geschichtenabschluss und freies Weiterspielen** sollen dieselbe fortbestehende Welt nutzen. Entwurfsziel sind 60–80 Stunden Hauptgeschichte und insgesamt mindestens 120 Stunden mit optionalen Geschichten. Diese Größen sind langfristige Inhaltsziele. Für den heutigen Stand gibt es keine solche Spielzeitmessung. Vor jedem Ausbau prüfen wir, ob sich echte Entscheidungen und andere Verläufe ergeben. Wartezeiten zählen dabei nicht als zusätzlicher Inhalt.

**Voriger Schritt** · [Lichtgestalt und Lebenswege](../game-design/lebenswege.md) verbindet Dorfwege, Gelände, Forschung, Flug und erste Versorgungstörns. Als Nächstes sollen Erstspieler eine Abkürzung, einen Ernteeinsatz und eine Rückkehr selbst entdecken. Das Ergebnis entscheidet über die Erweiterung der persönlichen Geschichten im Rat.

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
