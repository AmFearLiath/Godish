# GODISH · Von der ersten Handbewegung bis zur fremden Küste

**Umsetzungsplan · 16.12.2026 · Ausgangspunkt a3ff9dc, Speicherformat 11.** Die erste spielbare Fassung in Format 12 ist [Die letzte Glocke](die-letzte-glocke.md). Sie verknüpft Hand, Siedler und Grabung auf der eigenen Insel und hat bereits ein Ende mit zwei Folgen. Die größeren Vorhaben auf dieser Seite bleiben Entwürfe. Der [Prüfbericht](../production/spielstand.md) dokumentiert die Grenzen. [Siedler und Vererbung](siedlerlogik.md) vertieft die Simulation. Der [Versuch mit zwei Geschwistern](geschwister.html) läuft lokal im Browser.

**Meine Empfehlung** ist ein Umbau in der bestehenden Welt. Wir behalten die Insel, die Siedler, den grafischen Stil, die Werkzeugleiste und die bisher erworbenen Fähigkeiten. Zuerst wird die Hand verlässlicher. Danach sollen Menschen dieselbe Handlung unterschiedlich auffassen und sich daran erinnern. Eine kleine Mine liefert die erste gemeinsame Bewährungsprobe. Die Salzwiesen übertragen diese Entscheidungen auf einen ganzen Ort.

