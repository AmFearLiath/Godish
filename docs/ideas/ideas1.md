# GODISH – Gameplay & Content Expansion

## 1. Allgemeiner Entwicklungsauftrag

Entwickle GODISH auf Grundlage des aktuellen Spielstands und der vorhandenen Projektdokumentation zu einem umfangreicheren, zusammenhängenden, unterhaltsamen und langfristig motivierenden Spiel weiter.

Die nachfolgenden Ideen dienen als kreative Grundlage für die weitere Entwicklung. Sie sind, mit Ausnahme der ausdrücklich verbindlichen Anforderungen an die Actionbar, keine starren Implementierungsvorgaben.

Übernimm weiterhin eigenständig die Verantwortung für Game Design, Gameplay, Progression, Balancing, technische Architektur, visuelle Gestaltung und kreative Weiterentwicklung.

- Bewerte die vorgeschlagenen Inhalte hinsichtlich ihres tatsächlichen spielerischen Mehrwerts.
- Kombiniere zusammengehörige Mechaniken.
- Entwickle eigene ergänzende Ideen.
- Vermeide isolierte Funktionen ohne Verbindung zum restlichen Spiel.
- Integriere neue Inhalte sinnvoll in den bestehenden Spielfortschritt.
- Erhalte die bereits erreichte Qualität, Bedienbarkeit, Atmosphäre und Performance.
- Bewahre den freigegebenen erwachsenen, atmosphärischen visuellen Stil.
- Entwickle den eigenständigen bissigen, trockenen und schwarzen Humor von GODISH weiter.
- Vermeide unnötiges Mikromanagement und übermäßig komplexe Simulationen.
- Berücksichtige Solo- und Multiplayer-Kompatibilität.
- Erweitere bei neuen Mechaniken ebenfalls die vorhandenen Verwaltungs-, Konfigurations- und Testwerkzeuge.
- Berücksichtige die vollständige Mehrsprachigkeit.
- Erhalte die modulare Erweiterbarkeit des Spiels.

Das Ziel ist nicht, möglichst viele Funktionen zu implementieren, sondern aus den vorhandenen und neuen Mechaniken ein zusammenhängendes Spielerlebnis zu erschaffen.

---

# TEIL A – VERBINDLICHE IMPLEMENTIERUNG

## 2. Dynamische Popup-Actionbar

**Dieser Bereich ist verbindlich umzusetzen.**

Die bestehende Actionbar im unteren Bildschirmbereich wird zu einer dynamischen, hierarchischen und datengetriebenen Actionbar weiterentwickelt.

### 2.1 Haupt-Actionbar

Die dauerhaft sichtbare Haupt-Actionbar enthält folgende Hauptkategorien:

- Bauen
- Terraformen
- Aktionen
- Zauber
- Bewohner

Die Hauptkategorien behalten ihre Position und bilden die grundlegende Navigation für die spielerischen Interaktionen.

Weitere Hauptkategorien dürfen bei tatsächlichem Bedarf ergänzt werden.

### 2.2 Popup-Actionbar

Beim Anklicken einer Hauptkategorie öffnet sich unmittelbar oberhalb der eigentlichen Actionbar eine zusätzliche Actionbar als Popup.

Diese enthält die zur ausgewählten Kategorie gehörenden Werkzeuge, Fähigkeiten, Aktionen oder Unterkategorien.

Beispiele:

**Bauen**
- Wohngebäude
- Versorgung
- Produktion
- Handwerk
- Transport
- Forschung
- Glaube
- Infrastruktur
- Dekoration
- Monumente
- Megabauwerke

**Terraformen**
- Gelände anheben
- Gelände absenken
- Gelände glätten
- Gelände einebnen
- Vegetation
- Wasser
- Landmassen
- Spezialisierte Terraforming-Werkzeuge

**Aktionen**
- Greifen
- Bewegen
- Werfen
- Rufen
- Zeigen
- Beschenken
- Loben
- Ärgern
- Einschüchtern
- Auszeichnen
- Weitere physische und emotionale Interaktionen

**Zauber**
- Wachstum
- Regen
- Donner
- Heilung
- Segen
- Flüche
- Schutz
- Sturm
- Weitere göttliche Wunder und Fähigkeiten

**Bewohner**
- Untersuchen
- Beobachten
- Verfolgen
- Inspirieren
- Berufe
- Aufgaben
- Gruppen
- Ernennungen
- Auszeichnungen
- Erweiterte Einflussnahme und Kontrolle

Die genannten Unterfunktionen sind Beispiele. Ihre tatsächliche Verfügbarkeit richtet sich nach den implementierten Mechaniken und dem Spielfortschritt.

### 2.3 Verhalten der Actionbars

- Die Haupt-Actionbar bleibt dauerhaft sichtbar.
- Ein Klick auf eine Hauptkategorie öffnet die zugehörige Popup-Actionbar.
- Ein erneuter Klick auf dieselbe Kategorie schließt das Popup.
- Beim Wechsel der Hauptkategorie wird der Inhalt des Popups ausgetauscht.
- Die Popup-Actionbar öffnet sich unmittelbar oberhalb der Haupt-Actionbar.
- Öffnen, Schließen und Wechseln erfolgen mit kurzen, hochwertigen Animationen.
- Umfangreichere Kategorien können weitere Unterkategorien innerhalb des Popups öffnen.
- Die Spielwelt bleibt möglichst uneingeschränkt sichtbar.
- Interaktionen mit der Oberfläche dürfen keine unbeabsichtigten Aktionen in der Spielwelt auslösen.
- Aktive Kategorien und Werkzeuge werden eindeutig hervorgehoben.
- Die Bedienung muss auch bei einer großen Anzahl späterer Fähigkeiten übersichtlich bleiben.
- Häufig verwendete Werkzeuge sollen weiterhin über individuell belegbare Schnellzugriffe erreichbar sein.

### 2.4 Dynamische Freischaltungen

Die Actionbar wächst gemeinsam mit den Fähigkeiten und Möglichkeiten des Spielers.

- Neue Werkzeuge erscheinen automatisch nach ihrer Freischaltung.
- Neue Unterkategorien werden bei Bedarf dynamisch ergänzt.
- Neu freigeschaltete Funktionen werden vorübergehend hervorgehoben.
- Tooltips erläutern Funktion, Kosten, Bedienung und Voraussetzungen.
- Gesperrte Funktionen können gezielt als Vorschau angezeigt werden, sofern dies dem Spieler bei seiner Orientierung hilft.
- Unnötige, noch nicht relevante Funktionen sollen die Oberfläche nicht überladen.
- Freischaltungen werden mit dem gemeinsamen Fortschrittssystem verbunden.
- Kontextabhängige Aktionen berücksichtigen ausgewählte Bewohner, Gebäude, Schiffe, Gegenstände und andere Spielobjekte.

