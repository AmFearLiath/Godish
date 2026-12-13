# Art Direction, Animation und Audio

## Zielgefühl
„Schön genug, um die Welt einfach anzuschauen; verrückt genug, dass jede Ecke Überraschungen birgt.“ Ein lebendiges, frei betrachtbares 3D-Diorama mit starker Silhouette, ungewöhnlichen Formen und emotional lesbaren Figuren.

## Verbindlicher Produktionsanspruch

Kleiner Gameplay-Umfang, kompromisslos eigenständige visuelle Identität. Der Entwicklungsagent übernimmt Art Direction, Modellierung, Texturierung, Rigging, Animation, Shader, UI-Grafiken, Szenenaufbau, Beleuchtung, Effekte, Integration und visuelle Qualitätssicherung. Alle sichtbaren Spielassets werden eigens für GODISH produziert. Keine Kenney-Modelle, generischen Assetpacks oder unbearbeiteten Stockgrafiken als Grundlage. Temporäre technische Debug-Primitiven sind zulässig, aber niemals als fertige Spielgrafik.

## Visuelle Säulen

1. **Originalität und Wiedererkennbarkeit:** eigene Formensprache, Silhouetten, Materialien, Farbwelt und grafische Motive. Kein generischer Low-Poly- oder KI-Einheitslook.
2. **Cinematic Living Diorama:** sorgfältig komponierte Landschaften, räumliche Tiefe, atmosphärisches Licht, überzeugendes Wasser, Wolken und natürliche Übergänge. Jede Kameraperspektive soll bewusst gestaltet wirken.
3. **Beautiful Madness:** absurde, überraschende Formen und humorvolle Details mit konsistenter visueller Logik; keine zufällige Ansammlung verrückter Objekte.
4. **Character Performance:** unverwechselbare Mythlets, expressive Gesichter, glaubwürdige Bewegungsübergänge, Anticipation, Follow-through, Squash-and-Stretch und kontextabhängige Reaktionen.
5. **Tactile World:** Terrain, Vegetation, Gegenstände und Wunder reagieren sichtbar, präzise und befriedigend auf Interaktion. Effekte vermitteln Ursache und Wirkung.
6. **Premium Presentation:** eigenständige UI, Icons, Typografie, Menüs, Übergänge und Feedback; konsistentes Designsystem, mehrsprachig und skalierbar.
7. **Modern Rendering:** zeitgemäße, stabile Godot-Technik nach überprüfter Engine-Unterstützung; hochwertige stilisierte PBR-Materialien, HDR-Licht, Schatten, atmosphärische Effekte und gezieltes Postprocessing.
8. **Performance by Design:** Qualität und Effizienz gemeinsam entwickeln; keine nachträgliche Optimierung als Ersatz für saubere Asset- und Renderingarchitektur.

## Technische Stilvorgaben

- Forward+ als zu evaluierender Desktop-Renderer; alternative Qualitätsprofile nach Zielhardware. Konkrete stabile Engine-Version und verfügbare Features vor Implementierung anhand offizieller Dokumentation prüfen.
- Eigene Shader für Wasser, Wind, Terrain-Materialübergänge, Wachstum, Cursor und Wunder; GPU-Partikel, Decals und Tween-Animationen gezielt einsetzen.
- GI, volumetrischer Nebel, temporale Kantenglättung und andere moderne Effekte nur bei nachgewiesenem Nutzen und tragfähigen Laufzeitkosten; dynamisches Terrain nicht von unveränderlichen Lichtbakes abhängig machen.
- LOD, MultiMesh-Instancing, Sichtbarkeitsbereiche, effiziente Materialien, Texturkompression, begrenzte Transparenz/Overdraw und Schattenbudgets.
- Kamera schwenkbar, zoombar, drehbar; umschaltbare UI/Debug-Ebenen; klare Kontraste und erkennbare interaktive Objekte.
- Prozedurale Generierung muss Komposition, Vegetationsgruppen, Biome, Sichtachsen und Materialübergänge berücksichtigen; jede Welt soll gestaltet statt zufällig verstreut wirken.
- Terraforming muss Geometrie, Materialdarstellung, Vegetation, Kollision und Navigation konsistent halten; Updates auf betroffene Chunks begrenzen.

## Agenten-Workflow und visuelle Abnahme

