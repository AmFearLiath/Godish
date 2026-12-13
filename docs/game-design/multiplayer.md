# Solo, Koop und spätere Spielmodi

## Produktziel
Solo ist vollwertig. Koop bietet eine **gemeinsame lebendige Welt**, nicht zwei verschiedene Spiele. Später: private, persistente Community-Welten und optionales Pantheon/Rivalitätssystem.

## Erste Meilensteine
- Früher Architekturtest mit zwei verbundenen Clients.
- MVP-Ziel: Host + 1–3 weitere Spieler, kleine Insel und begrenzte Bevölkerungszahl.
- Die gleiche Weltlogik kann lokal im Solo oder auf dem Host/Dedicated Server autoritativ laufen.
- Kein MMO, globales Matchmaking oder automatischer Cloudbetrieb im MVP.

## Autoritative Welt
Host entscheidet über Weltzeit, Seed, Entitäten, Aktionen, Glaubenswerte, Freischaltungen, Terraforming, Kollisionen und Speicherung. Clients senden **validierte Absichten** und stellen bestätigte Ergebnisse dar.

### Synchronisierte Bereiche
- Spielerverbindungen, Gottheitsidentität und Cursorpräsenz.
- Terrain-Chunk-Änderungen.
- Bewegungen, Aktionen und Zustandswechsel der Mythlets.
- Platzierte Ressourcen, Objekte und Gebäude.
- Wunder, Glaubensevents und Freischaltungen.
- Weltzeit und relevante Umgebungszustände.

## Konsistenz und Performance
- Stabile IDs für Spieler, Entitäten, Events und Änderungen.
- Seed plus Generatorversion für die Basiswelt; versionierte Deltas/Snapshots für Änderungen.
- Aktionen idempotent oder eindeutig identifiziert; Replay-/Doppelausführung vermeiden.
- Zuverlässige Nachrichten für irreversible Änderungen; sparsame Zustandsupdates für Bewegung.
- Interest Management/Chunk-Streaming erst bei Bedarf, aber Architektur darf es nicht ausschließen.
- Konfliktfall: zwei Spieler greifen dasselbe Objekt -> Server-Lock bzw. klar definierter Besitzanspruch.
- Terrain-Brush-Aufträge werden geordnet, begrenzt und in betroffenen Chunks repliziert.
- Join/Rejoin braucht vollständigen Snapshot und danach geordnete Änderungsereignisse.

## Berechtigungen
Spieler, Weltbesitzer, Moderator/Admin, Entwickler (Testmodus). Adminaktionen ausschließlich serverseitig autorisieren, auditieren und in öffentlichen Spielständen gegebenenfalls deaktivieren.

## Sprachen
Jeder Client wählt Sprache lokal. Synchronisiert werden IDs und strukturierte Daten, **keine vorübersetzten Anzeigezeichenketten**.

## Zukunftsoptionen
Pantheon mit individuellen Gottheiten, verschiedene Glaubensgemeinschaften, private Weltregeln, freiwillige Konkurrenz, veröffentlichte Community-Welten.

## Tests
Host + zwei Clients: Objektaufnahme, gleichzeitiger Zugriff, Terraforming, Glaubens-Event, Speichern/Laden, Rejoin, Verbindungsabbruch und abweichende Clientsprachen. Server muss bei manipulierten oder unzulässigen Aktionen ablehnen.

## Unterschiedliche göttliche Identitäten
Gemäß [Divine Identity](divine-identity.md) Beziehungen je Mythlet und Gottheit speichern. Persönliche Auren bleiben individuell; lokale Resonanz entsteht aus den Beziehungen der betroffenen Siedlung. Gemeinsame Taten nicht doppelt belohnen; Schutz gemeinsamer Gebäude und konfigurierbare Weltregeln für irreversible Eingriffe. Kein globaler Gesinnungsfilter eines einzelnen Spielers.