### 2.5 Technische Anforderungen

- Vollständig datengetriebener Aufbau.
- Keine fest programmierten vollständigen Werkzeuglisten innerhalb der UI.
- Registrierung von Kategorien, Unterkategorien, Werkzeugen und Aktionen über das bestehende modulare Inhaltssystem.
- Erweiterbarkeit durch zukünftige Content-Pakete.
- Unterstützung von Freischaltungsbedingungen, Berechtigungen und kontextabhängiger Verfügbarkeit.
- Vollständige Lokalisierung.
- Wiederverwendung und Weiterentwicklung der vorhandenen UI-Komponenten.
- Kompatibilität mit bestehenden Spielständen und Einstellungen.
- Berücksichtigung unterschiedlicher Bildschirmauflösungen und UI-Skalierungen.
- Integration in die vorhandenen Test- und Verwaltungswerkzeuge.

Das bestehende grafische Design von GODISH ist beizubehalten und hochwertig weiterzuentwickeln.

---

# TEIL B – GAMEPLAY- UND CONTENT-VORSCHLÄGE

Die folgenden Bereiche sind als kreative Spiel- und Entwicklungsvorschläge zu verstehen. Prüfe, kombiniere, erweitere und priorisiere sie eigenständig.

## 3. Weiterentwicklung des Inselrats

Nutze den bereits implementierten Inselrat als Grundlage für eine stärkere Verbindung zwischen Quests, Forschung, Traditionen, Bewohnern und Spielfortschritt.

Mögliche Erweiterungen:

- Tatsächlicher Inselrat mit individuellen Ratsmitgliedern.
- Ratsgebäude als sichtbarer Bestandteil der Siedlung.
- Unterschiedliche Interessen und Zuständigkeiten der Ratsmitglieder.
- Anliegen, die aus tatsächlichen Zuständen der Spielwelt entstehen.
- Persönliche Anliegen einzelner Bewohner.
- Handgeschriebene Questketten und kleine Geschichten.
- Dynamische, wiederkehrende Anliegen.
- Entwicklungsentscheidungen mit unterschiedlichen Konsequenzen.
- Freischaltung von Gebäuden, Spezialisten, Fähigkeiten und Regionen.
- Abstimmungen und Ratsentscheidungen.
- Abhängigkeit der Anliegen von Respekt, Angst und göttlicher Identität.
- Zeremonien, Feste und Auszeichnungen.
- Langfristige Gemeinschaftsprojekte.
- Beschwerden und humorvolle Forderungen.

Beispiele:

- Ein Baumeister fordert neuen Wohnraum.
- Ein Fischer beschwert sich über verschwundene Küstenbereiche.
- Ein Landwirt bittet um Regen.
- Ein Kartograf schlägt eine Expedition vor.
- Ein Chronist dokumentiert göttliche Fehlentscheidungen.

Der Inselrat soll möglichst eine lebendige Institution innerhalb der Spielwelt werden und nicht ausschließlich ein abstraktes Questmenü bleiben.

Erhalte und berücksichtige die bereits vorhandenen Ratsrunden, Siegel, Traditionen, Entwicklungswege und Feste.

---

## 4. Spezialisierte Bewohner und NPCs

Erweitere die Bevölkerung um sinnvolle Berufe, Spezialisierungen und besondere Persönlichkeiten.

Jeder Spezialist sollte einen tatsächlichen spielerischen Nutzen besitzen.

### 4.1 Grundlegende Berufe

- Holzfäller – Holzgewinnung und Waldpflege.
- Steinmetz – Steingewinnung und Steinverarbeitung.
- Landwirt – Landwirtschaft und Nahrungsproduktion.
- Fischer – Fischfang und Meeresressourcen.
- Zimmermann – Gebäude und Holzkonstruktionen.
- Gärtner – Pflanzenzucht und Vegetation.
- Koch – Nahrungsverarbeitung und Feste.
- Lagermeister – Ressourcenverteilung.
- Kurier – Nachrichten und Transport.
- Handwerker – Werkzeuge und Bauteile.

### 4.2 Fortgeschrittene Spezialisten

- Kartograf – Karten, Erkundung und Entdeckungen.
- Geologe – Gesteine, seltene Ressourcen und Landschaft.
- Alchemist – Magische Experimente und Materialien.
- Gelehrter – Forschung und Wissen.
- Architekt – Besondere Baupläne und Monumente.
- Schiffsbauer – Schiffe und Schiffsverbesserungen.
- Kapitän – Seefahrt und Expeditionen.
- Tierhüter – Kreaturen, Tierzucht und Transporttiere.
- Händler – Warenaustausch und Handelsrouten.
- Heiler – Versorgung und Regeneration.
- Runenschmied – Magische Gegenstände und Runen.
- Schatzsucher – Ruinen, Artefakte und Geheimnisse.

### 4.3 Besondere Persönlichkeiten

- Chronist – Dokumentiert die Geschichte der Insel und die Handlungen der Gottheit.
- Prophet – Interpretiert den göttlichen Willen, gelegentlich vollkommen falsch.
- Beschwerdebeauftragter – Sammelt und vertritt Beschwerden der Bewohner.
- Erfinder – Entwickelt ungewöhnliche Geräte und Konstruktionen.
- Wanderhändler – Bringt seltene Waren, Gerüchte, Karten und Artefakte.
- Hohepriester – Entwickelt Glaubensrituale und religiöse Traditionen.
- Legendäre Handwerker – Ermöglichen außergewöhnliche Bauwerke oder Gegenstände.
- Besondere Entdecker – Eröffnen neue Regionen und Abenteuer.

Besondere NPCs können durch Fortschritt, Rettungsaktionen, Expeditionen, persönliche Geschichten, Gebäude, Ereignisse oder göttliche Handlungen entstehen beziehungsweise auf die Insel gelangen.

---

## 5. Individuelle Bewohnerentwicklung

Bewohner sollen langfristig mehr sein als austauschbare Arbeitskräfte.

Mögliche individuelle Eigenschaften:

