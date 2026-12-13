# Technische Architektur (Zielbild)

Den aktuellen Modulzuschnitt und die Abweichungen beschreibt der [Entwicklungsbericht](../production/spielstand.md).

## Stack
- **Godot 4.x** in GDScript; konkrete stabile Version zu Projektstart fixieren und im Repository dokumentieren.
- 3D-Rendering, prozedurale Terrain-Chunks, Ressourcen/Assets, Animation und Audio.
- Godot MultiplayerAPI/RPC mit ENet als wahrscheinlicher Ausgangspunkt; API-Details mit fixierter Engine-Version testen.
- JSON/Resources als Content, versionierte Savegames; kein Datenbankserver im MVP notwendig.

## Modulschnitt
| Modul | Verantwortung | Kernereignisse/Operationen |
| --- | --- | --- |
| Core | Lebenszyklus, Registries, Eventbus, Konfiguration | init, shutdown, event |
| World | Seed, Zeit, Generierung, Chunkverwaltung | world_generated, tick |
| Terrain | Brush-Operationen, Mesh, Collision, Navigation | terrain_changed |
| Entities | IDs, Spawn, Zustand, Bewegung | entity_spawned, state_changed |
| Interaction | Cursor-Raycasts, Greifen, Platzieren | action_requested, action_applied |
| Needs/Behavior | Werte, Utility-Entscheidungen | need_changed, action_selected |
| Belief | Wahrnehmung, Glauben pro Spieler | belief_changed |
| Progression | Bedingungen und Unlocks | unlocked |
| Miracles | Freigabe und Effekte göttlicher Aktionen | miracle_cast |
| Content | Definitionsdateien, Validierung | definitions_reloaded |
| Localization | Sprachwahl, Übersetzung, Formatierung | locale_changed |
| Network | Host-Autorität, Replikation, Snapshots | joined, snapshot_applied |
| Save | Versionierte persistente Weltzustände | save_completed |
| Admin | Editoren, Testtools, Audit | test_command_executed |
| UI/Audio | Darstellung aus Events/Zustand | on_state_changed |

## Abhängigkeitsregeln
1. Gameplay-Module referenzieren Core-Schnittstellen und Definitions-IDs, nicht gegenseitig Szenenpfade.
2. Events enthalten Schema-Version, Typ, eindeutige Event-ID und relevante stabile IDs.
3. Kritische Änderungen (Terrain, Glaube, Inventar) werden vom autoritativen Simulationskern geprüft.
4. Anzeige, Animation, Audio und Logik sind getrennt.
5. Admin-Werkzeuge nutzen dieselben validierten Anwendungspfade wie reguläre Aktionen; spezielle Testrechte werden am Host geprüft.
6. Inhalte greifen auf Registry + Versionierung statt Hardcoded-Namen zurück.
7. Runtime-Module werden **inkrementell** implementiert; leere Gerüste ohne Anwendungsfall vermeiden.

## Speicher- und Datengrenzen
- **Config:** globale/für Welt geltende Balancingdaten.
- **Definitionen:** Archetypen von Bewohnern, Pflanzen, Wundern, Werkzeugen.
- **Runtime:** aktive Zustände und positionsbezogene Änderungen.
- **Save:** Seed + Generatorversion, veränderte Chunks, persistente Entitäten, Freischaltungen und IDs.
- **Präsentation:** übersetzte Texte, visuelle Ressourcen, Sound; nicht authoritative.

## Vorgeschlagene Struktur
```text
res://
  core/
  modules/
  content/
  world/
  entities/
  assets/
  ui/
  admin/
  network/
  localization/
  tests/
  tools/
  docs/
```
Repository-Dokumentation liegt vorerst in `docs/`. Spielordner entstehen mit der Implementierung; keine vorschnelle Verteilung ungenutzter Skripte.

## Performance-Leitplanken
- Simulationsschritte mit fester/logisch kontrollierter Tickrate; nicht alle Bewohnerentscheidungen pro Frame.
- Dirty-Chunk-Batching für Terraingeometrie, Navigation und Replikation.
- GPU-Instancing für Vegetation, wenige hochwertige Shader/Partikel.
- Profiling in Godot bei 10, 50 und 100 Testentitäten, ohne 100 als MVP-Spielziel zu erklären.
- Determinismus nur dort fordern, wo nötig: autoritative Speicherung/Replikation schlägt uneingeschränkte Lockstep-Deterministik.

## Änderungen sicher einführen
Definition hinzufügen -> Schema validieren -> Event/Logik anschließen -> Lokalisierung -> Adminbearbeitung -> Save-/Netzwerkverträglichkeit -> automatisierte Tests -> Gameplayprüfung. Jede neue Fähigkeit bekommt mindestens einen gezielten Testszenario-Fall.

## Persönliche Welten und Online-Grenzen
Stabile world_id, owner_id, player_id, region_id; getrennte Welt- und Profilpersistenz. Autoritative Aktionen prüfen Weltzugehörigkeit und explizite Capability-Rechte, standardmäßig verweigern. Besuch ist lesend, Mitbauen explizit. Regionstreaming und versionierte Generierung vorbereiten, erst bei Erweiterung implementieren. Sozialdienst, Clanverwaltung und Eventinstanzen später getrennt vom lokalen Simulationskern; keine Pflicht zu zentralem Backend für Solo. Eventbelohnungen idempotent, Online-Integrität und Hosting vor öffentlichem Betrieb klären.

## Modulare Erweiterungen
Siehe [Modular Expansion & Content Studio](modular-expansion.md). Internes Basispaket, typisierte Definitionen und Handler, stabile IDs, validierte Abhängigkeiten, getrennte Testdaten. P3-Erweiterungstest mit zweitem Contentpaket ohne Kerncodeänderung; keine externe Mod-Plattform im MVP.