| Frage | Abschnitte |
| --- | --- |
| Was übernehmen wir und was kürzen wir? | [Leitidee](#1--was-sich-am-spielgefühl-ändern-soll) · [Bestandsaufnahme](#2--bestandsaufnahme-und-entscheidungen) |
| Wie spielt sich die erste Stunde? | [Einstieg](#3--vom-start-aus-spielen) · [Steuerung](#4--die-hand-wird-zum-wichtigsten-werkzeug) |
| Wo wird die göttliche Macht sichtbar? | [Stadt und Rivalen](#5--göttliche-macht-stadtleben-und-rivalen) · [UI, Bild und Ton](#6--ui-bedienkomfort-bild-und-ton) |
| Was geschieht unter Tage? | [Schieferkrone](#7--unter-der-schieferkrone) |
| Was kommt wann? | [Freischaltungen](#8--fortschritt-balance-und-sanfte-übergänge) · [Umsetzung und Tests](#9--baufolge-und-technische-abnahme) |

## 1 · Was sich am Spielgefühl ändern soll

Ein Siedler lässt einen Holzstamm fallen. Ich kann ihn selbst zum Bau bringen, einen Träger einweisen, den Weg am Hang glätten oder den Bau mit einem Wunder vollenden. Beim nächsten Stamm erkenne ich, was meine Hilfe bewirkt hat. Vielleicht ist der Träger schneller. Vielleicht hat er gelernt, dass es sich lohnt, auf mich zu warten.

Das ist die kleinste Probe für GODISH. **Anfassen, eine Reaktion sehen, eine Gewohnheit verändern, sich irgendwann entbehrlich machen.** Wenn der Weg einmal funktioniert, wendet sich die Aufmerksamkeit der nächsten Bucht zu. Die Siedlung arbeitet weiter.

| Gewicht im Entwurf | Worauf wir beim Spielen achten | Eigene Umsetzung |
| --- | --- | --- |
| Hauptspiel · Black & White 2 | Wie oft kann ich eine Lage unmittelbar mit der Hand lösen? Wie fühlt es sich an, wenn eine ganze Stadt auf mich reagiert? | Freies Greifen und Werfen, physisch wirkende Wunder, Göttertier, Städtebau, Einfluss, Gefolgschaft, Gegenmächte und konkurrierende Lösungen auf neuen Inseln. |
| Persönlichkeiten · Creatures | Erkenne ich einen Bewohner an einer Entscheidung, bevor ich seinen Namen lese? | Vererbte Veranlagungen, aktuelle Bedürfnisse, erlernte Erwartungen und Familiengeschichten. Die Unterschiede beginnen bei den Gründern. |
| Untertage · Dungeon Keeper 2 | Wage ich den nächsten Durchbruch, wenn meine Schicht erschöpft und der Rückweg lang ist? | Abbauflächen anzeichnen, autonome Arbeit, kurze Wege planen, Lager und Räume bauen, Kammern erkunden und auf Überfälle reagieren. |

Als Spieltest wollen wir etwa drei Viertel einer gewöhnlichen Sitzung über der Insel verbringen können. Persönlichkeit wirkt in jeder Minute. Die Höhle ist eine lohnende Nebenroute. Wer dort einen ganzen Abend verbringen will, darf das tun. Es gibt keine Quote im Spiel.

Als Bezugspunkte dienen die Interaktionen mit Hand, Einfluss und Wundern im [Handbuch von Black & White 2, S. 8 und 26–28](https://www.mogelpower.de/manuals/Black%26White_2_Handbuch_Englisch.pdf#page=8) sowie der Zusammenhang von Grabungsauftrag, Erschließung und Transport im [Handbuch von Dungeon Keeper 2, S. 8 und 17](https://retrogamer.biz/wp-content/uploads/2016/06/Dungeon-Keeper-2-Manual.pdf#page=8). Die folgenden Situationen, Figuren und Zahlen gehören zum GODISH-Entwurf.

## 2 · Bestandsaufnahme und Entscheidungen

Die drei Kataloge enthalten heute **40 Aktionen** einschließlich Ansichten, Werkzeugen und Bauplänen. Dazu kommen Aufträge an Personen und Gebäuden. Mehr gleichzeitig sichtbare Knöpfe würden das wichtigste Problem verschärfen. Eine passende Handlung ist oft schon vorhanden, sitzt aber hinter einer anderen Bedienfolge.

| Heute im Projekt | Entscheidung | Konkreter Eingriff |
| --- | --- | --- |
| Drei Gründer, Eydis winkt, Äpfel und Holz liegen bereit. | Behalten, Auftakt kürzen | Kein Pflichtfenster. Eydis schaut erst zur Hand, dann zum Apfel. Schon der erste Griff zeigt Schatten, Ziel und Reaktion. Auch Wegnehmen, Bauen und Ignorieren führen weiter. |
| `main.gd` unterscheidet beim Bewohner Klick, Ziehen und Schwung. `sim.gd` transportiert Gegenstände direkt an den Ablagepunkt. Bäume und Steine haben eigene Eingaben. | Vereinheitlichen | Ein Ablauf für Auswahl, Halten, Vorschau, Freigabe und Abbruch. Gewicht und mögliche Ziele unterscheiden weiterhin die Objektarten. |
| Holz im Zentrumsring bringt zwei Holz. Ein ungenutztes Bündel wird bei Bedarf geschützt. | Erweitern | Direkte Übergabe an eine Baustelle oder ein Lager zulassen. Der Ring bleibt eine gleichwertige Abkürzung. Den alten Ratsauftrag für beide Lieferwege zählen. |
| `mind.gd` prüft Schlaf, Essen, Obstgarten, Bau, Gebet und Arbeit in fester Folge. Orin hat Sonderregeln für Hunger und Pflaumen. Hald für Furcht. | Schrittweise ersetzen | Harte Bedürfnisse und gültige Dienste schützen. Zuerst nur freie Entscheidungen im Vergleichsmodus bewerten. Die bekannten Eigenheiten in Profile überführen. |
| Haus und Arbeitsplatz lassen sich in der Personenkarte zuweisen. Lieblingsarbeit ist an die Figurennummer gebunden. | Direkter machen | Über einem passenden Dach kurz verweilen, Vorschau lesen, loslassen. Eine Geste für eine Schicht, bewusste Bestätigung für den festen Beruf. |
| Mühle erzeugt regelmäßig Obst und Holz. Lager, Lieferung und Ausbau existieren. | Grundversorgung erhalten, Ausbau vertiefen | Der erste kleine Dorfhaushalt bleibt selbstständig. Erst zusätzliche Lieferungen, Schichten und Überschüsse benötigen Spezialisierung. Kein früher Hungerzwang. |
| Erste Hütte gibt mehrere Werkzeuge und Baupläne frei. Gebaute Gebäude werden kumulativ gezählt. | Entzerren | Vorhandene Rechte respektieren. Bei neuen Inseln nur den zum Anlass passenden Plan vorstellen. Folgebauten stärker an eine benutzte Einrichtung binden. Keine Kette aus Abriss und Neubau als beste Strategie. |
| Rat, Patenschaft, Wege, Oberflächen, Fliegen, Futterstelle, Lehrhalle und Post konkurrieren um Aufmerksamkeit. | Reduzieren | Gestaltung bleibt früh erreichbar. Höchstens ein vorgeschlagenes Vorhaben. Nebenwege melden sich an ihrem Ort. Bewusst angeheftete Aufgaben bleiben sichtbar. |
| Respekt, Furcht und Glaube werden je Person und Gottheit geführt. Titel entstehen aus Mittelwerten. | Behalten und vertiefen | Zeugen, Herkunft und Folgen verbinden. Neuer Zuzug darf keine erworbenen Fähigkeiten entziehen. Das Viertel am Kai kann anders reagieren als die Bewohner am Altar. |
| Ein kurzes Protokoll speichert bis zu 48 Ereignisse. Küche und Hof kennen konkrete Beteiligte. | Erweitern | Wenige dauerhafte Erinnerungen mit Ursache und Wiedergutmachung getrennt führen. Hildes erstes Ei wird die erste überprüfbare Geschichte. |
| Heute kommen 18 namentliche Menschen in einer festgelegten Reihenfolge. Die letzten benötigen bis zu 24 Essen und fünf Heimkehrten. | Wiederholung senken | Ab Person acht unterschiedliche Einladungsgründe. Alte Ansprüche bleiben gültig. Familien und Neuankömmlinge erhalten getrennte Plätze und stabile Identitäten. |
| Vier Inselerweiterungen belegen die Ecken. Reise und Küstenatlas sind getrennt. | Verbinden | Atlas zeigt bekannte Orte und Folgen. Logbuch führt die Fahrt aus. Fremde Siedlungen bekommen eigene Karten. Keine fünfte Landzunge über vorhandene Gebäude legen. |
| Der Felskeller war als später Raumversuch vorgesehen. | Vorziehen und ausbauen | Erste kleine Mine vor dem großen Wettstreit auf See. Sichere Arbeit vor Überraschungsfunden und Angriffen. Vertiefung freiwillig. |
| Kunststil, Holzrahmen, Originalmodelle, Licht, Meer und Geräuschsystem sind vorhanden. | Bewahren | Lesbarkeit über Blick, Bewegung, Kontakt, Material und Klang verbessern. Welt, Figuren und Bedienoberfläche behalten ihre gemeinsame Handschrift. |

## 3 · Vom Start aus spielen

Die Zeitfenster dienen der Beobachtung einer neuen Partie. Freischaltungen hängen an Taten und ihren Folgen. Abkürzungen und Vorleistungen zählen. Der Spieler kann jederzeit bei der Landschaft bleiben.

| Abschnitt | Was auf der Insel passiert | Was die Hand neu lernt | Was im Hintergrund bleibt |
| --- | --- | --- | --- |
| Erste Minute | Eydis winkt. Orin nähert sich demselben Apfel. Ich kann teilen, wegziehen oder eine Rinne zum Baum öffnen. | Greifen, sanft ablegen, mit Schwung werfen, eine Reaktion erkennen. | Kein Fenster mit Genen, Rat oder Ressourcentabelle. |
| Minute 1–5 | Ein Gründer sucht einen trockenen Schlafplatz. Auf flachem Boden wird die nächste mögliche Hütte beim Bauen sichtbar. | Hütte setzen und drehen, Holz zum Ring bringen, Gelände richten. Ein Bewohner beginnt selbst zu bauen. | Ein einzelner Hinweis auf **B** oder **K**, sobald er gebraucht wird. |
| Minute 5–12 | Runa zieht bei Platz ein. Brack untersucht am Strand etwas, das die Hand bewegt hat. | Bewohner zu einer Schicht bringen. Brack darf eine Übergabe beobachten. Der Hof wartet. | Bei Holzknappheit zeigt die Hand zuerst ein Bündel, später einen Baum. |
| Minute 12–25 | Die Küche braucht zwei bekannte Menschen und vier Holz. Alternativ führen **J** und das Leuchtfeuer direkt ans Meer. | Essen oder erste Rettung. Ein kleines Wunder wirkt entweder gezielt oder über eine Fläche. | Das Spiel führt das gewählte Vorhaben fort. Der andere Weg bleibt offen. |
| Minute 25–45 | Ein freies Bett, eine Rückkehr und eine Mahlzeit ändern das Dorf. Der erste Besucher geht vom Steg durch den Ort. | Brack korrigieren, einen Betrieb verbessern, am Fuchskap einen Außenposten versorgen. | Inselrat schlägt nur dann etwas vor, wenn eine Entscheidung ansteht. |
| Minute 45–60 und darüber hinaus | Je nach Spielweise wartet der erste Brauch, die zweite Rettung mit Hühnerholm oder die Schieferkrone. | Erste eigenständige Routine beobachten. Einen neuen Ort durch Handarbeit, Bewohner oder ein Wunder erschließen. | Kein Pflichtabschluss aller drei Wege in einer Stunde. |

**Wenn die erste Hilfe ausbleibt.** Eydis darf selbst essen. Beim nächsten geeigneten Objekt bleibt die Vorführung möglich. Wer zuerst eine Hütte baut, bekommt die Holzreaktion vor der Apfelreaktion. Wer zuerst erschreckt, sieht, wer ausweicht und wer sich schützend vor einen Freund stellt. Wiedergutmachung ist sofort möglich.

**Wenn die Insel bereits weit ist.** Beim Laden gibt es eine kurze, wegklickbare Zusammenfassung mit höchstens drei konkreten Gelegenheiten. Brack bei der nächsten sicheren Küste, eine bestehende Person mit ihrer aktuellen Absicht und gegebenenfalls der Eingang unter der Schieferkrone. Die neue Einführung startet nur auf Wunsch. Der Spieler verliert weder Schnellplätze noch bekannte Pläne.

## 4 · Die Hand wird zum wichtigsten Werkzeug

Ein Griff besitzt einen eindeutigen Eigentümer und ein Ziel. Die Kamera, die Oberfläche und die Welt dürfen dieselbe Eingabe nur einmal verbrauchen. Alle Angaben gelten auch bei vertauschten Maustasten.

| Absicht | Bedienung | Rückmeldung und Abbruch |
| --- | --- | --- |
| Untersuchen | Zeigen, kurz primär klicken | Name, Tätigkeit, wichtigster Grund direkt am Objekt. Klick öffnet die kleine Karte. Beim Ziehen öffnet sie sich nicht. |
| Aufnehmen | Primär drücken und ziehen | Die heutige Schwelle von 8 Pixeln als Ausgangspunkt an die UI-Skalierung anpassen. Finger schließen sich, ein Bodenschatten bleibt. Ein reserviertes Objekt nennt den Besitzer. |
| Tragen und ablegen | Langsam loslassen | Geisterbild am Ziel, bei Übergaben zusätzlich das Symbol des Empfängers. Ein Apfel kann zum Mund, zur Küche, zur Schnecke, zum Trog oder auf den Boden gelangen. |
| Werfen | Kurz beschleunigen und loslassen | Die bestehende Bewegungsauswertung über etwa 120 ms dient als Ausgangspunkt. Gekrümmte Vorschau ab erkennbarer Wurfabsicht. Gewicht begrenzt Weite. Pause über dem Ziel beendet den Schwung. Abschaltbar. |
| Person einsetzen | Auf freie Werkbank oder Eingang ziehen | Nach kurzer Ruhe am Ziel erscheint „Eine Schicht helfen“. Über dem Wohnplatz erscheint „Hier einziehen“. Dauerhaften Umzug oder Berufswechsel separat bestätigen. Schwung löst keine Zuweisung aus. |
| Natur bearbeiten | Hand zieht Baum oder Stein. Strg + Klick verwertet nach Freischaltung. | Wurzeln, Widerstand und Erde zeigen Gewicht. Eng benachbarte Steine bleiben möglich. Bewusstes Entfernen bleibt im Naturwerkzeug. |
| Bauen und gestalten | **B** Katalog, **Q/E** drehen, **P** Wege, **T** Boden. Werkzeug bleibt aktiv. | Vorschau zeigt Kosten, Zugang und blockierte Stellen. Bestehende Höhenwerkzeuge und Rückgängig behalten. Vor Abriss über Umschalt + Klick erst das Ziel markieren und Bestätigung verlangen. |
| Wunder wirken | Ein bekanntes Wunder in die Hand nehmen. Kurz abgeben oder gedrückt über die Fläche führen. | Vorschau von Wirkung, Empfängern und Essenz. Auf gültigem Boden ist jeder bezahlte Teil sichtbar. Über UI, Pause und Abbruch endet der Verbrauch sofort. |
| Kamera | Mit leerer Hand freien Boden greifen und die Welt unter dem Cursor ziehen. Mausrad zoomt zum Zeiger, sekundär ziehen dreht, freie Bewegung und **V** bleiben. | Sekundärklick ohne Ziehen bricht die aktuelle Stufe ab. Im Flug den Zeiger beim Öffnen einer Karte freigeben. Beim Schließen keine ungewollte Kameradrehung. |
| Zurück | **Esc** oder sekundär klicken | Erst gehaltenes Objekt sicher freigeben, dann Auswahl oder Untermenü, dann Werkzeug, zuletzt Pause. Fokusverlust und Verlassen des Fensters dürfen keinen Wurf auslösen. |

**Konflikte am Mauszeiger.** Ein bereits gehaltener Gegenstand gewinnt vor einem neuen Ziel. Währenddessen keine Hovermenüs öffnen. Ein aktives Bau- oder Malwerkzeug verarbeitet den Boden vor der Hand. Bei leerer Hand gewinnt das tatsächlich sichtbare Objekt vor einem dahinterliegenden Dach. Bei dichtem Gedränge vergrößert kurzes Verweilen die Auswahl unter dem Zeiger. Zeigt die Vorschau „Trog“, darf die Freigabe niemals ungefragt den danebenstehenden Koch treffen.

**Kameraprobe.** Der angefasste Geländepunkt bleibt beim Verschieben unter dem Zeiger. Beim Drehen über einem Dorfplatz bleibt der Platz im Blick. Die Kamerahöhe folgt Hängen weich. Durch Baumkronen verdeckte Figuren werden per Umriss sichtbar. Die ausgewählte Person bleibt beim Öffnen der Karte im freien Bildbereich. Nach dem Schließen springt die Kamera nur zurück, wenn der Spieler zwischenzeitlich keine eigene Kamerabewegung begonnen hat.

**Materialprobe.** Ein Apfel rollt einen Hang hinab und treibt kurz im Wasser. Ein Holzbündel schwimmt und kann an Land gezogen werden. Ein Stein sinkt mit einem kurzen dunklen Ring. Wichtige Einzelstücke werden ans nächste erreichbare Ufer gespült. Eine Person im Wasser behält ihre bestehende Rückkehr ans Land. Die Vorschau unterscheidet Wurf und Übergabe. Im ersten Schritt berechnet der Gastgeber Flugzeit, Aufprall und Endzustand nur für bewegte Objekte. Ruhende Landschaftsobjekte brauchen keine dauerhafte Physiksimulation.

**Ressourcen ohne Doppelbuchung.** Zuerst nur das vorhandene Bündel am Ring und am Lager gleich behandeln. Für echte Baustellenlieferungen erst Teilfinanzierung einführen. Beim Setzen eines Bauauftrags wird eindeutig zwischen bezahltem und noch offenem Holz unterschieden. Ein bereits bezahlter Bau nimmt kein zweites Mal Material an. Restwerte gehen sichtbar ins Lager. Abbruch erstattet ausschließlich verbuchtes Material nach derselben Abrissregel wie vergleichbare Bauten. Die Hand, ein Träger und Brack können dasselbe Bündel nur einmal liefern.

## 5 · Göttliche Macht, Stadtleben und Rivalen

### Die ersten drei Wunder

Die bestehenden Wunder bleiben verfügbar. Drei Übungen zeigen früh, wie dieselbe Handbewegung je nach Empfänger andere Folgen hat. Jede Wirkung braucht eine erkennbare Quelle und einen tatsächlichen Nutzen oder Schaden. Bloßes Wiederholen über einer leeren Fläche erzeugt weder Glaube noch Fortschritt.

| Übung | Gezielt | Als Fläche | Spätere Folge |
| --- | --- | --- | --- |
| Segen am Tisch | Eine erschöpfte Köchin gewinnt genug Kraft, um ihre Arbeit zu beenden. | Mehrere Menschen erhalten je eine kleinere Erholung. | Freiwillige melden sich für das nächste Essen. Dieselbe Person kann nur nach neuer Arbeit erneut profitieren. |
| Donnerwort | Eine unterbrochene Schicht erhält sofort Aufmerksamkeit. | Eine Gruppe räumt den markierten Bereich. | In der Höhle kann das die Flucht erleichtern. Bei grundlosem Einsatz meiden Zeugen die nächste Schicht. |
| Atemholen | Eine kleine überflutete Passage wird vorübergehend trocken. | Die Wasserlinie weicht entlang einer Bucht zurück. | Eine Herde entkommt oder ein Zugang wird sichtbar. Schaumgrenze und Ton kündigen die Rückkehr des Wassers an. |

**Kosten und Gegenmittel.** Erst den Tischsegen als Erweiterung eines vorhandenen Effekts testen. Beim Flächeneinsatz wird dasselbe Wirkungsbudget verteilt. Bei Geste oder Klick muss die gleiche Wirkung gleich viel kosten. Gebet kostet verfügbare Arbeitszeit. Ein Altar macht die Quelle sichtbar. Eine Grundversorgung mit Essenz und eine weltliche Lösung bleiben erhalten. Ein Wunder kann einen Notfall abkürzen, eine gut gebaute Straße spart über viele Lieferungen mehr.

### Eine Stadt, die für ihren Gott wirbt

Die erste Hütte bietet Ruhe, die zweite bildet mit der Küche einen Hof. Ein tatsächlicher Fußweg zum Steg macht ihn zum Ankunftsort. Benutzte Höfe bekommen Bank, Wäsche, Holzstapel und abends Licht. Ein ausgebautes Haus verändert Dach, Anbau, Zugang und Innenlicht. Die Vorschau zeigt schon vor dem Ausbau die neue Grundfläche. Wert entsteht durch Nutzung. Zwanzig unbewohnte Hütten überzeugen niemanden.

| Betrieb | Heute erhalten | Neuer Grund, ihn zu besuchen |
| --- | --- | --- |
| Hütte, Küche, Kräuterhaus | Schlaf, Essen, Pflege | Gastgeber, Familienbesuch, Erholung nach einer misslungenen Schicht. |
| Mühle, Lager, Wege | Eigenproduktion und Holzlieferung | Der Standort beeinflusst die Zeit bis zur tatsächlichen Übergabe. Auf einen Engpass klicken zeigt den unterbrochenen Abschnitt. |
| Altar, Lehrhalle, Rat | Essenz, Ausbildung, Traditionen | Ein Zeuge schlägt einen Brauch vor. Eine geübte Person kann jemandem die Arbeit zeigen. |
| Garten, Futterstelle, Stall | Patenschaft, Früchte, Hilde und Ei | Küchenreserve, Tierpflege und die persönliche Folge aus dem Fall Bettwäsche. |
| Leuchtfeuer und Küsten | Rettungen, Erweiterungen, Yrsa | Gastankunft, Handel, Einladung auf eine fremde Insel und Schiffsversorgung. |
| Schmiede und Bäder | Bestehende Effekte und Ausbaustufen | Fundstücke identifizieren, Verschlüsse für die Mine herstellen, übermüdete Rückkehrer versorgen. |

**Herrschaft zeigt sich im Alltag.** Freiwillige Helfer reagieren langsam, arbeiten dafür ohne ständige Aufsicht weiter. Zwang kann eine kritische Lieferung retten, verschiebt danach die Erholung und kann Beschwerden auslösen. Hoher Respekt und hohe Furcht dürfen sich überlagern. Am selben Kai steht dann ein voller Tisch neben einem streng bewachten Speicher. Beziehungen und Sichtbarkeit ändern sich pro Ort und Zeuge. Eine einmalige falsche Bewegung legt keine Laufbahn fest.

**Brack ist Schüler und später Stellvertreter.** Sein erstes Experiment bleibt die Unterscheidung zwischen Tür und Person. Danach folgen ein angeleiteter Transport, eine Rettung und das Hüten einer Herde. Mit einem Zeichen verbleibt er an einem gewählten Ort, bis er gerufen wird oder eine Pause braucht. Jeder Auftrag hat eine sichtbare Grenze und ein Abbruchsignal. Die Ausführung beeinflusst die Meinung der Zeugen. Er kopiert nur beobachtete, ausdrücklich lehrbare Dinge. Die [Entwürfe für Brack und den ersten Brauch](goettertier.md) bleiben bestehen.

**Fremde Orte und Widerstand.** Die Hand kann zuhause unverändert gestalten. Auf einer fremden Insel reichen direkte Eingriffe zunächst bis zu einem gelandeten Schiff, einem einladenden Haushalt oder einem tätigen Begleiter. Sichtbare Spuren der Bewohner verbinden diese Orte. Versorgung und erfüllte Zusagen erweitern das Gebiet. Ein verlorener Außenposten unterbricht einen Vorteil, lässt aber die Rückreise offen. Die Konkurrenz handelt in sichtbaren Schritten, etwa durch eine eigene Fähre, ein Schutzversprechen oder das Beanspruchen der Schleuse. Eine Meldung nennt Ort, nächste Folge und mögliche Reaktion.

**Erstes großes Ziel.** Das Salzdorf übersteht eine Springflut. Drei Wege führen dahin. Eine attraktive sichere Siedlung gewinnt freiwilligen Zuzug. Durchsetzen einer eigenen Schicht am Damm bringt früh Abgaben und spätere Ablösungsforderungen. Ein Vertrag mit dem Fährmann teilt Kosten und eröffnet eine gemeinsame Route. Wer die Flut verliert, kann bei der nächsten Überfahrt aus der beschädigten Lage heraus weiterspielen. Die neue Ordnung zeigt sich bei der Rückkehr an Steg, Speicher oder Leuchtfeuer. Erst nach dieser Probe weitere Rivalen und organisierte Dorfaufgebote planen.

## 6 · UI, Bedienkomfort, Bild und Ton

### Aufteilung des Bildschirms

Die vorhandenen Holzrahmen, Beschläge, kleinen Symbole und warmen Schriftfarben bleiben. Neue Informationen erscheinen bevorzugt dort, wo der Spieler bereits hinschaut. Bei geringer Bildschirmhöhe zuerst Fläche freigeben, danach Inhalte in eine scrollbare Karte verschieben. Texte bleiben lesbar.

| Bereich | Geplante Standardansicht | Bei Bedarf |
| --- | --- | --- |
| Oben links | Kleine Symbolleiste für Atlas, Dorf, Rat, Reise, Flug und Pause. Bekannte Funktionen über ihre bisherigen Tasten. | Symbole erst zum passenden Anlass hervorheben. Infotext nennt Taste und anstehenden Vorgang. Keine Zähler auf jeder Schaltfläche. |
| Oben rechts | Titel sowie Glaube, Essenz und benötigter Vorrat. | Respekt und Furcht gemeinsam aufklappen. Beim Bauen Materialbestand und Reservierung, auf See Glut, unter Tage Lagerplatz und Schichtstärke. |
| Darunter | Ein nächster Schritt. Bei akuter Gefahr ersetzt eine Warnung den Vorschlag. | Pins bleiben gespeichert. Weitere Ziele erhalten eine aufklappbare Zeile. Nach Entwarnung vorheriges Ziel zurückholen. |
| Links | Beim Anklicken eine kompakte Karte mit Porträt, Tätigkeit, wichtigstem Grund und bis zu drei passenden Aktionen. | Vertiefung für Beziehungen, Arbeit, Erinnerungen, Bedürfnisse. Die beobachtete Person bleibt daneben sichtbar. |
| Unten mittig | Bekannte Hover-Leiste und persönliche Schnellplätze. Freie Hand immer erreichbar. | In der Mine wechseln die Gruppen für Gelände und Bau zu Abbau und Räumen. Beim Verlassen Oberflächenwerkzeug, Größe und Kamera wiederherstellen. |
| Unten links | Nur die für die aktuelle Geste gültigen Tasten und das Ergebnis beim Loslassen. | Ungültiges Ziel erklärt genau einen Grund und einen Ausweg. |
| Unten rechts | Kurze, zusammengefasste Rückmeldungen mit Textschatten. | Chronik speichert die Geschichte. Keine Warteschlange veralteter Warnungen. |
| Mitte | Hand, Schatten, Ziel, Blickkontakt und Bewegung. | Kurzer Meilenstein nur bei einer neuen Möglichkeit wie erster Heimkehr oder erstem Kontakt. Laufende Lieferungen und Schichtende bleiben am Objekt. |

Die [heutige Arbeitsplatzkarte](../screens/haven-job.png) nimmt auf 1920 × 1080 fast die gesamte Höhe ein. Im nächsten Entwurf startet sie mit einer kurzen Aussage wie „Eydis wartet auf den Rückweg zur Mühle.“ Direkt darunter stehen „Weg zeigen“, „Ablösen“ und „Mehr“. Die jetzige Liste mit allen geeigneten Gebäuden bleibt als Detailansicht erhalten. Im normalen Spiel stehen weder genetische Zahlen noch interne Gebäudenummern an erster Stelle.

**Beispiel für einen Griff in der Mine**

~~~text
[Atlas] [Dorf] [Rat] [Rückkehr ↑]                      Lager  8/12     Schicht  2/3
                                                       Nordgang · Scharren
                                                       [Zeigen] [Rückzug]

                          Hand hält einen Holzträger
                            └─ Stütze ergänzen
                               Rückweg bleibt offen

Loslassen · einsetzen     [Hand] [Graben] [Räume] [Dienste] [Wunder]      Fund gesichert
Sekundär · abbrechen
~~~

### Eingabe und Darstellung aus einem Zustand ableiten

* Die Vorschau liefert Ziel-ID, Handlungsart, Kosten, gültige Fläche, Warnung und Alternative. Cursor, Karte und Ausführung verwenden dieselbe Auskunft. Bei Freigabe prüft der Gastgeber Ziel und Besitz erneut.
* Kontextwechsel räumen Ziehen, Kamerafang, Geisterbilder und temporäre Reservierungen auf. Die Hand darf kein Objekt durch ein offenes Menü werfen. Hover darf beim Weg zur Untergruppe die Auswahl nicht schließen.
* **Alt** ist heute für Schnellplätze und Planieren relevant. Kurzes Antippen ohne weitere Aktion wechselt die Leiste. Gedrückthalten während einer Geländegeste löst nur Planieren aus. **Q** darf beim Drehen im alternativen Tastaturlayout nicht zugleich die Kamera verschieben. Tastenbelegung, vertauschte Maus und reduzierte Bewegung gemeinsam prüfen.
* Die Hand ist eine eigene räumliche Erscheinung aus dunklem Glas, feinen Lichtadern und Messingkonturen. Die Fingerspitzen bleiben neben dem exakten Trefferpunkt. Im Flug sitzt das Zielmerkmal in der Mitte. Wer es schlicht möchte, behält den kleinen Zeiger.
* Die [Natur- und Bauansicht](../screens/wild-plans.png) behält Vorschau und Auswahl. Eine Karte pro Entwurf mit Nutzen, Kosten, Zugang und nächster Ausbaustufe. Gesperrte Pläne zeigen eine erreichbare Voraussetzung und können beobachtet werden. Die Schnellleiste bleibt frei von unbenutzbaren Kopien.

### Effekte als Rückmeldung

| Moment | Bild und Animation | Ton und Alternative |
| --- | --- | --- |
| Greifen, Gewicht, Ablegen | Finger schließen, Objekt hängt leicht nach, Bodenschatten zeigt Höhe. Bei schwerem Stein setzt zuerst eine Kante auf. | Holz knarzt, Kies rieselt, Stoff raschelt. Kurzer Kontaktring auch ohne Ton. |
| Gabe oder Einschüchterung | Empfänger nimmt Blickkontakt auf, Zeugen wenden sich zu. Erinnerung erscheint kurz am Beteiligten. | Ein Atemzug, ein Wort oder auffällige Stille. Kein Glockenton pro Zeuge. |
| Wunder | Aufladung in der Hand, klarer Wirkungsrand, danach lokale Veränderung an Wasser, Gras oder Personen. | Räumliches Anschwellen mit eindeutigem Ende. Reduzierte Effekte erhalten Rand, Richtung und Zeitpunkt. |
| Gelände und Abbau | Vorschau für Einschnitt, Schuttwurf zur freien Seite, Staub fällt rasch ab. Loses Geröll zeigt Tiefe. | Unterschiedliche Resonanz bei massivem und hohlem Fels. Parallel sichtbare Risse oder abrutschender Sand. |
| Neue Gefahr | Arbeiter halten inne, schauen zum Ursprung, Rückweg und bedrohte Personen leuchten mit unterschiedlicher Form. | Geräusch aus dem betroffenen Gang. Richtungszeichen und Klartext funktionieren ohne Stereo, Farbe oder Kamerawackeln. |

Die vorhandene Effektwiedergabe in `main.gd` schrittweise nach Welt, Oberfläche, Stimme und Alarm trennen. Wiederholte Schläge zu einer Arbeitsschleife mischen. Höchstens ein dominanter Hinweis zugleich. Kritische Warnungen verdrängen Komfortklänge. Im Flug mehr Wind, in Stollen kürzere dumpfe Reflexionen. Hochkontrast, stumme Wiedergabe, verringerte Bewegung und Bedienung ohne präzise Wurfgesten gehören zur Abnahme.

## 7 · Unter der Schieferkrone

### Vom Felskeller zur Mine

**Zugang.** Nach Besiedlung der Schieferkrone und der ersten Holzlieferung ans Lager bemerkt ein Bewohner kalte Luft aus dem Fels. Die neue direkte Übergabe mit der Hand zählt ebenso wie eine automatische Lieferung. Das ist wichtig, denn die Fracht in `craft.gd` setzt heute Yrsas abgeschlossene Geschichte voraus. Diese Voraussetzung bleibt für den automatischen Betrieb bestehen. Eine erfolgreiche Lieferung künftig dauerhaft vermerken. Fehlt im alten Stand ein eindeutiger Beleg, genügt bei besiedelter Schieferkrone die bestehende betriebsbereite Verbindung oder eine neue Lieferung. Ein bereits volles Lager zählt als versorgt. Am Eingang wählt man „Hinabsehen“. Kamera, Auswahl und Arbeitsbereich werden für den Rückweg gemerkt.

**Ort.** Zuerst eine getrennte, von oben einsehbare 24 × 24-Felder-Kammer mit Felswänden, beleuchteten Arbeitsstellen und eigenem Wegenetz. Die Oberfläche bleibt das bestehende Höhenfeld. Der Eingang ist eine Verbindung zwischen zwei Orten. Wird der Hang umgeformt, setzt sich der Ausgang auf den nächsten freien, erreichbaren Punkt der Region. Sind alle Wege weg, bleibt die Rückkehr zum Dorfzentrum möglich. Eine Kamera schneidet kein sichtbares Loch in die Insel.

**Eine Schicht spielen**

1. Ziehe mit der Hand über sechs Felder. Die Vorschau zeigt Kosten, Front, erreichbaren Abholpunkt und freie Lagerplätze. Erneutes Markieren entfernt einen offenen Auftrag. Bereits abgebauter Fels bleibt weg.
2. Wähle eine freiwillige Schicht oder weise vorübergehend jemanden zu. Ein einzelner Mensch kann graben und tragen. Ein zweiter sorgt für Transport. Niemand muss seine Küche gleichzeitig unter und über Tage bedienen.
3. Die Arbeiter beginnen an der erreichbaren Kante. Erst nach Öffnen eines Felds werden Nachbarn zugänglich. Ein Sack Stein liegt wirklich auf dem Boden, wird reserviert, geholt und im Lager verbucht. Ein voller Speicher hält den Abbau geordnet an.
4. Eine trockene Nische enthält die erste sichere Fundsache, einen alten Fahrplan mit einer noch unbekannten Anlegestelle. Wer die Mine auslässt, findet die Route über die Schneckenpost. Ein zweiter Hinweis bereichert die Geschichte, ohne die Belohnung zu verdoppeln.
5. Zwei Wege öffnen sich. Links liegt eine sichere Steinader. Rechts glänzt Erz hinter einer hohlen Wand. An der Wand sind Kratzspuren. Lege eine Ruhebank an, sichere den Weg, erkunde die Wand oder brich sie gleich auf.
6. Bei Schichtende gehen Bewohner nach Hause. Ein erheblicher Fund verändert die Oberfläche, etwa ein neues Beschlagset an der Schmiede. Der Rat reagiert darauf, wer beim Zwischenfall geholfen hat.

| Vorkommen | Erste Verwendung | Begrenzung |
| --- | --- | --- |
| Stein | Vorhandene Gebäudeausbauten und Gestaltung | Die oberirdischen Steine bleiben eine vollwertige Alternative. |
| Eisenerz | Die Schmiede fertigt Beschläge für größere Förderkörbe und schnellere Umschläge am Kai. | Erst mit dem zugehörigen Ausbaurezept verfügbar. Kein Pflichtmaterial für bisherige Bauten. |
| Leuchtsalz | Vorübergehende Gangbeleuchtung, später bei Schiffsreisen eine zusätzliche Sichtmarke. | Seltene Funde. Gewöhnliche Beleuchtung bleibt kostenlos benutzbar. |
| Alte Kammer | Gestrandeter Bewohner, fremdes Siegel, Brief, Bauzeichnung oder eine Abkürzung | Einmalig je Kammer. Fund im Atlas vermerken. Keine Inselgeschichte hängt allein vom Zufall ab. |

Zuerst nur Stein, eine Überraschung und ein vollständiger Förderweg. Dann zwei Räume, ein Erzrezept und ein Angriffstyp. Keine zusätzliche Währung. Eine erschöpfte Kammer bleibt als Lager, Arbeitsraum oder Durchgang brauchbar. Neue Vorkommen gibt es in weiteren Regionen. Die erste Karte garantiert ausreichend Material für mindestens einen optionalen Ausbau.

### Überraschungsangriffe mit Vorzeichen

Die Art des Fundes steht beim Erzeugen der Kammer fest. Ihre Lage und Hinweise dürfen überraschen. Erneutes Laden würfelt den Inhalt nicht neu. Das erste gefährliche Vorkommen liegt abseits des sicheren Wegs. Das Spiel markiert Ungewissheit, es verrät keine genaue Gegnerzahl.

| Zeichen | Möglicher Vorfall | Was die Hand tun kann | Bleibende Folge |
| --- | --- | --- | --- |
| Scharren, verschwundene Obstkerne | Schachtkrabbler drängen durch den Durchbruch, werfen Träger um und fliehen mit einem Sack. | Rückzug markieren, ein Tier vom Träger pflücken, Futter abseits auslegen, Durchgang nach Evakuierung schließen. | Ein geborgener Sack bleibt erhalten. Sachschaden und erschöpfte Arbeiter sind reparierbar. Der Vorarbeiter beschwert sich über die Personalpolitik. |
| Flackerndes Leuchtsalz, Antwort auf Hammerschläge | Ein gestörter Felsbewohner stürmt auf den lautesten Arbeitsplatz zu. | Arbeit stoppen, mit einem Geräusch umlenken, beruhigen oder den Rückweg mit einem Schutzwunder freihalten. | Der Bewohner kann nach einer Einigung eine Abkürzung öffnen. |
| Feuchte Fugen, steigender Wasserstand | Ein Durchbruch zur Bucht setzt den tiefen Gang unter Wasser. | Hochweg markieren, Wasser vorübergehend zurückziehen, Vermisste suchen. | Nach dem Rückgang liegt unter Umständen ein neuer Seezugang frei. |

**Spielregeln für den Versuch.** Mindestens ein erreichbarer Ausgang. Vor dem ersten Angriff sichtbare und hörbare Vorwarnung für etwa acht Sekunden aktiver Spielzeit nach Öffnung. Nur ein laufender Zwischenfall. Maximal eine ungesicherte Ladung Verlust beim ersten Fehlschlag. Keine dauerhaften Todesfälle in der Lernphase. Bei Flucht blockierte Wege erneut prüfen. Eine Schließung, die Menschen einschließt, wird verhindert und nennt die fehlende Person. Ein erneutes Öffnen desselben leeren Raums erzeugt weder Beute noch neue Gegner.

**Während der Spieler wegschaut.** Grundversorgung beider Orte läuft. Ohne Freigabe wartet die Schicht vor einem unbekannten Durchbruch. Bei bereits laufendem Alarm außerhalb der Ansicht zieht sie sich selbstständig zurück. Eine kleine Richtungsanzeige erlaubt den direkten Sprung. Wer gerade ein Schiff rettet, verliert dadurch kein Dorf. Im Solospiel bleiben pausierende Menüs pausierend. Im Besuch bleibt die Gastgeberzeit maßgeblich. Eine Person und ihre Ladung haben zu jedem Zeitpunkt genau einen Aufenthaltsort.

**Raumplanung.** Eine Bank am Gang spart Wege, neben dem Steinbruch bringt sie wenig Erholung. Ein Zwischenlager erhöht den Durchsatz, bindet aber einen Träger. Ein kurzer sicherer Weg kann besser sein als ein großer Raum. Zuerst diese Unterschiede sichtbar testen, anschließend die Halle der Beschwerden und Bracks Suche aus eigener Perspektive. Für die Heimkehr bleibt der Rücksprung zur Außenkamera immer erreichbar.

## 8 · Fortschritt, Balance und sanfte Übergänge

### Freischaltpolitik

| Anlass | Unmittelbar nutzbar | Was zunächst leise bleibt |
| --- | --- | --- |
| Erste Insel | Hand, Blick, Pfad, einfache Höhen- und Bodenbearbeitung, Hütte, Natur, Flug | Komplexe Gruppen kompakt. Neue Spieler sehen Beispiele im Katalog, keine Wand aus Schlössern. |
| Erste Begegnung und erstes Dach | Persönliche Patenschaft nach Glauben, Mühle, Lager, Baumverwertung, Küstenbauplan und Brack | Die Kurswahl bleibt bis zum fertigen Leuchtfeuer zurückgestellt. Schiffsverfolgung braucht ein Schiff. |
| Zwei bekannte Menschen und Hütte | Küche, erstes gemeinsames Essen, Gespräch am Herd | Steuer, Aussöhnung und gezielte Einladung erst nach den bisherigen sozialen Erfahrungen. |
| Zweiter und dritter Bau | Kräuterhaus, Altar bei Glauben, Lehrhalle und Ausbau weiter anbieten | Vertiefende Lehre erst nach einem gelungenen Einsatz. Zunächst eine Probeschicht ohne Karriereentscheidung. |
| Erste Heimkehr und eine Mahlzeit | Futterstelle und erster Apfel für Hilde, Vorschlag für eine Reisegewohnheit bei echten Zeugen | Die zweite passende Heimkehr eröffnet den Hühnerholm. Kein vorgeschriebener Trog für die Abreise. |
| Küsten und Rat | Fuchskap, Schieferkrone, Hain, Geländevertiefungen und örtliche Betriebe bleiben bei ihren bisherigen Voraussetzungen. | Schieferkrone plus versorgtes Lager bietet die Mine an. Nur beim Betreten erscheinen ihre Werkzeuge. |
| Erster Brief, Veredelung, Hof | Versorgung und spätere Salzwiesen. Die Schäferin bleibt auch über eine zweite Fahrt erreichbar. | Weder Familiengründung noch Minenabschluss sind Pflicht für die Seefahrt. |
| Ab Yrsa | Freiwillige Berufszweige, zusätzliche Haushalte und eigene Entscheidungen der Bewohner. | Zahlenziele sind ein bestehender Ersatzweg. Neue Einladungen durch Geschichten, Dienst oder Entdeckung, nie doppelt für dieselbe Person. |

Alle bisherigen Schwellen zunächst als Vergleich erhalten. Beim Test der neuen Einladung ab Person acht erfüllt entweder das bisherige Ziel oder ein persönlich passendes Ereignis die Einladung. Freier Platz bleibt nötig. Ein konkretes Beispiel ist Tove, die nach Yrsas Gedeck mit dem ersten vollständig zugestellten Vorratskorb kommen könnte. Hat der Spieler bereits die Essen und Fahrten erbracht, steht die Einladung sofort bereit. Die sechs Gründungsfiguren und Yrsas Sonderplatz bleiben erhalten. Bei voller Insel kommt ein Besucher wieder, sobald Platz frei wird.

### Was bewusst kleiner wird

* Weniger Pflichtzahlenspiele, mehrfach identische Holzaufträge und wiederholte Einführungen. Ein erfüllter Schritt zählt auch dann, wenn er vor dem Hinweis stattfand.
* Weniger dauerhafte Symbole und globale Effektsalven. Pro Freischaltung eine unmittelbar probierbare Handlung. Weitere Rechte stehen im Buch und werden im passenden Kontext vorgestellt.
* Weniger persönliche Daueraufsicht. Die Küche, das Göttertier und die Mine können bei Unsicherheit warten, pausieren oder Hilfe suchen. Bei Abwesenheit des Spielers gibt es keinen Verfall.
* Erst eine reagierende fremde Siedlung, eine Tierart mit glaubwürdigem Lernen und ein vollständiger Stollen. Genetische Vielfalt hat Vorrang vor beliebig vielen austauschbaren Namen. Weitere Inseln folgen erst bei erkennbar unterschiedlichen Verläufen.
* Kein Neustartzwang, kein Pflichtangriff auf die Heimat, kein vollständiger Voxelumbau der Insel und keine neuen Menüs für jede Berufsart.

## 9 · Baufolge und technische Abnahme

Die Reihenfolge hier gilt für die gesamte Entwicklung. Die Kapitel in [Fortschritt](fortschritt.md) beschreiben den Inhalt. Eine spätere Erweiterung kann rückwirkend schon am ersten Dach sichtbar werden.

| Paket | Umsetzen und wiederverwenden | Neuer F3-Versuch und Freigabekriterium |
| --- | --- | --- |
| 0 · Ausgangslage | Mit `tests/play.gd`, `tests/workshop.gd` und einer frischen Insel Klickwege, Fehlgriffe, Zeit bis zur Hilfe und Bilder pro Sekunde aufzeichnen. | „Erste Hand“ mit drei Gründern. Zwei verschiedene Einstiege ohne Hilfemenü abschließen. |
| 1 · Hand und Rückmeldung | Eingaben in `main.gd`, Zielsuche in `stage.gd` und Ausführung in `sim.gd` über gemeinsame Zielauskunft verbinden. `interface/inspect.gd` und `hud.gd` komprimieren. | „Ein Apfel, drei Ziele“. Gabe, Fall, Abbruch, Schicht, überlappende Ziele und Loslassen über UI. Genau ein Ergebnis. |
| 2 · Menschen | Stabile Personenkennung und Profile vor dynamischem Zuzug. `mind.gd` im Vergleichsmodus, `belief.gd` und `village.gd` mit bestätigten Folgen. Der Fall Bettwäsche speichert die erste Folge. | „Geschwister“ und „Bettwäsche“. Identische Lage, verschiedene Entscheidungen. Gleiches Erbe, andere Vorgeschichte. Nach Umzug und Laden richtige Personen. |
| 3 · Macht und Lernen | Erstes dosierbares Wunder, Bracks Apfel, Zeugenschaft und Küchenbrauch. `settlers.gd`, `council.gd` und `craft.gd` teilen Reservierungen. | „Falsche Tür“. Umzug, Korrektur, Zeuge, verschwundene Hütte, Korb bei Abbruch zurück. |
| 4 · Dorf und Hof | Probeschichten, Ausbildungswahl, Hofdienst, Einladung statt Wiederholung. Tatsächlicher Gastweg zeigt den Nutzen der Bauten. | „Zwei freie Hände“. Ohne Eingriff essen und arbeiten. Ein zugewiesener Träger fehlt sichtbar bei seiner bisherigen Aufgabe. |
| 5 · Erste Schicht | Getrenntes Raster und Schichten, ein Steinweg, eine Kammer, Fund, Lager und Heimkehr. | „Kalte Luft“. Voller Speicher, Abbruch, abgetragene Oberfläche, Wiederbeitritt. Keine doppelte Person oder Ladung. |
| 6 · Der Durchbruch | Erster Angriff, Rückzug, Warnung, Räume und Schmiederezept. Zwei weitere Ereignisse bleiben für später. | „Es scharrt“. Vorwarnung, friedliche Lösung, Fehlschlag, erneutes Betreten und gleichzeitig aktive Rettungsfahrt. |
| 7 · Die Salzwiesen | Fremdes Ufer, Einfluss, Rivalin, Besucher und ein großes Wunder. Bestehende Navigation, Post und Frachten ausbauen. | „Die unterste Häuserreihe“. Drei Lösungen mit unterscheidbarer Folge bei der Rückkehr. |
| 8 · Generationen | Erst nach geprüften Personen-IDs, Wohnraum und stabiler Versorgung kommen Familienzuwachs, Lebensphasen und weitere Orte. | „Drei Generationen“. Abstammung, Lernen, alte Spielstände und volle Insel. Keine verdrängte Geschichtsfigur. |

### Technische Leitplanken

1. **Daten und Migration.** `archive.gd` validiert heute Format 11, feste Größen und Namen. Änderungen des gespeicherten Zustands bekommen versionierte Migrationen mit Kopie, Prüfung und Rückweg. Keine Referenz über wechselnde Positionen im Array auflösen. Rettung, Trog, Beziehungen, Rezepte und Schiffsladung mitprüfen. Die Höhle erhält ein eigenes Raster mit stabiler Ortskennung. Statische Daten aus dem Inselwert erzeugen, irreversible Änderungen speichern.
2. **Zeit und Kosten.** Der Simulationsschritt beträgt 0,1 s. Entscheidungen teurer als Bewegung zeitlich verteilen. Nur bei Ereignis oder neuem Ziel nach Wegen suchen. Inaktive Orte grob abrechnen, Nahrung, Reservierungen, Erschöpfung und Rückkehr genau erhalten. Ausführung im Vergleichsmodus ohne zusätzliche Zufallszugriffe auf den Weltgenerator.
3. **Besuch.** `visit.gd` verschickt heute etwa alle 100 ms den Spielzustand und bei Bedarf Geländedaten. Vor wachsenden Stammbäumen und Minenkarten Grunddaten einmal übertragen, Änderungen nach Revision. Gastgeber entscheidet über Aktionen, Zugriffsrechte, Erbe, Ereignisse und Beute. Bei Wiederbeitritt dieselbe Kammer und die richtigen Personen herstellen.
4. **Darstellung.** Originale, proportionierte Figuren mit Blicken, Gewichtsverlagerung und materialgerechten Animationen. Nicht sichtbare Stollen ausblenden. Bei 1080p und der bisherigen Referenzhardware zunächst 60 Bilder pro Sekunde anstreben. Bildzeit im 95. Perzentil, Spitzen bei Durchbrüchen und Speicher nach einer Stunde mit 18 Menschen vergleichen. Frühere Kamerafahrten über See sind kein Leistungsbeleg für die Mine.
5. **Werkstatt.** Bei jeder tatsächlichen Änderung Katalog, Werte, Voraussetzungen, spielbare Ausgangslage und `ROUTES` einschließlich dynamischer Ereignisse ergänzen. Versuche vor Handlung und Folge als getrennte Testkopien, DE/EN, Verhaltenstests, [Anleitung](../technical/admin-and-testing.md) und Prüfbericht im selben Schritt. `tools/check.ps1` sowie Sichtprüfung im Spiel. Die genannten neuen Szenarien sind Arbeitsnamen.

### Wie wir entscheiden, ob es Spaß macht

| Test | Zielwert für die erste Beobachtungsrunde | Wenn es misslingt |
| --- | --- | --- |
| Fünf neue Spieler ohne Anleitung | Mindestens vier geben oder werfen bewusst einen Gegenstand und lösen innerhalb von zehn Minuten ein zweites sichtbares Ergebnis aus. | Trefferfläche, Geste und Blickführung überarbeiten, bevor ein weiterer Hilfetext hinzukommt. |
| Zwei wiederkehrende Bewohner | Mindestens vier Spieler können einen Unterschied an einer Handlung erklären und eine Entscheidung durch Hilfe ändern. | Ursachen eingrenzen und die sichtbare Reaktion verstärken. Keine weiteren Gene hinzufügen. |
| Eine Schicht und ein Alarm | Spieler erkennen, woher der Angriff kommt und finden mit stummem Ton und ohne Farbcode einen Rückweg. | Vorzeichen, Sicht und Alarmzeit ändern. |
| Friedlich, streng, gestalterisch | Alle drei Partien erreichen einen neuen Ort. Mindestens zwei Wege lösen denselben Engpass. Kein Spieler braucht Furcht oder Minenmaterial für den bisherigen Fortschritt. | Pflichtengpass ersetzen und Vorleistungen prüfen. |
| Altstand und Besuch | Vorher und nachher gleiche bekannte Werkzeuge, Identitäten, Häuser, Fracht, Ressourcenbilanz und offene Geschichten. | Migration korrigieren, bevor weitere Inhalte freigegeben werden. |

**Erste konkrete Lieferung.** Eine neue Insel, drei erkennbare Gründer, ein Apfel, eine Holzlieferung, eine Probeschicht und die Erinnerung daran. Die gleiche Szene wird nach einem Umzug mit Brack wiederverwendet. Danach prüfen wir sie am Eingang einer Mine mit einem erschöpften Träger. Diese Wiederholung zeigt, ob die Hand tatsächlich überall dieselbe Sprache spricht.