- Name
- Persönlichkeit
- Charaktereigenschaften
- Bedürfnisse
- Beruf
- Berufserfahrung
- Fertigkeiten
- Talente
- Individuelle Begabungen
- Beziehungen
- Freundschaften
- Rivalitäten
- Vertrauen
- Respekt
- Angst
- Glaube
- Erinnerungen
- Persönliche Geschichten
- Titel
- Auszeichnungen
- Ausrüstung
- Werkzeuge
- Gesellschaftliche Stellung

Bewohner können sich durch ihre Tätigkeiten eigenständig weiterentwickeln und spezialisieren.

Beispiel einer Entwicklung:

Einfacher Bewohner → Zimmermann → Meisterzimmermann → Architekt → Legendärer Baumeister.

Fortgeschrittene Bewohner können besondere Gebäude, Baupläne, Produktionsmöglichkeiten, Aufgaben oder andere Spielinhalte freischalten.

Der Spieler kann ihre Entwicklung unterstützen, fördern, beeinflussen, beschleunigen oder behindern.

Die Systeme sollen überschaubar bleiben und keine permanente Einzelverwaltung aller Bewohner erfordern.

---

## 6. Göttliche Einflussnahme und Bewohnerkontrolle

Entwickle eine Kombination aus autonomen Bewohnern, göttlicher Einflussnahme, gesinnungsabhängiger Autorität und schrittweise freischaltbarer direkter Kontrolle.

Grundsätzlich handeln Bewohner selbstständig.

Der Spieler erhält jedoch im Laufe des Spiels zunehmend Möglichkeiten, ihre Entscheidungen und Tätigkeiten zu beeinflussen.

### 6.1 Mögliche Entwicklungsphasen

- Unbekannte Erscheinung: Beobachten, Greifen, Bewegen, Beschenken und Erschrecken.
- Anerkannte Gottheit: Aufmerksamkeit lenken, Wünsche äußern und Zeichen geben.
- Verehrte oder gefürchtete Gottheit: Bewohner inspirieren, einschüchtern und Tätigkeiten beeinflussen.
- Höhere Gottheit: Berufe empfehlen, Aufgaben zuweisen und Spezialisten ernennen.
- Mächtige Gottheit: Gruppen beeinflussen, Arbeitsbereiche bestimmen und Gemeinschaften lenken.
- Spätes Spiel: Erweiterte direkte Kontrolle, Befehle und gezielte Aufgabenverteilung.

Diese Entwicklung muss nicht zwingend über klassische Spielerlevel erfolgen. Einzelne Kontrollmöglichkeiten können unabhängig voneinander freigeschaltet werden.

### 6.2 Autorität durch Respekt

- Inspirieren
- Ermutigen
- Überzeugen
- Segnen
- Fördern
- Vertrauen gewinnen
- Auszeichnen
- Freiwillige Gefolgschaft

### 6.3 Autorität durch Angst

- Einschüchtern
- Bedrohen
- Verfluchen
- Bestrafen
- Gehorsam verlangen
- Tribute fordern
- Unterwerfen
- Erzwungene Gefolgschaft

Beide Wege sollen spielerisch attraktiv und langfristig tragfähig sein.

Unterschiedliche Wege können vergleichbare Ziele erreichen, sollen aber unterschiedliche Reaktionen, Konsequenzen, Animationen, Fähigkeiten und Geschichten erzeugen.

Gemischte und wechselnde Spielweisen bleiben möglich.

---

## 7. Direkte Interaktionen zwischen Gottheit und Bewohnern

Die direkte Interaktion mit Bewohnern soll zu einer zentralen Spielmechanik ausgebaut werden.

### 7.1 Allgemeine Interaktionen

- Bewohner aufheben.
- Bewohner absetzen.
- Bewohner bewegen.
- Bewohner werfen.
- Bewohner beobachten.
- Bewohner verfolgen.
- Bewohner untersuchen.
- Bewohner rufen.
- Aufmerksamkeit erlangen.
- Auf Orte und Gegenstände zeigen.
- Gegenstände präsentieren.
- Geschenke überreichen.
- Bewohner markieren.
- Bewohner individuell benennen.
- Bewohnergruppen auswählen.

### 7.2 Positive Interaktionen

- Streicheln
- Loben
- Ermutigen
- Beschenken
- Inspirieren
- Segnen
- Heilen
- Beschützen
- Fördern
- Auszeichnen
- Befördern
- Kraft schenken
- Wünsche erfüllen
- Zum Helden ernennen
- Zum Auserwählten ernennen
- Unter göttlichen Schutz stellen

### 7.3 Negative Interaktionen

- Anstupsen und ärgern
- Verspotten
- Einschüchtern
- Bedrohen
- Verfluchen
- Schwächen
- Bestrafungen
- Besitz wegnehmen
- Gehorsam erzwingen
- Bloßstellen
- Degradieren
- Kraft entziehen
- Wünsche sabotieren
- Zum Sündenbock erklären
- Untertanen ernennen
- Tribute verlangen

Die Interaktionen sollen nicht ausschließlich numerische Werte verändern.

Berücksichtige insbesondere:

- Sichtbare Reaktionen.
- Individuelle Animationen.
- Gestik und Körperhaltung.
- Geräusche und Stimmen.
- Erinnerungen.
- Veränderungen des Verhaltens.
- Reaktionen anderer Bewohner.
- Humorvolle Konsequenzen.
- Auswirkungen auf die Gemeinschaft.
- Persönliche und gemeinschaftliche Glaubensentwicklung.

Neue Interaktionen können durch Talente, Fertigkeiten, Auszeichnungen, Quests, Traditionen, Artefakte und andere Fortschrittsmechaniken freigeschaltet werden.

---

## 8. Göttliche Gesten

Prüfe die Möglichkeit einer optionalen direkten Kommunikation mit Bewohnern durch göttliche Gesten.

Beispiele:

- Heranwinken.
- Auf einen Ort zeigen.
- Über den Kopf streichen.
- Auf den Boden klopfen.
- Abweisende Bewegung.
- Gegenstände präsentieren.
- Bedrohliche Bewegungen.
- Einen Kreis um eine Bewohnergruppe ziehen.
- Aufmerksamkeit auf ein bestimmtes Ereignis lenken.

Gesten könnten durch Mausbewegungen oder ausgewählte Werkzeuge ausgelöst werden.

Die normale Actionbar bleibt als zuverlässige Alternative verfügbar.

---

