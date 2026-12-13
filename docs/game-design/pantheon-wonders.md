# Pantheon Wonders – gemeinsame göttliche Megaprojekte

## Festgelegtes Ziel
Zwei getrennte Systeme: Göttliche Megaprojekte sind seltene Weltevent-Wettbewerbe. Während des Events wird ein Projekt aktiviert; der zuerst fertigstellende Clan oder Einzelspieler erhält das Bauwerk dauerhaft als Clanzentrale beziehungsweise persönliches Gebäude. Individuelle Megabauwerke bleiben als reguläre, nicht kompetitive Langzeitbauprojekte verfügbar. Beide zeigen sichtbaren Baufortschritt. Persönliche Welten bleiben unabhängig.

## Individuelle Megabauwerke – regulärer Designvorschlag
Ein gemeinsamer Bauplatz in der Clanwelt mit sichtbaren, persistenten Baustufen und modularen eigenen Premium-Assets. Fundament, Rohbau, Ausbau, Vollendung, Aktivierung. Mythlets transportieren und montieren sichtbar Bauteile; keine vollständige Baustellensimulation. Fortschritt wird durch bestätigte Beiträge und Bauaufgaben bestimmt, nicht allein durch einen Timer. Jede abgeschlossene Teilaufgabe erzeugt erkennbare Geometrie, Animation oder Effekt. Öffentliche Besichtigung bei Freigabe, ohne Änderungsrechte.

Beispiele: Worldroot (Weltenbaum mit Inseln), Eternal Spire (Turm über Wolken), Celestial Engine (kosmische Maschine), Throne of Dread (Zitadelle), Ascended Kingdom (schwebende Stadt). Namen und konkrete Entwürfe vorläufig.

## Beiträge und Fortschritt individueller Bauwerke
Materiallieferungen aus persönlichen Welten, freiwillige Mythlet-Bautrupps, göttliche Essenz, Terraforming-Aufgaben, besondere Eventmaterialien und gemeinsame Bauabschnitte. Unterschiedliche Spielweisen leisten gleichwertige Beiträge; Respekt- und Angstpfade beeinflussen modulare Gestaltung, keine Gesinnungspflicht. Keine Pflicht zur täglichen Anwesenheit, kein Verfall bei Inaktivität. Baukosten und Zeitaufwand anhand aktiver Clangröße balancieren; Skalierung bei Projektbeginn fixieren, um Manipulation durch Clanwechsel zu vermeiden. Wochen bis Monate als Designziel für große Projekte, keine endgültigen Zahlen. Kleine Clans erhalten erreichbare Varianten. Teilziele und sichtbare Zwischenbelohnungen vermeiden monotones Ressourcenfarmen.

## Nutzen und Anerkennung
Fertige Bauabschnitte können Treffpunkte, Dekorationen, Aussichtspunkte, kosmetische Titel oder optionale Abenteuer eröffnen. Keine zwingenden Vorteile für normalen Solo-Fortschritt. Chronik dokumentiert Meilensteine und Beiträge; keine öffentliche Rangliste als Pflicht. Fertiges Weltwunder bleibt dauerhaft sichtbar. Clanleitung wählt Projekt und Stil; Mitglieder können später über Varianten abstimmen. Beiträge werden beim Austritt nicht rückwirkend entfernt; Regeln bei Auflösung und Eigentumswechsel vor Implementierung festlegen.

## Technische Anforderungen
Stabile clan_id, project_id, stage_id, contribution_id und versionierte WonderDefinition mit Materialanforderungen, Aufgaben, visuellen Modulen, Abhängigkeiten und Belohnungen. Autoritative atomare Abbuchung und Gutschrift, idempotente Beiträge, Rechteprüfung, Audit, Wiederbeitritt und Save/Load. Keine ungeprüften Ressourcen aus lokalen Admin-/Sandboxständen in Online-Projekte. Baustufen aus persistentem Projektzustand rekonstruieren; Meshmodule, LOD, Instancing und begrenzte Animationen statt permanenter Simulation aller Bautrupps. Lokalisierte Texte und Admin-Testwerkzeuge für Kosten, Stufen, Beiträge, Rechte, Vorschau, Reset in Testwelt und Performance.

