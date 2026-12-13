# Prozedurale Welt und Terraforming

## Leitbild
Die Welt ist ein wunderschönes, formbares 3D-Diorama – **Terrain ist ein Spielzeug**, kein komplizierter Landschaftseditor. Jede Änderung fühlt sich an, als würde der Spieler die Insel mit der Hand modellieren.

## MVP-Welt
- Eine kleine Insel mit festgelegtem, reproduzierbarem Seed.
- Grasland, Wald und Strand als erste Biome.
- Wenige Bäume, Büsche, Felsen, Grundressourcen, Wasserfläche und kleine Siedlungsfläche.
- Höhenkarte in bearbeitbaren Chunks; visuell fließende Ufer.
- Keine Höhlen/Überhänge im einfachen Höhenkartenmodell.

## Generatorpipeline
1. Seed und Version der Generatorregeln festlegen.
2. Inselmaske und Höhenfeld generieren.
3. Höhen glätten und Strände/zugängliche Spawnzone erzwingen.
4. Biome anhand Höhe, Neigung und einfacher Feuchtigkeitskarte zuordnen.
5. Wasserhöhe, Materialien und Vegetationspunkte bestimmen.
6. Sicheren Startpunkt und erreichbare Ressourcen validieren.
7. Terrain- und Navigationsdaten initialisieren.
8. Savegame-Metadaten mit Seed/Version und Änderungen speichern.

Eine Welt gilt als ungültig, wenn die Startgruppe keine Nahrung oder keine begehbaren Wege besitzt.

## Erster Werkzeugumfang
| Werkzeug | Algorithmischer Ansatz | Spielwirkung |
| --- | --- | --- |
| Heben | Additives Höhen-Delta innerhalb eines Radial-Falloffs | Hügel/Wälle |
| Senken | Negatives Höhen-Delta | Mulden/Täler |
| Glätten | Lokale Mittelwertannäherung mit Intensität | Wege/Bauplätze |

Parameter als Content: Radius, Stärke, Falloff, Kosten, Mindest-/Maximalhöhe, Cooldown, Freischaltung.

## Editierpipeline
1. Client sendet **Absicht** (Werkzeug-ID, Position, Parameter), nicht fertige globale Welt.
2. Host/Server validiert Reichweite, Erlaubnis, Kosten und Änderungsgrenzen.
3. Betroffene Chunks werden modifiziert, Änderungen versioniert und repliziert.
4. Mesh, Collision und Navigation werden effizient aktualisiert, bevorzugt gebündelt.
5. Platzierte Objekte und Vegetation werden neu ausgerichtet oder nach definierten Regeln versetzt.
6. Bewohner überprüfen betroffene Wege und Ziele.
7. Betroffene Wasser-/Uferdarstellung wird aktualisiert.
8. Effekt, Ton, Feedback, Persistenz und Ereignislog erfolgen erst nach bestätigter Änderung.

## Technische Einschränkungen
- Höhendaten brauchen definierte Auflösung, Chunkgrenzen, Interpolations-/Randabgleichsregeln.
- Änderungen an Gebäudefundamenten dürfen keine kaputten Geometrien erzeugen: schützen, ablehnen oder bewusst zerstören.
- Navmesh-/Pfad-Neubauten sind teuer: Dirty Regions, Batching und Rate Limits verwenden.
- Wasser zunächst als globale Meereshöhe mit einfachen Uferregeln; echte Flussströmungen und dynamische Hydrologie erst später.
- Multiplayer: versionierte Chunk-Deltas, Snapshot bei Join, zuverlässige Reihenfolge und Konfliktauflösung.
- Performance: Landschaftsgenerierung und Mesh-/Collider-Updates budgetieren; keine Neu-Generierung der gesamten Welt pro Brushbewegung.

## Ausbau ohne falsche MVP-Versprechen
Später: neue Flüsse, Wasserfälle, Seen, Biome, Gebirge, Inselverbindungen, schwebende Inseln, Terrain-Stamps, Wettersysteme, Vulkanismus, Gravitation. Für Höhlen/Überhänge wäre eine andere Geometrierepräsentation oder zusätzliche Mesh-Schicht nötig; nicht mit einer Höhenkarte allein erreichbar.

## Abnahmetests
- Gleicher Seed + gleiche Generatorversion -> gleiche Basiswelt.
- Drei Werkzeuge verändern sichtbare Geometrie, Kollision und Pfade konsistent.
- Änderungen überstehen Save/Load.
- Kein Bewohner bleibt dauerhaft in deformiertem Terrain stecken.
- Zwei parallele Clients sehen denselben bestätigten Geländezustand.
- Schnelles Ziehen verursacht keine ungebremsten Chunk-/Nav-Updates.

## Erkundungsbasierte Welterweiterung
Persönliche Welt beginnt mit einer Insel und wächst durch Erkundung. Spätere Regionen enthalten neue Biome, Ressourcen, Bewohner, Ruinen und Abenteuer. Regionen deterministisch aus Weltseed, Regionskoordinate und Generatorversion erzeugen; entdeckte Regionen und Änderungen dauerhaft speichern. Randübergänge und sichere Erreichbarkeit validieren. Unentdeckte Regionen nicht simulieren; aktive Chunks streamen und entladen. Keine vollständige Neugenerierung vorhandener Gebiete bei Generatorupdates. Erkundung darf nicht von Multiplayer abhängen. MVP bleibt eine Insel; danach zwei angrenzende Regionen als erster Erweiterungstest.