## 9. Göttliche Auserwählte

Im fortgeschrittenen Spiel könnte die Gottheit einzelne Bewohner zu besonderen Persönlichkeiten ernennen.

Respektorientierte Beispiele:

- Göttlicher Champion
- Heiliger
- Beschützer
- Prophet
- Gesegneter Baumeister
- Göttlicher Gesandter

Angstorientierte Beispiele:

- Vollstrecker
- Dunkler Apostel
- Schreckenswächter
- Inquisitor
- Zwangsarchitekt
- Herold des Schreckens

Auserwählte können besondere Fähigkeiten, Ausrüstung, Aufgaben und Entwicklungsmöglichkeiten erhalten.

Sie können später eine wichtige Rolle übernehmen bei:

- Expeditionen
- Siedlungsentwicklung
- Besonderen Quests
- Göttlichen Ritualen
- Megabauwerken
- Dungeons
- Bosskämpfen
- Pantheon- und Clanabenteuern

Dadurch entsteht eine langfristige Verbindung zwischen den Bewohnern der ersten Insel und späteren Spielinhalten.

---

## 10. Spezialisierte Gebäude

Erweitere das Gebäudesystem um funktionale Gebäude mit tatsächlichem spielerischem Mehrwert.

Berücksichtige vorhandene Gebäude und vermeide unnötige Duplikate.

### 10.1 Versorgung und Produktion

- Holzfällerhütte
- Sägewerk
- Steinbruch
- Steinmetzwerkstatt
- Bauernhof
- Obstgarten
- Fischerei
- Mühle
- Bäckerei
- Gemeinschaftsküche
- Lagerhaus
- Schmiede
- Gärtnerei
- Wohngebäude unterschiedlicher Entwicklungsstufen

### 10.2 Wissen, Forschung und Fortschritt

- Inselrat
- Bibliothek
- Kartografenhaus
- Observatorium
- Archiv
- Alchemistenlabor
- Erfinderwerkstatt
- Architektenhalle
- Museum
- Forschungsstätten
- Ausbildungsstätten

### 10.3 Seefahrt und Transport

- Schneckenpoststation
- Schneckenstall
- Anlegestelle
- Hafen
- Werft
- Leuchtturm
- Handelskontor
- Rettungsstation
- Fährstation
- Expeditionsstützpunkt

### 10.4 Göttliche und magische Gebäude

- Schrein
- Tempel
- Runenwerkstatt
- Opferaltar
- Orakel
- Heiligtum
- Pilgerstätte
- Göttliches Archiv
- Monumente
- Besondere Ritualstätten

### 10.5 Gebäude mit eigenständigem GODISH-Humor

- Amt für göttliche Beschwerden – Verwaltung der Unzufriedenheit der Bevölkerung.
- Institut für angewandten Aberglauben – Untersuchung ungewöhnlicher Glaubensphänomene.
- Ministerium für unnötige Angelegenheiten – Absurde optionale Herausforderungen.
- Versicherungsanstalt für höhere Gewalt – Unterstützung nach göttlich verursachten Schäden.
- Kirche der heiligen Kartoffel – Eine aus einem Missverständnis entstandene Glaubensgemeinschaft.
- Akademie für kontrolliertes Scheitern – Experimentelle Erfindungen.
- Behörde für unerklärliche Ereignisse – Untersuchung magischer Anomalien.
- Amt für geografische Unstimmigkeiten – Aufgaben rund um Terraforming und Verkehrswege.

Auch humorvolle Gebäude sollen eine tatsächliche Funktion erfüllen.

### 10.6 Gebäudeentwicklung

- Gebäudeausbau.
- Funktionale Erweiterungen.
- Unterschiedliche Entwicklungsstufen.
- Spezialisierungen.
- Reparaturen.
- Individuelle Gestaltungsmöglichkeiten.
- Besondere Gebäudevarianten.
- Einfluss der göttlichen Identität auf Architektur und Erscheinung.
- Freischaltungen durch Bewohner, Forschung, Quests, Talente und Auszeichnungen.

---

## 11. Zusammenhängende Produktions- und Entwicklungsketten

Entwickle kleine, verständliche Produktions- und Entwicklungsketten, ohne GODISH zu einer komplizierten Wirtschaftssimulation zu machen.

Beispiel:

Wald → Holzfäller → Holz → Sägewerk → Bauteile → Werft → Schiff → Expedition → Neue Insel → Neue Bewohner, Ressourcen und Baupläne.

Weitere mögliche Zusammenhänge:

- Landwirtschaft → Nahrung → Bevölkerungswachstum → Neue Spezialisten.
- Steinbruch → Steinmetz → Bauteile → Monumente.
- Fischerei → Versorgung → Hafenentwicklung → Handel.
- Pflanzenzucht → Seltene Pflanzen → Alchemie → Neue Wunder.
- Expeditionen → Artefakte → Forschung → Neue Fähigkeiten.
- Tierhaltung → Transporttiere → Verkehrsnetz → Neue Siedlungen.

Der Spieler erschafft Möglichkeiten, löst Probleme und beeinflusst die Entwicklung.

Die Bewohner übernehmen möglichst selbstständig die alltägliche Arbeit.

---

## 12. Lebendige Verkehrswege und Infrastruktur

Erweitere das erfolgreiche Prinzip der bestehenden Schneckenpost auf weitere Transport- und Infrastrukturmechaniken.

- Automatisch entstehende Trampelpfade.
- Straßen und Wege.
- Brücken.
- Bergpfade.
- Transporttiere.
- Schneckenrouten.
- Fähren.
- Schiffsverbindungen.
- Handelsrouten.
- Pilgerrouten.
- Versorgungslinien.
- Spätere magische Portale.

Bewohner sollen neue Verbindungen selbstständig erkennen und nutzen.

Verändertes Gelände soll nachvollziehbare Auswirkungen auf bestehende Verkehrswege haben.

Mögliche humorvolle Konsequenzen:

- Beschwerden über ständig veränderte Postrouten.
- Verspätete Lieferungen.
- Verirrte Kuriere.
- Unfreiwillige Umwege.
- Eine Gewerkschaft besonders genervter Schneckenpostboten.

---

## 13. Terraforming als zusammenhängende Spielmechanik

Terraforming soll nicht nur der optischen Gestaltung dienen, sondern aktiv andere Spielsysteme beeinflussen.

Beispiele:

