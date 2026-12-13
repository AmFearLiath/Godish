# Persönliche Welten und vernetzter Multiplayer

## Verbindliches Produktziel
Jeder Spieler entwickelt primär seine eigene persistente, durch Erkundung wachsende Welt. Solo ist vollwertig. Besuche durch Freunde, Clanmitglieder und ausdrücklich eingeladene Personen; öffentliche Welten sind standardmäßig ausschließlich besichtigbar. Gemeinsames Bauen ist freiwillig und explizit freizugeben. Clans, gemeinsame Events, Dungeons und große Bosse mit eigenen Bewohnern sind langfristige Zielsysteme, keine MVP-Pflicht.

## Weltzugang und Rechte
Sichtbarkeit (privat, Freunde, Clan, öffentlich) und Bearbeitungsrechte getrennt verwalten. Explizite Einladungen und Sperren ergänzen Sichtbarkeit. Sperren haben Vorrang. Besucher dürfen Kamera, Bewegung und Inspektion nutzen, aber keine Bewohner beeinflussen, Ressourcen entnehmen, Wunder mit Weltwirkung auslösen oder Terrain ändern. Freundschaft/Clanmitgliedschaft gewährt niemals automatisch Baurechte.
Rechte separat für Bauen, Terraforming, Objektbewegung, Bewohnerinteraktion, Wunder, Ressourcenentnahme und Löschen vergeben; optional regional begrenzen. Besitzer kann Rechte jederzeit entziehen, Gäste entfernen und Änderungen protokollieren. Gemeinsame Welt optional mit benannten Mitbauern; Eigentumsübertragung und gemeinsame Clanwelt später prüfen. Host prüft jede Aktion, auch bei indirekten Folgen; Rechteentzug beendet laufende Aktionen. Snapshots und gezielter Rollback als spätere Schutzwerkzeuge.

## Sozialfunktionen
Freundesliste, Einladungen, Blockieren, Weltverzeichnis mit opt-in Veröffentlichung, Vorschau und Besuchsstatus. Clan mit stabiler ID, Name, Emblem, Rollen (Leitung, Offizier, Mitglied), Einladungen, gemeinsamen Zielen und später optionalem Clanheiligtum. Clanwechsel verändert keine Eigentumsrechte; Moderation, Melden und Datenschutz vor öffentlichem Betrieb vorsehen.

## Gemeinsame Abenteuer
Vorschlag: getrennte Event-/Dungeoninstanzen, in die Spieler ihre Gottheit und eine kleine freiwillige Gruppe eigener Mythlets mitbringen. Spieler bleiben Gottheiten: Gelände formen, Schutz schaffen, Gegner umlenken, Wunder kombinieren und Bewohner unterstützen; Bewohner handeln selbstständig mit wenigen Gruppenbefehlen. Keine komplexe Armee-Mikrosteuerung. Bossbeispiel: wandernder Inselkoloss, dessen Angriffe durch Schutzwälle, sichere Wege und kombinierte Wunder beantwortet werden. Respekt- und Angstfähigkeiten sind gleichwertig nützlich; keine verpflichtende Gesinnung. Solo-Varianten oder alternative Belohnungswege für normalen Fortschritt. Skalierung nach Teilnehmerzahl; Belohnungen pro berechtigtem Teilnehmer, serverseitig einmalig vergeben. Bewohner kehren zurück; vorläufig keine permanenten Verluste in gemeinsamen Instanzen. Verbindungsabbruch, Wiederbeitritt, Abbruch und Rückkehr absichern. Keine fremde Heimatwelt durch Eventfolgen verändern.

## Hosting und Fortschritt
Lokaler autoritativer Host für Solo und frühe Einladungen; ohne laufenden Host keine Besuche. Später optional dedizierte/persistente Hosts für veröffentlichte Welten, soziale Dienste und autoritative Eventinstanzen. Kein automatischer Cloudbetrieb im MVP. Weltzustand, Spielerprofil, weltbezogene Beziehungen und Eventfortschritt getrennt speichern. Lokale Admin-/Sandboxstände dürfen nicht ungeprüft gemeinsame wettbewerbsrelevante Belohnungen erzeugen. Authentifizierung, Hostingkosten, Plattform und Online-Integritätsmodell vor öffentlichem Betrieb entscheiden. Keine globale Simulation aller Welten.

## Umsetzung und Tests
P0–P3: Solo-Kern mit stabilen Welt-/Spieler-/Regions-IDs und autoritativen Aktionen. P4: zwei Clients, Einladung, standardmäßig lesender Besuch, explizite Mitbaurechte, Entzug, Rejoin, Save/Load. Danach Erkundungsregionen, Freundesliste und Weltverzeichnis, anschließend Clans, erste kleine Eventinstanz, Dungeons und Bosskämpfe. Öffentliche Veröffentlichung erst nach Rechte-, Moderations- und Lasttests. Tests: unerlaubte direkte/indirekte Änderung, Rechteentzug während Aktion, Clanwechsel, Sperre, unterschiedliche Sprachen, zwei getrennte Welten, doppelte Eventbelohnung, Rückkehr der Bewohner und Wiederbeitritt. Adminwerkzeuge für Rollen, Testkonten, Regionen, Eventstart, Belohnungsprüfung und Audit.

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


## Sprachen und Identität
Jeder Client wählt Sprache lokal; IDs und strukturierte Daten statt übersetzter Strings synchronisieren. Beziehungen je Mythlet und Gottheit; Besucher verändern sie nur mit ausdrücklicher Berechtigung. Persönliche Auren bleiben individuell; lokale Resonanz bleibt weltbezogen.

## Göttliche Megaprojekte und individuelle Megabauwerke
Siehe [Pantheon Wonders](pantheon-wonders.md). Seltene Weltevents aktivieren ein Megaprojekt; der erste bestätigte Abschluss durch Clan oder Einzelspieler gewinnt das dauerhafte Gebäude als Clanzentrale bzw. persönliches Gebäude. Individuelle Megabauwerke bleiben nicht kompetitive Langzeitprojekte. Wettbewerbskategorien, Frequenz und Nebenbelohnungen sind Vorschläge; Umsetzung nach Clan-/Eventbasis und Online-Integritätsprüfung, kein MVP-Blocker.
