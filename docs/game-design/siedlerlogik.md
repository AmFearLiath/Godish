# Warum geht eine Person in die Höhle und die andere zurück zum Dorf?

**Entwurf für GODISH · 16.12.2026** · [Gesamtplan](umbau.md) · [Interaktiver Versuch mit zwei Geschwistern](geschwister.html)

Das Ziel ist eine erkennbare Person. Der Spieler soll sagen können „Ich schicke Jonna mit. Sie kennt den Weg und lässt Orin nicht allein.“ Dass er dafür keinen Genwert kennen muss, ist Teil des Entwurfs.

## 1 · Was an Creatures besonders interessant ist

Im ursprünglichen Forschungsbericht beschreiben Steve Grand, Dave Cliff und Anil Malhotra ein Zusammenspiel aus Wahrnehmung, künstlicher Biochemie, einem lernenden neuronalen Netz und genetischen Vorgaben. Entscheidend für GODISH ist die Rückkopplung. Eine Handlung verändert innere Bedürfnisse. Deren Veränderung beeinflusst, ob eine ähnliche Handlung künftig eher gewählt wird. Ein hungriges Wesen macht mit Nahrung also eine andere Erfahrung als ein sattes. [Originalbericht der University of Sussex, Abschnitte zu Lernen und Biochemie](https://www.sussex.ac.uk/informatics/cogslib/reports/csrp/csrp434.pdf)

Das spätere [Genetics Kit Manual für Creatures 3, ab S. 30](https://shared.cloudflare.steamstatic.com/store_item_assets/steam/apps/1838430/manuals/Genetics_Kit_Manual.pdf?t=1640163808#page=30) beschreibt einen einfachen digitalen Chromosomensatz. Abschnitte beider Eltern werden kombiniert. Variationen können auch beim Kopieren entstehen. Gene beschreiben unter anderem Reizverarbeitung, neuronale Strukturen, Botenstoffe und Erscheinung. Einige werden erst in bestimmten Lebensphasen wirksam. Die Darstellung der ersten Forschung und das spätere Spielhandbuch beziehen sich auf unterschiedliche Entwicklungsstände.

**Entscheidung für GODISH.** Wir übernehmen die Trennung von Veranlagung, innerem Zustand und Erfahrung. Zunächst nutzen wir wenige nachvollziehbare Regeln mit begrenzten, lernenden Gewichten. Sie lassen sich in F3 untersuchen, über Spielstände erhalten und mit demselben Ausgangswert wiederholen. Ein großes neuronales Netz würde die erste Frage unnötig schwer prüfbar machen. Hat Eydis gerade wirklich etwas gelernt?

## 2 · Fünf Schichten einer Person

| Schicht | Inhalt | Was sich ändern darf |
| --- | --- | --- |
| Identität | Dauerhafte Kennung, Rufname, Herkunft, Eltern, Haushalt, gegebenenfalls Rolle in einer Geschichte | Name, Wohnung und Beruf können wechseln. Andere behalten ihre Erinnerung an dieselbe Person. |
| Digitales Erbe | Versionierte Folge begrenzter Werte, Herkunft je Abschnitt, Variation | Beim Erzeugen einmal bestimmen und mit der Person speichern. |
| Ausprägung | Krafthaushalt, Empfindlichkeit, Verhaltensneigungen, Größe, Gang, Stimmfarbe | Lebensphase und langanhaltende Bedingungen können die Ausprägung verändern. |
| Gegenwart | Hunger, Kraft, Anspannung, Schlaf, Gesellschaft, aktueller Auftrag, Ort und zugängliche Gegenstände | Laufende Simulation. Wahrnehmung ist auf den eigenen Ort, Sicht, Geräusche und erhaltene Nachrichten beschränkt. |
| Erfahrung | Kompetenzen, Vertrauen je Person und Gottheit, konkrete Erinnerungen, Erwartung je Situation | Erlebnisse ändern Erwartungen. Unterricht und Vorbilder übertragen Können. Die Erinnerung an einen Vorfall bleibt bei den Beteiligten. |

Noch vor Familiengründungen lohnt sich dieser Umbau. Heute erkennt `mind.gd` Orin an `m.id==1`, `belief.gd` Hald an `m.id==2`. `settlers.gd` ordnet Lieblingsarbeit über eine Liste zu. Das erschwert es, dieselben Unterschiede neuen Menschen zu geben. Wir legen die bekannten Figuren als geprüfte Ausgangsprofile an. Orins Hungerfaktor 1,3 und seine Pflaumenvorliebe sowie Halds bisherige Furchtreaktion bleiben bei der Umstellung reproduzierbar. Die Namen und Rollen der Geschichte werden nicht ausgewürfelt.

## 3 · Der erste digitale Erbsatz

Für den Versuch genügen vier Abschnitte mit je zwei Werten von 0 bis 100. Die Spanne beschreibt Variation innerhalb des Spiels. Ein hoher Wert ist kein allgemeiner Vorteil.

| Abschnitt | Werte | Sichtbare Wirkung und Preis |
| --- | --- | --- |
| A · Erkundung | Neugier, Orientierung | Prüft unbekannte Wege und findet zurück. Kann bei der Suche nach Neuem von der direkten Route abweichen. |
| B · Reaktion | Hilfsbereitschaft, Reizempfindlichkeit | Reagiert auf Rufe und leise Warnzeichen. Ein lauter Stollen kostet mehr Konzentration. |
| C · Haushalt | Erholung, Appetit | Bestimmt, wie Arbeit, Pause und Mahlzeiten ineinandergreifen. Gute Erholung und hoher Appetit können gemeinsam auftreten. |
| D · Ausdruck | Schrittlänge, Stimmfarbe | Sichtbare Familienähnlichkeit. Animation an die zurückgelegte Strecke anpassen. Eine tiefe Stimme verleiht keine Autorität. |

Später werden einzelne Wirkungen auf mehrere Werte verteilt. Hörvermögen ergibt sich zum Beispiel aus Empfindlichkeit, Aufmerksamkeit und aktuellem Lärm. Die Stimme bleibt ein künstlerisches Merkmal. Beruf, Moral, Loyalität, Erinnerungen, Beziehungen und erlernte Fähigkeiten sind keine angeborenen Befehle.

### Erzeugung und Vererbung

1. **Bestehende Bewohner.** Beim Laden eine reproduzierbare Personenkennung und ein passendes Ausgangsprofil ergänzen. Bewohner behalten Beruf, Bindungen und Geschichte. Unbekannte Vorfahren bleiben unbekannt. Das neue Profil ab dann mitführen.
2. **Neue Ankömmlinge.** Ein eigener Zufallsstrom aus Inselwert, eindeutiger Personenkennung und Profilversion wählt einen Ausgangssatz mit zusammenhängenden Merkmalen. Die Reihenfolge einer Animation oder eines Mausklicks beeinflusst die Vererbung nicht.
3. **Familien.** Beide Eltern liefern je eine Folge von vier Abschnitten. Der erste Abschnitt kommt zufällig von einem Elternteil. An jeder der drei Grenzen liegt die vorläufige Wechselchance bei 35 %. Wenn kein Wechsel stattfand, wird eine Grenze gewählt. Damit stammen bei diesem Versuch immer Anteile von beiden Eltern. Jeder Abschnitt kommt vollständig aus einer Quelle.
4. **Variation.** Nach der Kombination hat jeder der acht Spielwerte im Test 2 % Chance auf eine Änderung um 1 bis 5 Punkte in eine der beiden Richtungen. An den Grenzen auf 0 bis 100 begrenzen. Herkunft, tatsächliche Änderung und Regelversion speichern. Der F3-Versuch muss eine Abweichung ausdrücklich erzwingen können.
5. **Entwicklung.** Kleine Kinder beobachten und imitieren ungefährliche Tätigkeiten, Jugendliche lernen bei einer Bezugsperson, Erwachsene können alle Schichten übernehmen. Ältere Menschen dürfen Erfahrung weitergeben. Diese Phasen ändern Möglichkeiten und Animationen. Erst nach geprüfter Versorgung und freien Haushaltsplätzen aktivieren. Keine zufällige Alterung während der Abwesenheit des Spielers.
6. **Kulturelle Weitergabe.** Ein Ziehkind kann dieselben Lieder, Arbeitsabläufe und Tischsitten lernen wie ein leibliches Kind. Für Wissen zählt gemeinsames Handeln. Ein Kind kennt eine alte Fehde nur, wenn ihm tatsächlich davon erzählt wurde.

Die anfänglich absichtlich einfachen Regeln sind ein Spielmodell. Sie erlauben gezielte Abweichungen für Geschichten. Es gibt keine Rangfolge wertvoller Blutlinien und keine erbliche Sperre für einen Beruf. Die Familienplanung bleibt bei den Bewohnern. Der Spieler schafft Wohnraum, Zeit und Sicherheit.

## 4 · Wie eine Entscheidung zustande kommt

**Wahrnehmen.** Eine Siedlerin hört ein Klopfen, sieht einen Träger, kennt den Weg zur Bank. Steht die Wand noch, weiß sie nichts über die Truhe dahinter. Aus einem Geräusch kann ein Verdacht werden. Die Person nebenan kann ihn hören oder später erzählt bekommen.

**Zulässige Handlungen bilden.** Zuerst Sicherheit, gültige Reservierungen und kritische Bedürfnisse. Bei akutem Rückzug, auf dem Arm der Gottheit, während einer Übergabe oder ohne erreichbares Ziel scheiden unvereinbare Handlungen aus. Der bisherige Ablauf für Bewegung und begonnene Lieferungen bleibt. Eine kranke oder übermüdete Person darf ablehnen. Selbst ein Befehl erzeugt keinen Weg durch eine Wand.

**Abwägen.** Für freie Entscheidungen erst wenige Kandidaten vergleichen. Bedürfnis, Veranlagung, Arbeitsauftrag, Nähe, erwarteter Erfolg, Bindung und Risiko haben getrennte Beiträge. Alle 0,5 bis 1,5 Sekunden versetzt entscheiden und bei Gefahr sofort neu bewerten. Eine begonnene Tätigkeit nur wechseln, wenn die Alternative deutlich besser ist oder der Auftrag wegfällt. Als Versuch acht Punkte Vorsprung und zwei Sekunden Mindestdauer. Feste Reihenfolge als letzte Gleichstandsregel.

**Handeln und lernen.** Ein Auftrag führt eine Kennung, die vorherige Lage, die erwartete Folge und das Ziel mit. Die abgeschlossene Übergabe, die vermiedene Gefahr oder die Enttäuschung erzeugt genau eine Rückmeldung. Für die erste Version wird eine Erwartung je Tätigkeit und Kontext gespeichert.

~~~text
Rückmeldung = begrenzte Änderung der betroffenen Bedürfnisse und bestätigte Folgen
Neue Erwartung = alte Erwartung + Lernrate × (Rückmeldung − alte Erwartung)
~~~

Als erster Test gilt Lernrate 0,25 bei eigenen Erfahrungen und 0,10 beim Beobachten. Rückmeldungen liegen zwischen −24 und +24. Eine gesättigte Person kann kein zweites Mal denselben Hunger abbauen. Die Erleichterung eines Freundes zählt nur, wenn sie wahrgenommen wurde. Lob ergänzt die Erfahrung begrenzt. Es kann einen ausgesprochen schlechten Ausgang nicht beliebig überschreiben. Ein erzwungener Abbruch durch die Oberfläche lehrt nichts.

**Erinnern.** Kleine Rückschläge verändern kurzfristige Erwartungen. Ein besonderer Vorfall wie eine Rettung bekommt einen eigenen Eintrag mit Ort, Person, Zeugen, Ursache und Wiedergutmachung. Acht aktuelle Erlebnisse pro Person sind ein Startwert. Offene Geschichten und Abstammung werden getrennt gespeichert. Versöhnung kann eine Empfehlung ändern, ohne die alte Geschichte zu löschen.

### Durchgerechneter Versuch

Der [Browser-Versuch](geschwister.html) benutzt absichtlich vier Anlagen und drei mögliche Tätigkeiten. Beide Geschwister sind erwachsen, frei, haben gegessen und können alle drei Ziele erreichen. Ein Sack wartet auf Hilfe. Ein Seitengang ist zugänglich und es besteht noch kein Alarm. Der Versuch isoliert eine einzelne Entscheidung. Er enthält weder die vollständige Simulation noch die Lebensphasen.

~~~text
Belastung = Lärm × Reizempfindlichkeit / 100
Müdigkeit = 100 − Kraft
Erkunden  = 20 + 0,55 × Neugier + 0,15 × Orientierung + Erfahrung
              − 0,65 × Belastung − 0,25 × Müdigkeit
Helfen    = 15 + 0,55 × Hilfsbereitschaft + 0,18 × Bindung
              + 0,08 × Orientierung − 0,12 × Müdigkeit
Pause     = 6 + 0,68 × Müdigkeit + 0,22 × Belastung
~~~

Bei 35 Lärm, 80 Kraft und 60 Bindung erkundet Jonna mit 64,6 gegenüber 48,7 Punkten fürs Helfen. Leif hilft mit 70,6 gegenüber 19,3 fürs Erkunden. Nach einer schlechten Erfahrung mit Gewicht −24 hilft auch Jonna. Ihr Erbe blieb gleich. Der Schieberegler setzt zur Veranschaulichung die bereits gelernte Erwartung direkt. Im späteren Spiel entsteht sie schrittweise. Die Werte sind Vergleichspunkte, keine Wahrscheinlichkeiten.

## 5 · So wird die Person im Spiel lesbar

* **Aus der Ferne** hält Jonna am Abzweig inne, beugt sich zum Spalt und ruft. Leif dreht sich zum taumelnden Träger. Unterschiede in Blick, Haltung und Zeitpunkt gehen vor Zahlen.
* **Beim Zeigen** steht „Leif hilft Orin. Er kennt ihn seit der ersten Überfahrt.“ Nur tatsächlich gespeicherte Beziehungen dürfen als Grund erscheinen. Fehlt ein gemeinsames Erlebnis, genügt „Orin braucht Hilfe.“
* **Auf der Karte** stehen heutiges Vorhaben, ein erkennbarer Charakterzug und eine prägende Erinnerung. Über „Warum?“ sind die zwei stärksten Gründe und eine konkrete Alternative erreichbar. Die Karte darf auch zeigen, dass der Ausgang unsicher ist.
* **Im Familienbuch** verbinden Linien Eltern, Kinder und Bezugspersonen. „Gang wie bei Edda“ erscheint nur bei echter Ähnlichkeit. „Kochen bei Runa gelernt“ zeigt den anderen Weg der Weitergabe.
* **In F3** sind Rohwerte, Abschnittsherkunft, Zufallszustand, Bedürfnisse, Kandidaten, Ausschlussgründe, Lernspur und letzte Entscheidung sichtbar. Werte lassen sich in der Kopie ändern, die Zeit schrittweise bewegen und vom Prüfpunkt wiederholen. Das normale Spiel bleibt frei von Optimierungstabellen.

## 6 · Technische Reihenfolge und Gegenproben

| Stufe | Eingriff | Nachweis vor dem nächsten Schritt |
| --- | --- | --- |
| 1 · Identität | `sim.gd`, `archive.gd`, `catalog.gd` und Zugriffe über Listenposition prüfen. Bestehende Indexwerte zunächst als Kompatibilitätsabbildung behalten. | Format 11 mit drei, sieben und 18 Menschen laden. Nach Sortieren, Abriss und Umzug verweisen Pate, Küche, Schiff, Bett, Beruf und Hildes Bindung auf dieselben Personen. |
| 2 · Gründer | Orins Hunger, Halds Furcht, persönliche Vorlieben und Lieblingsarbeit in Profilen ausdrücken. Neue Auswahl neben der alten berechnen, ohne die Spielwelt zu verändern. | Gleicher Inselwert ergibt denselben alten Verlauf, solange die neue Wahl nur protokolliert wird. |
| 3 · Freie Wahl | Beim Leerlauf zwischen Helfen, Erkunden und Erholen entscheiden. Pflichtaufträge bleiben in der vorhandenen Simulation. | Gleiche Situation mit unterschiedlicher Anlage. Gleiche Anlage mit anderer Erfahrung. Ruhe verhindert endlose Wechsel. Niemand hungert wegen Neugier. |
| 4 · Gedächtnis | Fall Bettwäsche und später die Lehre für Brack mit bestätigter Folge und Zeugen verbinden. | Erinnerung, Vergessen einer Kleinigkeit, Versöhnung, doppelter Klick und Wiederbeitritt. Keine doppelte Wirkung. |
| 5 · Variationen | Erst in F3 mehrere Generationen aus gegebenen Ausgangswerten erzeugen. Danach neue Einwanderer variieren. | Für 1.000 Ausgangswerte Grenzen, Herkunft, Wiederholbarkeit, Variation und gültige Berufswahl prüfen. Nicht alle Nachkommen dürfen dieselbe Tätigkeit bevorzugen. |
| 6 · Familien im Dorf | Wohnraum, Pflege, Alter und Haushalte. Die bisherige Obergrenze ist an `book.names` und fest zugeordnete Rollen gebunden. Vor der ersten Geburt davon lösen. | Keine verdrängte Rettungsfigur. Bei vollem Dorf späterer Platz statt verlorener Person. Keine doppelte Geburt nach Laden. Beziehungen und Besuch bleiben korrekt. |

Für jede Stufe gelten [Werkstattpflicht und Spieltests](../technical/admin-and-testing.md). Bei weiteren Generationen nur geänderte Familienzweige an Besucher übertragen. Die Summe der laufenden Entscheidungen, Speichergröße und Dauer eines Spielstandswechsels jeweils gegen das Dorf mit 18 Menschen messen.