- Berge abtragen, um neue Siedlungsflächen zu erschließen.
- Kanäle erschaffen, um Handelsrouten zu ermöglichen.
- Inseln verbinden, um isolierte Gemeinschaften zu erreichen.
- Flüsse umleiten, um Landwirtschaft zu ermöglichen.
- Berge erschaffen, die von Bewohnern zu heiligen Orten erklärt werden.
- Wälder erschaffen, die neue Kreaturen anziehen.
- Seen und Gewässer erschaffen.
- Küstenbereiche für Fischerei und Häfen gestalten.
- Landbrücken für Transporttiere und Handelsrouten erschaffen.
- Verborgene Ruinen durch Abtragen von Gelände entdecken.
- Schutzwälle gegen Naturereignisse errichten.
- Verkehrswege unterbrechen oder wiederherstellen.
- Neue Lebensräume für Pflanzen und Tiere erschaffen.

Erweitere die Werkzeuge im Laufe des Spiels um zusätzliche Möglichkeiten, Präzision, Reichweite und spezialisierte Funktionen.

---

## 14. Erkundung und Geheimnisse

Die Spielwelt soll nicht ausschließlich aus Ressourcen und Bauflächen bestehen.

Mögliche Entdeckungen:

- Vergessene Ruinen
- Schiffswracks
- Verborgene Monumente
- Alte Tempel
- Unterirdische Kammern
- Unbekannte Inseln
- Magische Anomalien
- Seltene Pflanzen
- Ungewöhnliche Kreaturen
- Verschollene Bewohner
- Vergessene Zivilisationen
- Geheime Ritualstätten
- Mysteriöse Gegenstände
- Ungewöhnliche Naturphänomene

Entdeckungen können neue Quests, NPCs, Gebäude, Regionen, Wunder, Artefakte und andere Spielmechaniken freischalten.

Terraforming, Seefahrt, Forschung und Bewohnerentwicklung können unterschiedliche Zugänge zu Entdeckungen ermöglichen.

---

## 15. Seefahrt, Handel und Expeditionen

Erweitere die bereits vorhandene Sturmwacht und Seefahrt sinnvoll.

- Weitere Rettungsmissionen.
- Handel mit Nachbarinseln.
- Unterschiedliche Schiffstypen.
- Schiffsverbesserungen.
- Spezialisierte Schiffsbesatzungen.
- Expeditionen.
- Neue Inseln und Regionen.
- Bergung von Schiffswracks.
- Transport von Bewohnern.
- Transport von Ressourcen.
- Handelsangebote.
- Entdeckung natürlicher Ankerplätze.
- Ausbau von Häfen und Werften.
- Mehrere Schiffe.
- Entscheidungen zwischen Handel, Rettung und Erkundung.
- Wetterabhängige Herausforderungen.
- Seltene Begegnungen auf See.

Gerettete Bewohner könnten sich der eigenen Gemeinschaft anschließen und besondere Berufe, Fähigkeiten oder Geschichten mitbringen.

---

## 16. Artefakte und göttliche Gegenstände

Seltene Gegenstände sollen möglichst neue Interaktionen und Spielmöglichkeiten eröffnen, anstatt ausschließlich Prozentboni zu vergeben.

Beispiele:

- Kompass des Ahnungslosen – Hinweise auf unbekannte Entdeckungsorte.
- Stein des schlechten Gewissens – Besondere Bewohnerreaktionen.
- Ewige Laterne – Unterstützung nächtlicher Expeditionen.
- Träne des Meeres – Neue Wasserfähigkeiten.
- Unvernünftig großer Löffel – Besonderes Terraforming-Werkzeug.
- Glocke der allgemeinen Panik – Besondere Gruppenreaktionen.
- Krone der fragwürdigen Autorität – Veränderung der göttlichen Erscheinung und Autorität.

Weitere Möglichkeiten:

- Magische Werkzeuge.
- Runen.
- Relikte.
- Göttliche Insignien.
- Historische Gegenstände.
- Besondere Bewohnerausrüstung.
- Dekorative Sammlerstücke.
- Artefakte mit ungewöhnlichen Nebenwirkungen.

Artefakte können über Expeditionen, Quests, Forschung, Bewohner, Handel, Ereignisse und Auszeichnungen erworben werden.

---

## 17. Persönliche Bewohnergeschichten

Entwickle kleine und größere Geschichten rund um individuelle Bewohner.

Beispiel:

Ein Fischer verliert sein Boot. Der Spieler hilft ihm beim Wiederaufbau. Später entdeckt der Fischer eine unbekannte Insel und rettet einen Schiffbrüchigen. Dieser stellt sich als talentierter Schiffsbauer heraus, eröffnet eine Werft und ermöglicht größere Expeditionen.

Mögliche Geschichten:

- Persönliche Wünsche.
- Freundschaften.
- Rivalitäten.
- Berufliche Entwicklung.
- Ungewöhnliche Begabungen.
- Gescheiterte Erfindungen.
- Verlorene Gegenstände.
- Rettungsaktionen.
- Persönliche Entdeckungen.
- Göttliche Missverständnisse.
- Besondere Errungenschaften.
- Entwicklung zu legendären Persönlichkeiten.

Geschichten sollen möglichst miteinander und mit anderen Spielmechaniken verbunden werden.

---

## 18. Dynamische Inselereignisse

Ereignisse sollen den normalen Spielablauf auflockern und neue Entscheidungen ermöglichen.

Beispiele:

- Sturmflut
- Gestrandetes Schiff
- Ungewöhnliche Tierwanderung
- Ernteausfall
- Religiöses Missverständnis
- Wanderhändler
- Bewohnerstreit
- Magischer Meteorit
- Verlorene Schnecke
- Spontanes Inselfest
- Gescheitertes Experiment
- Seltene Naturphänomene
- Ungewöhnliche Besucher
- Entdeckung eines Artefakts
- Zusammenbruch einer Verkehrsverbindung
- Unerwartete Pilgerwanderung
- Absurde Forderungen des Inselrats

Der Spieler entscheidet, ob und wie er eingreift.

Ereignisse können unterschiedliche Lösungswege für respektorientierte, angstorientierte und gemischte Gottheiten anbieten.

Vermeide übermäßig häufige Störungen und permanenten Handlungsdruck.

---

## 19. Dynamische Traditionen und Kultur

Bewohner können aufgrund der tatsächlichen Handlungen ihrer Gottheit eigene Traditionen, Rituale und kulturelle Besonderheiten entwickeln.

