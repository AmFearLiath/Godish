# Gameplay, Steuerung und erster vertikaler Slice

**Status:** Vorschlag für MVP; konkrete Zahlen sind Balancing-Startwerte.

## Hauptschleife
1. **Entdecken:** Bewohner, Ressourcen und Probleme erkennen.
2. **Interagieren:** Gegenstand greifen, Nahrung platzieren, Terrain formen.
3. **Reaktion sehen:** Bewohner handeln, gestikulieren und passen Verhalten an.
4. **Glauben/Erkenntnis sammeln:** Wiederholte Handlungen prägen Wahrnehmung.
5. **Neue Möglichkeiten freischalten:** Neues Werkzeug oder kleines Wunder.
6. **Experimentieren:** Kombinationswirkung erproben; Schleife beginnt erneut.

Die Belohnung ist bevorzugt **eine neue spielerische Aktion**, nicht bloß eine größere Zahl.

## Einstieg (Designvorschlag)
- Eine kleine Gruppe aus 5–10 Mythlets existiert bereits auf einer Insel.
- Zunächst bemerkt einer der Bewohner die göttliche Präsenz. Er winkt oder folgt dem Cursor.
- Der Spieler greift einen Apfel und legt ihn in Reichweite ab.
- Der Mythlet isst, reagiert sichtbar und gewinnt Vertrauen.
- Andere Bewohner werden neugierig; hilfreiche Handlungen ermöglichen **Fruchtsegen**. Alternativ kann der Spieler Nahrung verstecken oder Wege blockieren und dadurch den **Schreckensimpuls** erschließen. Beide Einstiege sind freiwillig.
- Der Spieler hebt Terrain an oder glättet einen Weg, worauf Navigation und Verhalten reagieren.
- Diese Sequenz dient als spielerisches Tutorial ohne erzwungenen Questkatalog.

## Direkte Aktionen im MVP
| Mechanik | Effekt | Mindestens sichtbares Feedback |
| --- | --- | --- |
| Anwählen | Objekt oder Bewohner fokussieren | Outline, kurzer Name |
| Greifen/Bewegen | Einzelnes handhabbares Objekt versetzen | Physische Bewegung, Schatten |
| Ablegen/Werfen | Gegenstand absetzen bzw. mit Impuls loslassen | Animation, Partikel, Reaktion |
| Terrain heben | Lokale Höhenänderung | Deformiertes Mesh, Staub, Vegetationsanpassung |
| Terrain senken | Umgekehrte Höhenänderung | Gleiche Reaktionen |
| Terrain glätten | Lokale Höhenunterschiede reduzieren | Sofortiges Oberflächenfeedback |
| Nahrung spenden | Frucht in Reichweite eines hungrigen Bewohner platzieren | Zielsuche, Essen, Dank |
| Pflanzenwachstum | Ein kleiner Baum/Busch wächst | Wachstumstween, Geräusch, Glaubenseffekt |

## Kamera/Bedienung
- Orthografische oder perspektivische Diorama-Kamera: Auswahl erst nach praktischem Test.
- Zoom, Rotation, Verschiebung und Interaktions-Raycasting.
- Unterscheidung zwischen Kamera-Drag und Terraforming-Drag ist Pflicht.
- Tastatur-, Maus- und UI-Eingaben zentral über Input Actions konfigurierbar.
- Undo/Redo für Terrain im Editor/Testmodus, begrenzte Rücknahme im Sandbox-Modus.
- Barrierearme Lesbarkeit: Silhouetten, eindeutige Cursorzustände, Hinweise nicht allein durch Farbe.

## Bewohner als lesbare Spielakteure
- 5–10 Startbewohner, die Nahrung suchen, essen, ausruhen, erkunden, Ressourcen sammeln und einfache Bauprojekte beginnen.
- Stabile, nachvollziehbare Prioritätswahl; keine komplexe Mikrosimulation.
- Sprech-/Gedankenblasen nur bei sinnvollen Ereignissen, nicht ununterbrochen.
- Einfache Beziehung zum Spieler: unabhängige Werte für Respekt, Angst und Glaube.

## Erste Gebäude
Hütte (Ruhe), Lager (Ressourcen), Schrein (Glaubensereignisse). Einfache Vorbedingungen; Bewohner bauen aus Grundressourcen. Keine komplizierten Produktionsketten.

## Test des Spielspaßes
1. Ist innerhalb von 60 Sekunden eine befriedigende direkte Aktion möglich?
2. Kann ein Spieler die Ursache einer Reaktion erkennen?
3. Wirkt die erste Freischaltung wie eine neue Möglichkeit?
4. Ist Terrain sichtbar und praktisch veränderbar?
5. Können zwei Spieler kooperieren, ohne sich gegenseitig unkontrolliert Aktionen zu überschreiben?
6. Ist das Spiel auch ohne geöffnete Adminoberfläche verständlich?

## Später – keine MVP-Verpflichtung
Neue Wunder, zusätzliche Biome, kulturelle Rituale, Berufe, komplexere Gebäude, Tiere und Erinnerungen; jeweils mit eigenem Testfall und Balancing.

## Göttliche Identität
Die [zwei gleichwertigen Fortschrittspfade](divine-identity.md) sind Teil des MVP. Keine feste Gesinnungswahl; hilfreiche und störende Folgen derselben Werkzeuge werden unterschiedlich bewertet. Beide Pfade erhalten eigene visuelle Reaktionen und erste Wunder.
