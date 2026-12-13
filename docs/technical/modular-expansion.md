# GODISH – Modular Expansion & Content Studio

## Ziel
Ein vollständiges offline spielbares Grundspiel, das durch eigene Contentpakete und gezielt implementierte Mechanikmodule wächst. Keine Pflicht zu Clans, Events oder Online-Diensten. Keine generische Engine innerhalb Godots. Eigene professionelle Assets, vollständige Lokalisierung, Performance und Ingame-Testbarkeit sind Freigabekriterien.

## Erweiterungsebenen
1. Content: Definitionen für Pflanzen, Tiere, Bewohner, Gebäude, Dekorationen, Biome, Werkzeuge, Wunder, Unlocks, Aufgaben, Begegnungen, Dungeons, Bosse, Eventprojekte und Megabauteile. Bestehende Komponenten kombinieren ohne Änderung des Kerncodes.
2. Mechaniken: typisierte, getestete Effekt-, Bedingungs-, Interaktions- und Verhaltenshandler als vertrauenswürdiger GDScript-Code. Neue Mechanik erfordert Implementierung, keine beliebige Skriptausführung aus Content.
3. Präsentation: eigene Meshes, Materialien, Animationen, VFX, Audio, Icons und lokalisierte Texte mit Referenzen über stabile IDs. Respekt-/Angstvarianten und LOD als optionale Profile.
4. Online: Freunde, Weltbesuche, Pantheons, Abenteuer und seltene kompetitive Weltevents als optionale Dienste mit klaren Autoritätsgrenzen.

## Pakete und Registry
Manifest: package_id, version, schema_version, kompatible Spielversion, required/optional dependencies, Definitionen, Assetreferenzen, Sprachen, Migrationsversion. Namensräume wie core:plant.berry oder skylands:biome.cloud. Registry prüft Eindeutigkeit, Abhängigkeiten, Zyklen, Typen, Referenzen, Übersetzungen und Kompatibilität vor Aktivierung. Keine stillen Overrides; explizite, versionierte Patches. MVP nutzt ein internes Basispaket und ein kleines zweites Testpaket, keine externe Mod-Plattform. Optionale Pakete dürfen keine Pflichtabhängigkeit des Basisspiels werden.

## Wiederverwendbare Gameplay-Bausteine
Conditions: Unlock, Beziehungsschwelle, Ressource, Region, Entdeckung, Ereignis, Berechtigung, AND/OR mit begrenzter Verschachtelung.
Effects: Ressourcen gewähren/abbuchen, Pflanze wachsen lassen, Entität erzeugen, Zustand ändern, Terrainoperation anfordern, Unlock gewähren, visuelles Ereignis auslösen. Autoritative Prüfung und Ergebnisereignis; keine unvalidierten Seiteneffekte.
Objectives: Sammeln, Entdecken, Bauen, Helfen, Einschüchtern, Schützen, Rätsel lösen, Begegnung abschließen. Fortschritt aus bestätigten Ereignissen, nicht UI-Klicks. Belohnungen idempotent.
Beispiel: neues Biom mit Pflanze, Bewohneroptik, Bauwerk und Wachstumsmirakel nutzt bestehende Spawn-, Bau-, Unlock- und Effektlogik. Ein neues Schwerkraftwunder braucht dagegen einen neuen Handler mit Terrain-, Physik-, Netzwerk- und Save-Tests.
Keine universelle DSL oder visuelle Programmierumgebung im MVP.

## Fortschritt und Erweiterungsregeln
Unlock-Graph aus gemeinsamen, respekt-, angst- und hybriden Pfaden; neue Inhalte hängen an Entdeckungen, Handlungen oder optionalen Aufgaben. Keine Pflicht zu alten Event-Siegergebäuden, keine zeitlich exklusiven Kernfähigkeiten. Spieler dürfen Pfade wechseln. Neue Regionen erweitern den Seedraum, bereits generierte Regionen bleiben unverändert; neue Inhalte können über explizite Migration oder neue Entdeckungsorte eingeführt werden. Jede Erweiterung enthält spielerischen Nutzen statt nur größerer Zahlen.
Reguläre individuelle Megabauwerke nutzen modulare Baukomponenten; seltene Event-Megaprojekte nutzen dieselben Bauphasen und Ziele, aber getrennte serverseitige Wettbewerbskonfiguration und dauerhafte Siegerberechtigung. Einzelspieler und Clans, keine unvalidierten Offline-Ressourcen im Wettbewerb.