Beispiele:

- Regelmäßig Äpfel schenken → Apfelfest.
- Einen gigantischen Felsen platzieren → Verehrung des heiligen Steins.
- Häufig Regen erzeugen → Regentanz.
- Einen Berg erschaffen → Pilgerwanderung.
- Bewohner regelmäßig herumtragen → Ritual der göttlichen Beförderung.
- Häufig Donner erzeugen → Tag des großen Versteckens.
- Eine Schnecke retten → Fest der heiligen Schnecke.
- Nahrung ins Meer werfen → Opfergaben an das Meer.

Traditionen können Einfluss nehmen auf:

- Feste
- Rituale
- Glauben
- Architektur
- Dekorationen
- Kleidung
- Bewohnerverhalten
- Gemeinschaftliche Gewohnheiten
- Anliegen des Inselrats
- Besondere Fähigkeiten
- Neue Spielinhalte

Verbinde diese dynamischen Traditionen sinnvoll mit dem bereits vorhandenen Traditionssystem des Inselrats.

---

## 20. Göttliche Missverständnisse

Bewohner sollen den göttlichen Willen nicht immer korrekt interpretieren.

Aus ungewöhnlichen oder unbeabsichtigten Handlungen können neue Geschichten, Traditionen und Spielmechaniken entstehen.

Beispiel:

1. Der Spieler legt versehentlich eine Kartoffel auf einen Felsen.
2. Ein Bewohner hält sie für ein göttliches Zeichen.
3. Weitere Bewohner versammeln sich.
4. Der Prophet erklärt die Kartoffel für heilig.
5. Ein kleiner Schrein entsteht.
6. Der Inselrat schlägt ein Kartoffelfest vor.
7. Der Spieler kann die Tradition unterstützen, ignorieren oder zerstören.
8. Das Ereignis wird in der Inselchronik dokumentiert.

Möglicher Chronikeintrag:

„Im dritten Jahr unserer Gemeinschaft offenbarte sich die Gottheit in Form einer mittelgroßen Kartoffel. Die genauen theologischen Hintergründe werden weiterhin untersucht.“

Entwickle ein wiederverwendbares System aus Auslösern, Interpretationen, Reaktionen und Konsequenzen.

Ein integriertes LLM ist hierfür nicht erforderlich.

---

## 21. Die Welt stellt Forderungen

Mit wachsender Gemeinschaft entwickeln die Bewohner eigene Wünsche, Anliegen und Forderungen.

Beispiele:

- Mehr Wohnraum.
- Neue Siedlungsflächen.
- Neue Handelsverbindungen.
- Schutz vor Gefahren.
- Zugang zu anderen Inseln.
- Neue Ressourcen.
- Besondere Gebäude.
- Heiligtümer.
- Expeditionen.
- Monumente.
- Unterhaltung.
- Verbesserte Versorgung.
- Besondere Feste.

Eine respektierte Gottheit erhält Bitten, Wünsche und Vorschläge.

Eine gefürchtete Gottheit erhält vorsichtige Flehen, Tribute und Beschwichtigungsversuche.

Eine unberechenbare Gottheit kann vollkommen absurde Interpretationen und Forderungen hervorrufen.

Die göttliche Identität soll damit nicht nur die Fähigkeiten und Optik, sondern auch Aufgaben, Geschichten und das Verhalten der Gemeinschaft beeinflussen.

---

## 22. Göttliche Talente

Talente ermöglichen eine bewusste Spezialisierung der Gottheit.

Mögliche Talentbereiche:

- Schöpfung – Terraforming und Weltgestaltung.
- Leben – Pflanzen, Tiere und Bewohner.
- Autorität – Einfluss und Kontrolle.
- Zerstörung – Einschüchterung und Naturgewalten.
- Architektur – Gebäude und Megabauwerke.
- Mystik – Wunder und Magie.
- Entdeckung – Erkundung und Abenteuer.
- Gemeinschaft – Kultur und Siedlungsentwicklung.
- Chaos – Ungewöhnliche und unberechenbare Fähigkeiten.

Talente können neue Aktionen, Zauber, Werkzeuge, Interaktionen und Spielmechaniken freischalten.

Unterschiedliche Talentbereiche sollen kombinierbar bleiben.

Vermeide eine unnötig starre Einteilung in gute und böse Charakterklassen.

---

## 23. Göttliche Fertigkeiten

Fertigkeiten können sich durch sinnvolle praktische Anwendung entwickeln.

Beispiele:

- Terraforming → Präzisere und größere Werkzeuge.
- Objektmanipulation → Schwerere Gegenstände bewegen.
- Pflanzenwachstum → Weitere Pflanzenarten beeinflussen.
- Bewohner unterstützen → Mehrere Bewohner gleichzeitig inspirieren.
- Bewohner einschüchtern → Ganze Gruppen beeinflussen.
- Wunder wirken → Neue Varianten und Kombinationen.
- Bauen → Größere und komplexere Bauwerke.
- Seefahrt → Erweiterte Navigationsmöglichkeiten.
- Tierbeeinflussung → Neue Möglichkeiten im Umgang mit Kreaturen.
- Erkundung → Besondere Entdeckungsmöglichkeiten.

Fortschritt soll durch sinnvolle Anwendung, unterschiedliche Situationen und tatsächliche Ergebnisse entstehen.

Vermeide sinnloses Wiederholen identischer Aktionen zur Fortschrittssteigerung.

---

## 24. Auszeichnungen durch die Dorfbewohner

Die Gottheit kann Auszeichnungen, Titel und Ehrungen direkt von ihren Bewohnern erhalten.

Diese sollen aus tatsächlichen Handlungen und Errungenschaften entstehen.

Beispiele:

- Beschützer der kleinen Leute – Wiederholter Schutz der Bevölkerung.
- Der Bergmacher – Bedeutende Veränderungen der Landschaft.
- Schrecken der Küste – Außergewöhnliche göttliche Einschüchterung.
- Herr der heiligen Schnecken – Erfolgreicher Ausbau des Schneckenpostnetzes.
- Katastrophe mit Heiligenschein – Mehrere göttliche Eingriffe mit unerwarteten Folgen.
- Der Unaussprechliche – Außergewöhnliche Autorität durch Angst.

Mögliche Belohnungen:

- Titel
- Neue Fähigkeiten
- Zauber
- Terraforming-Werkzeuge
- Besondere Gebäude
- Dekorationen
- Artefakte
- Göttliche Erscheinungsformen
- Erweiterte Bewohnerkontrolle
- Besondere Quests

