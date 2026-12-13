# Art Direction, Animation und Audio

## Zielgefühl
„Schön genug, um die Welt einfach anzuschauen; verrückt genug, dass jede Ecke Überraschungen birgt.“ Ein lebendiges, frei betrachtbares 3D-Diorama mit starker Silhouette, ungewöhnlichen Formen und emotional lesbaren Figuren.

## Visuelle Säulen
1. **Kenney-artige Einfachheit der Geometrie** für effiziente Produktion und saubere Lesbarkeit.
2. **Living-Diorama-Inszenierung** mit warmen Tageszeiten, Schatten, Wolken, Wasser und Lichtstimmung.
3. **Beautiful Madness:** bewusst verschrobene Bäume, Häuser, Felsen, Gesichter und kleine Geheimnisse.
4. **Charaktere vor Realismus:** große Köpfe/Augen, übertriebene Posen, kleine Beine und unverwechselbare Silhouetten.
5. **Spielinteraktion ist sichtbar:** Terraforming, Wunder und Glaubensreaktionen benötigen deutliche Effekte.

## Technische Stilvorgaben (vorgeschlagen)
- Godot-3D mit stilisierten Materialien; keine fotorealistischen Anforderungen.
- Gezielt eingesetzte Shader für Wasser, Wind, Highlighting, Auflösen/Wachstum.
- GPU-Partikel, Decals und Tween-Animationen für starke Wirkung bei kleinem Produktionsbudget.
- LOD/Instancing für Vegetation; moderate Shader-Komplexität.
- Kamera schwenkbar, zoombar, drehbar; umschaltbare UI/Debug-Ebenen.
- Farbschemata und Kontrast so wählen, dass interaktive Objekte stets lesbar bleiben.

## Mythlet-Animationen, erste Basis
Idle (mit Varianten), gehen, aufblicken, winken, staunen, freuen, erschrecken, aufheben, essen, schlafen, tragen. Kombinieren mit Blicksteuerung, Kopfneigung, Squash-and-Stretch und kurzen Reaktionen; nicht jede Persönlichkeit braucht eigene rig-animierte Clips.

## Umgebungsanimationen
Windbewegung von Blättern, sanfte Wasserbewegung, Tag/Nacht, einzelne Partikel, Rauch und kleine Lichter. Wundereffekte: Telegraphie -> sichtbare Veränderung -> befriedigender Abschluss. Keine überladene Effektdichte.

## Sound
- Ruhiger, warmer, eigenständiger Musikstil, der Raum für Beobachtung lässt.
- Kleine charakteristische Reaktionslaute statt fortlaufender Sprachausgabe.
- Deutliche, angenehme Geräusche für Terraforming und Interaktionen.
- Musik und Ambience dürfen auf Weltzustände reagieren.
- Audioevents sind konfigurierbar und lokalisierte Texte unabhängig davon.

## Assetstrategie
- Kenney oder andere frei nutzbare Assets für frühe Spieltests möglich; **jede einzelne Lizenz vor Verwendung prüfen und Lizenznachweise führen**.
- Eigene prozedurale/Blender-generierte Modelle langfristig bevorzugt, wo es der einzigartigen Identität dient.
- Materialien, Maße, Pivots, Kollisionen, LODs und Benennungen über Importkonventionen vereinheitlichen.
- Keine visuelle Richtungsentscheidung gilt als endgültig, bevor ein In-Engine-Test bei Tages-/Nachtlicht stattgefunden hat.

## Qualitätsmaßstab
Ein einzelner Screenshot soll Godish als charaktervolles Miniatur-God-Game erkennen lassen; fünf Sekunden Gameplay sollen „greifen, formen, staunen“ vermitteln.
