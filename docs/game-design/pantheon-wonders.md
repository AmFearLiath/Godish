# Pantheon Wonders – gemeinsame göttliche Megaprojekte

## Festgelegtes Ziel
Clans können gemeinsam gigantische, langfristige Bauwerke erschaffen, die erhebliche Zeit und Ressourcen erfordern und deren Fortschritt für alle deutlich sichtbar ist. Persönliche Welten bleiben unabhängig; Megaprojekte sind spätere optionale Gemeinschaftsinhalte.

## Designvorschlag
Ein gemeinsamer Bauplatz in der Clanwelt mit sichtbaren, persistenten Baustufen und modularen eigenen Premium-Assets. Fundament, Rohbau, Ausbau, Vollendung, Aktivierung. Mythlets transportieren und montieren sichtbar Bauteile; keine vollständige Baustellensimulation. Fortschritt wird durch bestätigte Beiträge und Bauaufgaben bestimmt, nicht allein durch einen Timer. Jede abgeschlossene Teilaufgabe erzeugt erkennbare Geometrie, Animation oder Effekt. Öffentliche Besichtigung bei Freigabe, ohne Änderungsrechte.

Beispiele: Worldroot (Weltenbaum mit Inseln), Eternal Spire (Turm über Wolken), Celestial Engine (kosmische Maschine), Throne of Dread (Zitadelle), Ascended Kingdom (schwebende Stadt). Namen und konkrete Entwürfe vorläufig.

## Beiträge und Fortschritt
Materiallieferungen aus persönlichen Welten, freiwillige Mythlet-Bautrupps, göttliche Essenz, Terraforming-Aufgaben, besondere Eventmaterialien und gemeinsame Bauabschnitte. Unterschiedliche Spielweisen leisten gleichwertige Beiträge; Respekt- und Angstpfade beeinflussen modulare Gestaltung, keine Gesinnungspflicht. Keine Pflicht zur täglichen Anwesenheit, kein Verfall bei Inaktivität. Baukosten und Zeitaufwand anhand aktiver Clangröße balancieren; Skalierung bei Projektbeginn fixieren, um Manipulation durch Clanwechsel zu vermeiden. Wochen bis Monate als Designziel für große Projekte, keine endgültigen Zahlen. Kleine Clans erhalten erreichbare Varianten. Teilziele und sichtbare Zwischenbelohnungen vermeiden monotones Ressourcenfarmen.

## Nutzen und Anerkennung
Fertige Bauabschnitte können Treffpunkte, Dekorationen, Aussichtspunkte, kosmetische Titel oder optionale Abenteuer eröffnen. Keine zwingenden Vorteile für normalen Solo-Fortschritt. Chronik dokumentiert Meilensteine und Beiträge; keine öffentliche Rangliste als Pflicht. Fertiges Weltwunder bleibt dauerhaft sichtbar. Clanleitung wählt Projekt und Stil; Mitglieder können später über Varianten abstimmen. Beiträge werden beim Austritt nicht rückwirkend entfernt; Regeln bei Auflösung und Eigentumswechsel vor Implementierung festlegen.

## Technische Anforderungen
Stabile clan_id, project_id, stage_id, contribution_id und versionierte WonderDefinition mit Materialanforderungen, Aufgaben, visuellen Modulen, Abhängigkeiten und Belohnungen. Autoritative atomare Abbuchung und Gutschrift, idempotente Beiträge, Rechteprüfung, Audit, Wiederbeitritt und Save/Load. Keine ungeprüften Ressourcen aus lokalen Admin-/Sandboxständen in Online-Projekte. Baustufen aus persistentem Projektzustand rekonstruieren; Meshmodule, LOD, Instancing und begrenzte Animationen statt permanenter Simulation aller Bautrupps. Lokalisierte Texte und Admin-Testwerkzeuge für Kosten, Stufen, Beiträge, Rechte, Vorschau, Reset in Testwelt und Performance.

## Abnahme und Roadmap
Nach Clanbasis P8, zunächst ein kleines gemeinsames Bauprojekt mit drei sichtbaren Stufen, zwei Spielern, Materialbeiträgen, Wiederbeitritt, Rechteprüfung und doppelter Beitragsverhinderung. Erst nach Spielspaß-, Balance- und Performanceprüfung monumentale Varianten ergänzen. Kein Blocker für P0–P5. Öffentliche Projekte benötigen Hosting, Authentifizierung und Online-Integrität. Tests für Clanwechsel, konkurrierende Beiträge, Verbindungsabbruch, Sprachwechsel, Besucherrechte und Wiederherstellung.