Auszeichnungen können durch tatsächliche Zeremonien verliehen werden.

Bewohner versammeln sich, der Inselrat verkündet die Entscheidung, Musik erklingt und der Spieler erhält eine sichtbare Ehrung.

Die Zeremonie kann abhängig von Respekt, Angst und göttlicher Identität unterschiedlich ausfallen.

Beispiel:

„Der Inselrat hat einstimmig beschlossen, dir diese Auszeichnung zu verleihen. Der einzige Gegenkandidat ist momentan nicht auffindbar.“

---

## 25. Gemeinsames Fortschritts- und Freischaltungssystem

Verbinde die unterschiedlichen Fortschrittsmechaniken sinnvoll miteinander.

Mögliche Fortschrittsquellen:

- Inselrat
- Quests
- Traditionen
- Talente
- Fertigkeiten
- Auszeichnungen
- Bewohnerentwicklung
- Forschung
- Gebäude
- Artefakte
- Entdeckungen
- Expeditionen
- Ereignisse
- Persönliche Geschichten
- Respekt
- Angst
- Glaube
- Gemeinschaftliche Meilensteine

Mögliche Freischaltungen:

- Neue Gebäude.
- Neue Baubereiche.
- Neue Regionen.
- Neue Bewohner und Spezialisten.
- Neue Werkzeuge.
- Neue Aktionen.
- Neue Zauber und Wunder.
- Neue Kontrollmöglichkeiten.
- Neue Berufe.
- Neue Produktionsmöglichkeiten.
- Neue Pflanzen und Tiere.
- Neue Dekorationen.
- Neue Geschichten und Quests.
- Neue Transportmöglichkeiten.
- Neue Traditionen.
- Neue göttliche Erscheinungsformen.

Verwende möglichst ein gemeinsames, modulares und datengetriebenes System für Bedingungen, Abhängigkeiten, Belohnungen und Freischaltungen.

Vermeide voneinander isolierte Fortschrittssysteme, unnötig viele Währungen und unübersichtliche Entwicklungsmenüs.

Neue Freischaltungen sollen dem Spieler verständlich und hochwertig präsentiert werden, beispielsweise durch:

- Ein- und ausblendende Hinweise im Hauptbildschirm.
- Besondere Animationen.
- Bewohnerreaktionen.
- Zeremonien.
- Erzählerkommentare.
- Einträge in der Chronik.
- Hervorhebungen innerhalb der Actionbar.

Der Spieler soll verstehen, was er freigeschaltet hat, weshalb er es erhalten hat und welche neuen Möglichkeiten dadurch entstehen.

---

## 26. Göttliche Identität und sichtbare Konsequenzen

Entwickle die vorhandenen Systeme für Respekt, Angst und Glauben weiter.

Die Handlungen des Spielers sollen sich langfristig widerspiegeln in:

- Erscheinung der Gottheit.
- Göttlicher Aura.
- Effekten und Animationen.
- Bewohnerverhalten.
- Architektur.
- Altären und Tempeln.
- Dekorationen.
- Kleidung.
- Traditionen.
- Festen.
- Ratsanliegen.
- Quests.
- Fähigkeiten.
- Persönlichen Geschichten.
- Gesellschaftlichen Strukturen.

Beide Entwicklungsrichtungen sollen visuell hochwertig und spielerisch attraktiv sein.

Eine respektierte Gottheit könnte freiwillige Gefolgschaft, Inspiration, Zusammenarbeit und Verehrung erzeugen.

Eine gefürchtete Gottheit könnte Gehorsam, Tribute, Einschüchterung und erzwungene Gefolgschaft erzeugen.

Mögliche Konsequenzen einer gefürchteten Gottheit:

- Bewohner errichten Schutzanlagen gegen ihre eigene Gottheit.
- Bewohner verstecken sich vor göttlichen Eingriffen.
- Rituale zur Beschwichtigung entstehen.
- Tribute werden freiwillig aus Angst angeboten.
- Besonders loyale Vollstrecker entstehen.

Gemischte Spielweisen sollen ebenfalls eigenständige Möglichkeiten und ungewöhnliche Konsequenzen hervorbringen.

---

## 27. Pflanzen, Tiere und Lebensräume

Erweitere die lebendige Welt um unterschiedliche Pflanzen, Tiere und Kreaturen.

Mögliche Mechaniken:

- Unterschiedliche Pflanzenarten.
- Pflanzenwachstum.
- Pflanzenzucht.
- Landwirtschaft.
- Obstgärten.
- Seltene magische Pflanzen.
- Tierhaltung.
- Tierzucht.
- Zähmung besonderer Kreaturen.
- Transporttiere.
- Tierwanderungen.
- Lebensräume.
- Ansiedlung neuer Arten durch Landschaftsveränderungen.
- Einfluss göttlicher Wunder auf Pflanzen und Tiere.
- Besondere Kreaturen mit eigenen Fähigkeiten.

Die Gestaltung der Landschaft kann beeinflussen, welche Pflanzen, Tiere und Kreaturen sich ansiedeln.

Auch hier sollen verständliche spielerische Zusammenhänge wichtiger sein als eine komplexe Ökosystemsimulation.

---

## 28. Inselchronik und göttliche Mythologie

Entwickle eine Chronik, die die Geschichte der persönlichen Spielwelt dokumentiert.

Mögliche Einträge:

- Erste Begegnung mit der Gottheit.
- Bedeutende Wunder.
- Entdeckungen.
- Erschaffung besonderer Landschaften.
- Persönliche Bewohnergeschichten.
- Auszeichnungen.
- Traditionen.
- Göttliche Missverständnisse.
- Katastrophen.
- Monumente.
- Expeditionen.
- Legendäre Bewohner.
- Besondere Entscheidungen.
- Entwicklung der Gemeinschaft.

Der Chronist kann Ereignisse aus Sicht der Bewohner interpretieren.

Dadurch entsteht langfristig eine individuelle, humorvolle Mythologie jeder Spielwelt.

---

## 29. Wachsende Welt und unterschiedliche Entwicklungsphasen

Die Spielentwicklung soll nicht ausschließlich aus höheren Zahlen und zusätzlichen Gebäuden bestehen.

Mögliche Entwicklungsphasen:

### Phase I – Die ersten Bewohner

