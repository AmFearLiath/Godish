# Qualitätsstandard und technische Abnahme

## Definition of Done pro Feature
1. Vollständig spielbarer Hauptpfad, kein Platzhalter als Endergebnis.
2. Relevante Konfigurationen extern definiert und plausibilisiert.
3. Deutsche und englische Texte vorhanden; keine Hardcoded-Spieltexte.
4. Relevante Fehler- und Eventlogs vorhanden.
5. Ingame-Admin/Testfunktion ermöglicht direkten Versuch.
6. Save-/Load-Verhalten geprüft, falls Zustand dauerhaft ist.
7. Autoritative Multiplayer-Synchronisation geprüft, falls Zustand geteilt wird.
8. Mindestens ein reproduzierbarer Test inklusive Negativfall.
9. Dokumentation und Änderungsnotizen aktualisiert.
10. Performance / offensichtliche UI- und Eingabeprobleme geprüft.

## Automatisierte Testebenen
- Unit-Tests: Prioritätsregeln, Glaubensbedingungen, Brush-Falloff, Validierung, Lokalisierungskeys.
- Integrations-Tests: Entity-Aktionen -> Events -> Belief -> Unlock; Terrain -> Collision/Nav -> Save.
- Netzwerk-Tests: Sequenzierung, gleichzeitiges Greifen, Join/Rejoin, Autorität.
- Reproduzierbarkeit: Welt-Seed + Generatorversion, Test-Snapshots und feste Testeingaben.
- Visuelle Tests: Kamera, Wasser, Terrain, Animation, Zoomstufen, Lesbarkeit.
- Belastungstests: definierte Bewohner-/Chunkzahlen mit messbarem Framebudget.

## Fehlerbehandlung
- Ungültige Definitionen vor dem Start bzw. Hot-Reload ablehnen.
- Unbekannte Netzwerkaktionen ablehnen und protokollieren.
- Savegames mit Schema-Version und Sicherung vor Migration.
- Fehlende Assets/Sprachkeys im Dev-Modus deutlich hervorheben.
- Defensive Begrenzung von Brushradius/-stärke, Spawnmengen und Eventfrequenzen.

## Performance-Risiken
Terraforming-Rebuilds, Navigationsaktualisierung, große Anzahl KI-Entscheidungen, Partikelspitzen und Netzwerksnapshots. Für jeden Bereich zunächst messen, anschließend zielgerichtet optimieren. Performance-Zielhardware und konkrete FPS-Grenzen werden vor P1 festgelegt.

## Dokumentationspflicht
Bestehende Kommentare, Hinweise und Logiken bei Änderungen erhalten; Entfernen nur begründet und mit Testabdeckung. Keine ungeprüften Annahmen als „implementiert“ deklarieren.