1. Eigenständige Style Bible mit Farbpalette, Formensprache, Materialregeln, Charakterproportionen und UI-Regeln erarbeiten.
2. Eigene Modelle, Texturen, Grafiken, Rigs und Animationen mit Blender, Skripten und Godot-Werkzeugen erstellen; editierbare Quelldateien und reproduzierbare Generatoren aufbewahren.
3. Eine kleine spielbare Referenzszene mit Insel, Wasser, Vegetation, Gebäude, Mythlet, göttlichem Cursor und Terraininteraktion aufbauen.
4. Tatsächliche Godot-Screenshots und Gameplay-Aufnahmen bei Tag/Nacht, verschiedenen Zoomstufen und mehreren Seeds prüfen; keine Konzeptbilder als Implementierungsnachweis.
5. Artefakte, generische Formen, sichtbare Meshfehler, unnatürliche Bewegungen und unlesbare UI iterativ verbessern.
6. CPU-/GPU-Framezeiten, FPS, Draw Calls, Speicher, Shader-Kompilierungsruckler und Terrain-Update-Spitzen messen. Zielhardware vor P1 festlegen; vorgeschlagenes Desktop-Ziel: stabile 60 FPS bei 1080p (16,67 ms Framebudget), kein bereits nachgewiesener Wert.
7. Erst nach dokumentierter visueller und technischer Abnahme weitere Inhalte produzieren. Bei Budgetüberschreitung zunächst messen und gezielt optimieren; Qualitätsprofile anbieten statt den gesamten Stil zu verarmen.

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

- Alle sichtbaren Modelle, Texturen, Grafiken, Icons, Animationen und Szenen werden vom Agenten eigens für GODISH erstellt; keine fertigen fremden Assetpacks als Produktionsgrundlage.
- Blender-Quelldateien, prozedurale Generatoren, Exportskripte, Shader und Godot-Szenen nachvollziehbar organisieren. glTF/GLB als zu prüfender Modellimportpfad.
- Materialien, Maße, Pivots, Kollisionen, LODs, Rigs, UVs und Benennungen über Importkonventionen vereinheitlichen.
- Wiederverwendbare eigene modulare Bauteile und kontrollierte Varianten statt beliebiger zufälliger Geometrie.
- Werkzeuge, Bibliotheken und gegebenenfalls Schriftarten dürfen bei passender Lizenz verwendet werden; Herkunft und Lizenz dokumentieren. Keine fremden Spielassets als eigene ausgeben.
- Keine visuelle Richtungsentscheidung gilt als endgültig, bevor ein In-Engine-Test bei Tages-/Nachtlicht stattgefunden hat.

## Qualitätsmaßstab
Ein einzelner Screenshot soll GODISH als eigenständiges, professionell inszeniertes Premium-Indie-Spiel erkennen lassen; fünf Sekunden Gameplay sollen „greifen, formen, staunen“ vermitteln. Visuelle Qualität, konsistente Animation, Bedienbarkeit und gemessene Performance sind gemeinsam Abnahmekriterien. Der konkrete Stil und die Zielhardware bleiben bis zur Referenzszene offen.

## Dynamische göttliche Ästhetik
Die [Divine Identity](divine-identity.md) ist eine verbindliche gestalterische Anforderung: persönliche Auren, lokale Resonanz, unterschiedliche Reaktionen und Schreinvarianten für Respekt und Angst. Beide Seiten erhalten gleichwertige Premium-Assets; dunkle Ästhetik ist nicht minderwertig. Übergänge parametrisch und performant, kein globaler Filter als alleinige Lösung. Referenzszene in neutraler, respektvoller, gefürchteter und ambivalenter Ausprägung prüfen.

## Verbindliche kreative Identität
Siehe [Beautiful Madness – Creative Identity](creative-identity.md). Visuell witzig, grafisch atemberaubend, eigenständiger bissiger/schwarzer Humor und durchgängiger Stil sind verbindliche Qualitätsanforderungen für Grundspiel und alle Erweiterungen. Art Bible und Humor Bible konkretisieren die gemeinsame Identität; spielbare Referenzszene und kreative Qualitätsprüfung sind erforderlich. Gute und böse Ausprägungen bleiben Teil derselben Formensprache. Konkrete Stilparameter und Altersfreigabe bleiben offen.
