# GODISH God Mode – Ingame-Verwaltung und Test Lab

## Spielbarer Küstentest

**F3 → Küstenausbau testen** öffnet eine Testwelt mit einer Langhütte, Holz und vorbereiteten Voraussetzungen für die drei Küsten. Der Atlas ist mit **M** jederzeit erreichbar. `tests/coast.gd` prüft alte Höhenfelder, Gebietskosten, Ablehnungen, zwei Wege zur letzten Belohnung im Zusammenspiel mit den Szenentests sowie den Zugriff auf Straßen und See nach der Erweiterung.

## Spielbarer Küchentest

Im Solospiel **F3 → Gerüchteküche testen** wählen. Die Testinsel baut eine Langhütte und simuliert das Dorf bis zur Freischaltung des Tischrufs, höchstens zehn Spielminuten. Über **Zum Haus** das Geschehen verfolgen. Im Testmodus bleibt das Speichern gesperrt. Die automatisierten Prüfungen in `tests/village.gd` und `tests/recovery.gd` gehören zu `tools/check.ps1`. [Prüfbericht](../production/spielstand.md)

## Zweck
Ein integriertes Entwicklungs- und Adminsystem ermöglicht, **Werte einstellen, sofort im laufenden Spiel testen und reproduzierbar prüfen** zu können. Es ist kein bloßes Cheat-Menü. Von Anfang an Teil der Architektur, aber Funktionsumfang wird schrittweise ergänzt.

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
