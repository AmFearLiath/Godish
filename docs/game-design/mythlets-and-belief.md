# Mythlets, Verhaltenssystem und Glaube

**„Mythlets“ ist ein Arbeitstitel.**

## Ziel
Die Bewohner sollen eigenständig, charmant, emotional nachvollziehbar und gelegentlich urkomisch wirken, **ohne** eine aufwendige Gesellschaftssimulation vorauszusetzen.

## Minimales Bewohnermodell
- Stabile ID; Name, Aussehen/Variante und Spawnposition.
- Bedürfnisse: Hunger, Energie, Sicherheit.
- Persönlichkeitswerte: etwa Neugier, Ängstlichkeit, Geselligkeit und Tollpatschigkeit (Auswahl/Anzahl konfigurierbar).
- Zustand/Aktion: Erkunden, Sammeln, Essen, Ruhen, Reagieren, Bauen.
- Beziehung zu Gottheiten: Respekt (Vertrauen)/Angst/Glaube sowie temporäre Aufmerksamkeit je Spieler-ID, im Solo nur eine ID.
- Wenige zeitlich begrenzte Erinnerungsmarker (z. B. „hat Nahrung erhalten“), keine allumfassende Gedächtnissimulation.

## Entscheidungsmodell
Periodische Utility-/Prioritätsberechnung statt jedes Frame aufwendiger Planung:
1. Zwingende Bedürfnisse prüfen.
2. Validierte Aktionen anhand Umgebung und Persönlichkeit bewerten.
3. Aktion auswählen, zeitweise beibehalten, bei kritischen Änderungen abbrechen.
4. Animation und Debug-Begründung veröffentlichen.

Beispiel: Hunger hoch -> Nahrung suchen. Neugier hoch -> unbekannten Gegenstand betrachten. Nach göttlicher Nahrungsspende -> essen, aufblicken, Erinnerung speichern und Vertrauen erhöhen.

## Glaube als Rückkopplung
**Handlung -> Wahrnehmung -> Reaktion -> Glaube -> passende Freischaltung -> neue Handlung.**

- Jedes Ereignis trägt eine Aktionskategorie: Natur, Schutz, Chaos, Versorgung, Terraforming usw.
- Die Wahrnehmung hängt ab von Sichtbarkeit, Nähe, Mythlet-Eigenschaften und Wiederholung.
- Vertrauen und Glauben sind zu trennen: Ein Bewohner kann Angst vor einer machtvollen Gottheit haben.
- Der MVP nutzt nur wenige Aktionskategorien und zwei gleichwertige erste Freischaltungen (Fruchtsegen und Schreckensimpuls).
- Der Server entscheidet über gültige Ereignisse und Glaubensänderungen; Clients zeigen sie an.

## Humor und Lesbarkeit
- Reaktionen sind kontextsensitiv: Staunen, Freuen, Verwirrung, Flucht, verehrende Geste.
- Missverständnisse werden als seltene regelbasierte Ereignisse erzeugt (etwa Stein wird zum Kultobjekt).
- Humor darf keine zentralen Aktionen sabotieren; opt-in/konfigurierbare Häufigkeit.
- Gedankentexte werden über lokalisierte Templates mit Parametern statt fest codiert erzeugt.

## Fortschritt und Schutz vor Grind
- Glaubensereignisse besitzen Kontext, Ereignis-ID und cooldown-/diminishing-return-Regeln.
- Nicht endlos dasselbe Objekt anklicken, um Fortschritt zu farmen.
- Freischaltungen hängen an beobachteten Handlungstypen, nicht ausschließlich an universellem Punktestand.
- Frühe Wunder sind erreichbar, ohne dass Spieler eine bestimmte Persönlichkeit erzwingen.

## Erweiterungspunkte
Später: Freundschaften, Kultur, tradierte Geschichten, Religionen, Berufe, soziale Gruppen. Jeweils als Modul, das vorhandene Wahrnehmungs- und Ereignisdaten nutzt.

## Admin-/Testfälle
Hunger sofort ändern, Zielposition forcieren, Wahrnehmung eines Gottes setzen, Glauben erhöhen, Erinnerung ergänzen, Interaktionsreaktion auslösen, Entscheidungsgründe anzeigen; testen, dass alle Änderungen korrekt gespeichert und im Koop autoritativ sind.

## Verbindliche Erweiterung
Das [Divine-Identity-Konzept](divine-identity.md) konkretisiert die Beziehungen, Essenz, Ergebnisbewertung, visuelle Resonanz und beide Fortschrittspfade. Bei älteren vereinfachten Beschreibungen gilt diese Spezifikation vorrangig.