- Erster Kontakt.
- Überleben.
- Erste Interaktionen.
- Erste Wunder.
- Erste Gebäude.
- Grundlegendes Terraforming.

### Phase II – Die Gemeinschaft

- Inselrat.
- Spezialisierte Bewohner.
- Landwirtschaft.
- Transport.
- Persönliche Geschichten.
- Erste Traditionen.

### Phase III – Die Entdecker

- Hafen.
- Schiffe.
- Expeditionen.
- Weitere Inseln.
- Artefakte.
- Neue Spezialisten.
- Handel.

### Phase IV – Die Zivilisation

- Größere Siedlungen.
- Forschung.
- Kultur.
- Fortgeschrittene Produktion.
- Besondere Architektur.
- Erweiterte göttliche Autorität.
- Auserwählte Bewohner.

### Phase V – Das göttliche Reich

- Monumente.
- Individuelle Megabauwerke.
- Besondere Regionen.
- Mächtige Wunder.
- Erweiterte Bewohnerkontrolle.
- Legendäre Persönlichkeiten.
- Umfangreiche Abenteuer.

Berücksichtige ebenfalls die bereits dokumentierten langfristigen Konzepte für persönliche Welten, Pantheons, Clans, Dungeons, Bosskämpfe und göttliche Megaprojekte.

Jede Entwicklungsphase soll neue spielerische Möglichkeiten eröffnen und sich spürbar anders spielen.

---

# TEIL C – ÜBERGREIFENDE DESIGNGRUNDSÄTZE

## 30. Zusammenhängendes und emergentes Gameplay

Entwickle Mechaniken, die aufeinander reagieren und durch ihre Kombination neue Situationen erzeugen.

Beispiel:

Der Spieler erschafft eine Landbrücke. Bewohner erkennen den neuen Weg. Die Schneckenpost nimmt ihre Arbeit auf. Eine isolierte Gemeinschaft wird erreichbar. Ein neuer Spezialist gelangt auf die Insel. Dieser eröffnet eine neue Werkstatt. Die Werkstatt ermöglicht neue Bauwerke und Expeditionen.

Weitere Beispiele:

- Ein erschaffener Wald zieht neue Kreaturen an.
- Ein umgeleiteter Fluss ermöglicht Landwirtschaft.
- Ein monumentales Bauwerk zieht Pilger an.
- Ein geförderter Bewohner entwickelt sich zum Propheten.
- Ein geretteter Schiffbrüchiger ermöglicht eine neue Berufsgruppe.
- Eine unterbrochene Handelsroute führt zu Beschwerden und neuen Anliegen.
- Eine ungewöhnliche göttliche Handlung begründet eine neue Tradition.

Der Spieler soll regelmäßig erleben, dass seine Handlungen tatsächliche, sichtbare und teilweise unerwartete Auswirkungen auf die Welt haben.

---

## 31. Progression und Balancing

Übernimm eigenständig die Verantwortung für die sinnvolle Einordnung, Reihenfolge und Balance sämtlicher vorhandener und neu entwickelter Inhalte.

Berücksichtige:

- Zeitpunkt der Freischaltungen.
- Voraussetzungen und Abhängigkeiten.
- Questbelohnungen.
- Ressourcenbedarf.
- Produktionsmengen.
- Baukosten.
- Fähigkeiten und Zauberkosten.
- Forschungsfortschritt.
- Bewohnerentwicklung.
- Gute und böse Spielweisen.
- Gemischte Spielweisen.
- Solo- und Multiplayer-Fortschritt.
- Langfristige Motivation.
- Verständlichkeit für neue Spieler.
- Vermeidung von Grind.
- Vermeidung dominanter Strategien.
- Vermeidung unnötiger Wartezeiten.
- Vermeidung unbeabsichtigter Fortschrittsblockaden.

Nicht sämtliche Inhalte sollen von Beginn an verfügbar sein.

Neue Möglichkeiten sollen nach und nach eingeführt, verständlich vermittelt und mit bestehenden Mechaniken verbunden werden.

---

## 32. Humor und kreative Identität

Erhalte und entwickle die eigenständige kreative Identität von GODISH weiter.

- Erwachsene, atmosphärische und visuell beeindruckende Spielwelt.
- Ernsthafte Figuren in absurden Situationen.
- Trockener und bissiger Humor.
- Schwarzer Humor.
- Göttliche Missverständnisse.
- Absurde Bürokratie.
- Situationskomik.
- Wiederkehrende Persönlichkeiten und Running Gags.
- Humorvolle Konsequenzen von Spielerhandlungen.
- Individuelle Bewohnerreaktionen.
- Kreative Gegenstände, Gebäude und Ereignisse.

Humor soll möglichst aus dem tatsächlichen Spielgeschehen entstehen und nicht ausschließlich aus geschriebenen Witzen.

Vermeide einen kindlichen visuellen Stil, übertriebene Albernheit und permanente humoristische Kommentare.

Die Welt soll gleichzeitig wunderschön, glaubwürdig, mystisch, beeindruckend und vollkommen absurd sein können.

---

## 33. Abschließender Entwicklungsgrundsatz

Behalte bei allen Entscheidungen folgende Prioritäten im Hinterkopf:

- Interaktion vor Verwaltung.
- Spielspaß vor Realismus.
- Spielerische Tiefe vor komplizierten Mechaniken.
- Sichtbare Konsequenzen vor abstrakten Statistiken.
- Eigenständige Bewohner vor starren geskripteten Abläufen.
- Qualität vor Quantität.
- Humor durch Situationen statt durch Dauerbeschallung.
- Modularität ohne unnötige technische Komplexität.
- Sinnvolle Freischaltungen vor einer unübersichtlichen Menge verfügbarer Funktionen.
- Zusammenhängende Spielmechaniken vor isolierten Einzelfunktionen.

Nutze diese Sammlung als kreativen Entwicklungsrahmen und nicht als mechanisch abzuarbeitende Featureliste.

Entwickle eigene Ideen, wenn diese besser zum Spiel passen, und entscheide eigenständig, welche Inhalte sinnvoll miteinander verbunden werden können.

Dokumentiere deine Entscheidungen und berücksichtige bei der Umsetzung die vorhandene Architektur, Projektdokumentation, Spielstände, Performance, Mehrsprachigkeit, Verwaltung und automatisierten Tests.

Erschaffe aus GODISH ein eigenständiges, wunderschönes, lebendiges, überraschendes und langfristig unterhaltsames God-Game.