## Abnahme und Roadmap
Nach Clanbasis P8, zunächst ein kleines gemeinsames Bauprojekt mit drei sichtbaren Stufen, zwei Spielern, Materialbeiträgen, Wiederbeitritt, Rechteprüfung und doppelter Beitragsverhinderung. Erst nach Spielspaß-, Balance- und Performanceprüfung monumentale Varianten ergänzen. Kein Blocker für P0–P5. Öffentliche Projekte benötigen Hosting, Authentifizierung und Online-Integrität. Tests für Clanwechsel, konkurrierende Beiträge, Verbindungsabbruch, Sprachwechsel, Besucherrechte und Wiederherstellung.

## Göttliche Megaprojekte – seltene Weltevents
Verbindlich: seltene Events, aktiviertes Megaprojekt, erster bestätigter Abschluss gewinnt, dauerhaftes Gebäude als Hauptbelohnung. Keine gewöhnliche Freischaltung desselben exklusiven Gebäudes durch Ressourcenfarmen. Einzelspieler und Clans können teilnehmen.

### Ausgestaltung (Vorschläge)
- Vorankündigung, Registrierung, synchroner Start, sichtbare Bauphasen, Abschlussprüfung, Siegerehrung und dauerhaftes Eigentumsrecht. Seltene Events beispielsweise alle 2–3 Monate, konkrete Frequenz und Dauer nach Tests.
- Separate Wettbewerbskategorien für Solo und Clans unterschiedlicher Größe; pro Kategorie ein Sieger als vorgeschlagene Fairnessregel. Teilnehmerliste und Kategorie bei Start fixieren. Keine Mehrfachteilnahme über wechselnde Clans.
- Autoritative Event-Bauplätze mit vergleichbaren Startbedingungen, eventgebundenen Ressourcen und Aufgaben, begrenztem Vorteil aus Vorräten der Heimatwelt. Kein Pay-to-win, keine Sabotage fremder Baustellen. Zeitfenster und Aufholmechaniken prüfen, ohne das Erstabschlussprinzip zu entwerten.
- Fortschritt durch Materialbeschaffung, Terraforming, gemeinsame Bauaufgaben, optionale Abenteuer und sichtbare Montage. Keine reine Klick- oder Wartezeitkonkurrenz.
- Sieger erhält dauerhaftes, eindeutig identifizierbares Gebäude mit Eventname, Ausgabe und Gewinnerchronik; Clan kann es als Zentrale platzieren, Solo als persönlichen Palast. Andere Teilnehmer erhalten vorgeschlagene Meilensteinbelohnungen ohne exklusives Siegergebäude. Keine zwingenden Vorteile für zukünftige Wettbewerbe.
- Öffentlich sichtbare Eventchronik und Fortschrittsübersicht, Besichtigung nach Eigentümerfreigabe. Kein Zwang zur Veröffentlichung persönlicher Daten.
- Eventgebäude darf bei Umgestaltung der Heimatwelt erneut platziert werden, aber nicht dupliziert werden. Regeln bei Clanauflösung, Eigentumswechsel und wiederkehrenden Eventvarianten vor Umsetzung entscheiden.

### Technik und Abnahme
Autoritative Online-Instanz mit event_id, edition_id, category_id, entrant_id, serverseitigem Start-/Endzeitpunkt, versionierten Anforderungen, atomarer Abschlussvalidierung und genau einer Siegervergabe je definierter Kategorie. Gleichzeitige Abschlüsse anhand serverseitig verbindlicher Transaktionsreihenfolge entscheiden; Regel vor Start veröffentlichen. Idempotente dauerhafte RewardEntitlement-Datensätze, Audit, Wiederbeitritt, Ausfallsicherung, keine ungeprüften lokalen Adminressourcen. Adminwerkzeuge für simulierte Events, Zeitsteuerung, Kategorien, Testbeiträge, Abschlusskonflikte, Belohnungsvorschau und Wiederherstellung. Testfälle: gleichzeitige Abschlüsse, doppelte Vergabe, Clanwechsel, Ausfall, persistentes Gebäude, Lokalisierung, Performance. Erst nach P8/P9 und Online-Integritätsprüfung; kein MVP-Blocker.