## God Mode – Content Studio
Ein integrierter Editor für Definitionen, Referenzen, Assetvorschau, Unlock-Graph, Bedingungen/Effekte, Bauphasen, Begegnungen, Eventparameter, Übersetzungen und Balance. Duplizieren, suchen, filtern, validieren, Diff, Undo und Export in versionierbare Projektdateien. Testwelt mit Seed, Spawn, Zeitsprung, Freischaltung, Beziehungseinstellung, Ressourcen und Szenariostart; Testdaten getrennt von produktiven Online-Daten. Hot Reload nur für sichere Daten; Szenen-/Code-/Schemaänderungen benötigen kontrollierten Neustart oder Migration. Keine Editorpflicht für normale Spieler. Adminrechte am Host, Audit und getrennte Testprofile.
MVP: zwei Definitionstypen tatsächlich bearbeiten, speichern, validieren und im Spiel testen; weitere Editoren mit den jeweiligen Mechaniken.

## Persistenz, Netzwerk und Qualität
Save enthält Paket-/Versionsliste, stabile IDs und Runtimezustand. Fehlende Pakete nicht still löschen: Laden blockieren oder ausdrücklich kompatiblen Lesemodus anbieten; Backup vor Migration, atomare Speicherung. Online-Host prüft kompatible Gameplay-Pakete und autorisiert Aktionen; kosmetische Abweichungen nur bei gleicher Gameplay-Semantik. Eventbelohnungen serverseitig idempotent. Paketaktivierung vor Weltstart, sichere Live-Änderungen ausschließlich kontrolliert.
Eigene Assetquellen und Importprofile dokumentieren, visuelle Referenzszene, LOD/Instancing, Chunkstreaming, begrenzte Simulationsfrequenz, Profiling auf vereinbarter Referenzhardware. Keine Behauptung von Performance ohne Messung.

## Erweiterungsbeispiele (später, nicht verbindlicher Umfang)
Skylands: Wolkeninseln, neue Pflanzen, Bauplattformen, Erkundung und optionales Abenteuer.
Living Depths: Höhlenregionen mit Kristallen und Rätseln; benötigt neue Terrainrepräsentation oder getrennte Szenen.
Age of Wonders: reguläre monumentale Baukomponenten, seltene kompetitive Eventvarianten, Gewinnerchronik.
Alle Beispiele als mögliche Pakete, keine Zusage zu Veröffentlichung, Monetarisierung oder Terminen.

## Abnahme
P0 Registry und Lokalisierung minimal, P1/P2 erste echte Definitionen, P3 zweites internes Contentpaket mit neuer Pflanze und Wunder aus bestehenden Handlern ohne Kerncodeänderung. Tests: fehlende Referenz, doppelte ID, Abhängigkeitszyklus, fehlende Übersetzung, alte Saves, Paket fehlt, inkompatibler Client, Rechte, Testdatenisolation, Performance und echte Ingame-Spielbarkeit. Erst danach weitere Abstraktionen aus konkreten Anforderungen ableiten.

## Verbindliche kreative Identität
Siehe [Beautiful Madness – Creative Identity](../game-design/creative-identity.md). Visuell witzig, grafisch atemberaubend, eigenständiger bissiger/schwarzer Humor und durchgängiger Stil sind verbindliche Qualitätsanforderungen für Grundspiel und alle Erweiterungen. Art Bible und Humor Bible konkretisieren die gemeinsame Identität; spielbare Referenzszene und kreative Qualitätsprüfung sind erforderlich. Gute und böse Ausprägungen bleiben Teil derselben Formensprache. Konkrete Stilparameter und Altersfreigabe bleiben offen.
