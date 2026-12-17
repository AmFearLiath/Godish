# GODISH — They Think I'm God

> **Proprietär · © 2026 AmFearLiath · Alle Rechte vorbehalten.** Dieses Repository dient ausschließlich autorisierten Tests und dem Entwicklungsworkflow. Auch das Spielen und Testen erfordert eine vorherige ausdrückliche Erlaubnis. [Nutzungsbedingungen / Proprietary terms](LICENSE)
>
> **Permission required.** Published solely for authorized testing and development. All rights reserved.

> **Not quite a god. Close enough.**

GODISH ist ein humorvolles, visuell ausdrucksstarkes 3D-God-Game für Solo und kooperativen Multiplayer. Die Spieler formen mit ihrem Cursor eine prozedurale Miniaturwelt, helfen kleinen selbstständigen Bewohnern und erleben, wie deren Glaube neue göttliche Möglichkeiten entstehen lässt.

**Projektstand 17.12.2026** · Spielbarer Windows-Entwicklungsstand mit Godot 4.7.2. [Spielanleitung, Testbericht und offene Punkte](docs/production/spielstand.md) · [Entwicklungsplan und Freischaltungen](docs/game-design/fortschritt.md) · [Art Bible](docs/game-design/art-bible.md) · [Humor Bible](docs/game-design/humor-bible.md)

**Neu in Spielstand 13** · [Geweih und Krone](docs/game-design/brack-und-monument.md). Mit **O** entwirfst du ein Monument und bestimmst den Bauplatz. Nach dem ersten Dorfessen setzen deine Siedler die Teile vom Sockel bis zur Krone zusammen. Über **N** lehrst du Brack den grünen Pfad oder den Glutpfad. Seine Ausbildung beeinflusst auch die Entscheidungen bei Angriffen im Stollen.

**Jetzt spielbar** · [Die letzte Glocke](docs/game-design/die-letzte-glocke.md) führt vom ersten Zeugen über die Rettungsfahrt bis zur Entscheidung zwischen Tischruf und Tribut. **C** öffnet die Chronik, **X** den Stollen. Die Insel bleibt nach dem Urteil spielbar.

**Weitere Entwicklung** · [Umbauplan](docs/game-design/umbau.md) · [Vererbung und Lernen](docs/game-design/siedlerlogik.md) · [Interaktives Beispiel](docs/game-design/geschwister.html) lokal im Browser öffnen.

**Start für autorisierte Tester** per Doppelklick auf `GODISH.cmd` mit der lokalen Godot-Installation in `_engine`. Bei einem frischen Klon alternativ `game/project.godot` in Godot 4.7.2 öffnen, den Import abwarten und F5 drücken. Blender ist nur für die Produktion nötig.

![Abendlicht im Dorf](docs/screens/village.png)

Wähle „Neue Insel“ und „Erschaffen“. Ziehe einen Apfel zur hungrigen Eydis oder öffne ihr Porträt und wähle „Stupsen“. Wer dein erstes Zeichen erlebt, erinnert sich bis zum Schluss daran. Klicke rechts oben auf den Aufgabentext für die Chronik. Mit dem Mausrad zoomst du, mit gedrückter rechter Maustaste drehst du die Kamera. F3 öffnet im Solospiel eine Testkopie. Der lokale Besuch unterstützt einen Gast auf demselben Rechner.

Ziehe jemanden auf einen fertigen Betrieb und halte beim Loslassen **Strg** für eine einzelne Schicht. Die feste Stelle bleibt erhalten. Unter **F3 → Szenarien** kannst du mit „Die letzte Glocke · Stollen“ sofort graben oder über „Die letzte Glocke · Urteil“ die Folgen beider Entscheidungen vergleichen.

## Hühnerholm und die letzte freie Matratze

Neue Inseln beginnen mit drei Bewohnern. **I** zeigt, was für die nächste Ankunft fehlt. In einer Hütte wohnen zwei Personen, nach dem Ausbau drei. Mit Essen, Briefen, Rettungsfahrten und Hildes erstem Ei kann das Dorf auf 18 Personen wachsen. Bestehende Spielstände behalten ihre Bewohner.

Klicke jemanden kurz an, um ein Bett oder einen Arbeitsplatz zuzuweisen. **Auf Karte wählen** markiert passende Dächer. Beim Ziehen kannst du die Person tragen. Lass mit Schwung los, falls du den Schwimmunterricht verantworten möchtest. **T** öffnet die Bodenpinsel. Nach dem ersten fertigen Bau verwertet **Strg + Klick** mit der Hand Bäume und Findlinge.

[Freischaltungen, Erlasse, Hof und Hühnerholm](docs/game-design/huehnerholm.md) · [Vier neue Tests in F3](docs/technical/admin-and-testing.md)

## Wald und Weide

Öffne **B** für den Baukatalog mit beiden Ausbaustufen. **Q und E** drehen das Gebäude vor dem Setzen. **P** öffnet den Wegeditor. Bei **Terraformen** verändern Strg, Umschalt und später Alt das Werkzeug am Cursor. Unter **Natur** kannst du Wald und Felsen setzen, versetzen oder verwerten. Drei Steine bezahlen einen Ausbau. Zeige mit der Maus auf die Kategorien, um ihre Auswahl zu öffnen. [Bedienung mit Bildern](docs/game-design/wald-und-weide.md)

**F3 → Natur** führt zur Tierbeobachtung. Die neue Testwelt **Wald und Weide** bietet alle Pinsel und die zusätzlichen Geländefunktionen.

![Hahn und Goldauge am Dorfrand](docs/screens/wild-cock.png)

## Dorfhandwerk und Yrsas Reserve

**K** zeigt ein loses Holzbündel und den goldenen Zielring. Ziehe für den ersten Ratsauftrag zwei Bündel nacheinander vom Boden in den Ring. Das Holzsymbol rechts oben und der Auftrag führen ebenfalls zum Ziel. [Bebilderte Anleitung](docs/game-design/dorfhandwerk.md)

Klicke mit der Hand Bewohner oder Häuser an. Die ersten drei fertigen Gebäude und die drei Küsten schalten jeweils einen weiteren Bauplan frei. Über **F3 → Szenarien → Bauen und Unterricht** kannst du Pflege, Unterricht, Ausbau und Umzug ausprobieren. Eine ausgebaute Windmühle kann Yrsas Feuerwache über ein Holzlager versorgen.

**F3 → Klang** spielt die Geräusche einzeln ab. Unter **Einstellungen → Klang** kannst du Menütöne getrennt von den Spieleffekten regeln. Beim Terraformen erlaubt der Stärkeregler bis zu 200 Prozent.

## Götterwerkstatt und das siebte Gedeck

**F3 → Inhalte** listet alle Werkzeuge. **Direkt zum Test** baut eine passende Testinsel auf. Unter **Szenarien** kannst du nach Ereignissen suchen und vorbereitete Situationen starten. Setze vorher einen Prüfpunkt, wenn du zur aktuellen Testinsel zurückkehren möchtest. [Anleitung zur Götterwerkstatt](docs/technical/admin-and-testing.md)

Nach dem Küstenbund führt **M → Hain der Sieben** zu [Yrsas Geschichte](docs/game-design/siebtes-gedeck.md). Reserviere ihr einen Platz, hole sie auf einer Rettungsfahrt heim und lass sie mitessen. Über **F3 → Szenarien → Yrsa zu Tisch** kannst du beide Ausgänge ausprobieren.

## Der Gezeitenatlas

![Die drei neuen Küsten](docs/screens/coast-union.png)

**M** öffnet die Karte. Hebe nach dem ersten fertigen Gebäude für sechs Holz das Fuchskap. Über die Landbrücke erreichen die Bewohner den neuen Bauplatz. Später folgen die Schieferkrone und der Hain der Sieben. In den drei Gebieten lernst du **Landzunge**, **Baulied** und **Frühlese**. Bisherige Erfolge zählen auch nach dem Laden älterer Inseln.

[Gebietsziele und Werkzeugtipps](docs/game-design/gezeitenatlas.md) · Im Solospiel führt **F3 → Szenarien → Küstenausbau** zur vorbereiteten Testinsel.

## Die Gerüchteküche

![Dorfleben an der Langhütte](docs/screens/life-kitchen.png)

Öffne **L**, sobald zwei Bewohner dich kennen. Für vier Holz bekommt eine fertige Langhütte eine Küche. Lass sie frei ausschenken oder fordere später deinen Zehnt. Du bekommst Essenz, der Koch bekommt die Schuld. Unter **I** siehst du, wer wem das übel nimmt.

Nach sechs verschiedenen Gästen schaltest du den **Tischruf** frei. Klicke erst den Koch und dann den Gast an. Für einen Probelauf mit allen Tischordnungen wähle im Solospiel **F3 → Szenarien → Gerüchteküche**.

[Freischaltungen, Figuren und ein Versuch mit Signy](docs/game-design/geruechtekueche.md)

## Lichtgestalt und Lebenswege

![Flug durch das Dorf](docs/screens/bar-flight.png)

Drücke **V**, um zwischen den Häusern zu fliegen. Bewohner erkennen dich wieder. Über **P** ziehst du ihren ersten Trampelpfad. Mit **Alt** wechselst du zwischen Kategorien und deinen Schnellplätzen. Im **Inselrat** kannst du mehrere Anliegen gleichzeitig anheften.

Nach dem ersten Brief lässt sich ein Patenbaum veredeln. Packe die Ernte auf den Segler und bring sie zum ersten Floß. Zum Ausprobieren führt **F3 → Szenarien → Proviant & Wege** direkt zur ersten Kiste.

[Bedienung, Freischaltungen und Bilder von der Küste](docs/game-design/lebenswege.md)

## Das Kernrecht

![Patenschaft und erster Apfelbaum](docs/screens/oath.png)

Sobald Eydis den Apfel gegessen hat, wähle **Bewohner → Patenschaft** und klicke sie an. Jetzt bestimmst du mit einem Klick auf freien Boden, wo sie den Kern pflanzt. Schau später wieder vorbei. Was am Baum wächst, hängt davon ab, wie Eydis über dich denkt.

Im Solospiel bringt dich **F3 → Szenarien → Patenschaft** direkt zur Standortwahl in einer Testkopie. [Ernten, Beziehungen und die nächsten Entwicklungsschritte](docs/game-design/kernrecht.md)

## Der Inselrat

Drücke **R**, um drei Anliegen deines Dorfes zu sehen. Für jedes erfüllte Anliegen gibt es ein Siegel. Nach zwei kannst du weiterziehen oder das dritte abschließen. Lerne neun Traditionen für Dorf, Glauben und Seefahrt und stelle ihre Wirkung auf deine aktuelle Aufgabe ein. Später stehen drei Feste zur Wahl.

[Freischaltungen, Kosten, Tests und weitere Spielideen](docs/game-design/inselrat.md)

![Inselrat im Spiel](docs/screens/council.png)

## Oberfläche

![Naturwerkzeuge über der Hauptleiste](docs/screens/wild-tray.png)

**Bauen** öffnet den Katalog und **Terraformen** aktiviert den Pinsel. Bewege die Maus über **Aktionen, Zauber, Bewohner oder Natur**. Wähle im Popup ein Werkzeug. Es bleibt aktiv, bis du es wechselst oder mit der Kamerataste ablegst. **Esc** führt eine Ebene zurück. Unter **Aktionen → Seefahrt** erscheint nach dem ersten Gebäude die Navigation.

**Tab** öffnet die Kräfte mit Bauvorschau und zehn frei belegbaren Schnellplätzen. **I** zeigt das Inselvolk und **J** öffnet die Seekarte. Die Einstellungen bieten eine kompakte Leiste, drei Größen für die Spielanzeige, erhöhten Kontrast und getrennte Lautstärkeregler.

[Bedienung, Bilder und wiederverwendbare UI-Bauteile](docs/technical/oberflaeche.md)

## Die Sturmwacht

![Ein Segler nähert sich dem Notfloß](docs/screens/watch-rescue.png)

Sobald das erste Gebäude steht, öffnet **J** den Bauplan für das Leuchtfeuer. Nach dem Turmbau setzt du auf derselben Karte Kurs zu den roten Signalen. **H** folgt dem Schiff. Bringe alle Geretteten zum goldenen Ankerplatz zurück. Für eine Probefahrt in einer getrennten Testwelt wähle im Solospiel **F3 → Szenarien → I Nebelbank**.

[Die drei Fahrten, Freischaltungen, Bilder und Testergebnisse](docs/production/sturmwacht.md)

## Designprinzipien

1. **Spiel statt Simulation:** Jede Kernmechanik muss direkt verständlich, sichtbar und unterhaltsam sein. Keine komplexe Weltwirtschaft, Politik oder wissenschaftliche Simulation im MVP.
2. **Klein anfangen, modular wachsen:** Eine kleine Insel, wenige Bewohner und interaktive Werkzeuge; weitere Systeme folgen ausschließlich auf bewährte Gameplay-Loops.
3. **Direkte Interaktion:** Greifen, Bewegen, Platzieren, Terrain formen und Wunder auslösen – mit unmittelbar sichtbarer Reaktion.
4. **Lebendige Bewohner:** Mythlets (Arbeitstitel) handeln selbstständig nach überschaubaren Prioritäten, besitzen Persönlichkeit und interpretieren Spielerhandlungen gelegentlich absurd.
5. **Glaube verändert den Spieler:** Handlungen erzeugen Respekt oder Angst und Glaube; beide Wege verändern Darstellung, Bewohnerreaktionen und Freischaltungen, ohne feste Gesinnungsklassen.
6. **Grafisch eigenständig:** Raue Küstenwelt mit prozeduralen Formen, ausdrucksstarken Animationen, atmosphärischer Beleuchtung und Effekten. Alle sichtbaren Spielassets werden vom Entwicklungsagenten eigens für GODISH erstellt. Professionelle, außergewöhnliche Gestaltung, moderne Renderingtechnik und nachgewiesene Performance sind verbindliche Qualitätsziele. Keine generischen Assetpacks als visuelle Grundlage.
7. **Von Anfang an international:** Spiel, Menüs, Gedanken, Systemmeldungen und Adminwerkzeuge werden lokalisiert.
8. **Solo und Multiplayer auf derselben Simulation:** Persönliche, durch Erkundung wachsende Welten; freiwillige Besuche und explizite Mitbaurechte. Clans und gemeinsame Abenteuer als spätere Erweiterungen; autoritativer Host.
9. **Integrierte Verwaltung:** God Mode zur Konfiguration, Inspektion, direkten Ingame-Erprobung und reproduzierbaren Tests.

## Dokumentation

### Vision und Design
- [Spielvision und Grenzen](docs/game-design/vision.md)
- [Gameplay und MVP](docs/game-design/gameplay.md)
- [Göttliche Identität: Gut, Böse und hybride Spielweisen](docs/game-design/divine-identity.md)
- [Mythlets, Glaube und Fortschritt](docs/game-design/mythlets-and-belief.md)
- [Terraforming und Weltgenerierung](docs/game-design/terraforming-and-world.md)
- [Art Direction, Animationen und Audio](docs/game-design/art-direction.md)
- [Solo und Multiplayer](docs/game-design/multiplayer.md)
- [Megabauwerke und Weltevents](docs/game-design/pantheon-wonders.md)

### Technik und Produktionsablauf
- [Technische Architektur](docs/technical/architecture.md)
- [Inhaltssystem und Datenmodelle](docs/technical/content-system.md)
- [Modulare Erweiterungen und Content Studio](docs/technical/modular-expansion.md)
- [Lokalisierung](docs/technical/localization.md)
- [God Mode: Admin- und Testwerkzeuge](docs/technical/admin-and-testing.md)
- [Technischer Qualitätsstandard](docs/technical/quality-and-tests.md)
- [Roadmap und Abnahmekriterien](docs/production/roadmap.md)
- [Entscheidungsprotokoll und offene Fragen](docs/production/decisions.md)

## Urspr?ngliche Orientierung aus der Konzeptphase

- **Engine:** Godot 4.x; konkrete stabile Projektversion vor Implementierung festlegen.
- **Look:** Stilisiertes 3D, eine kompakte prozedurale Insel, deutlich erkennbare Bewohner, spektakuläres Feedback ohne unnötige technische Komplexität.
- **MVP:** Eine lebendige Insel mit 5–10 Mythlets, einem nachvollziehbaren Gameplay-Loop, einfachem Terraforming, je einer ersten Freischaltung über Respekt und Angst, Speichern/Laden, grundlegender Lokalisierung, Adminwerkzeugen und einem kleinen synchronisierten Koop-Test.
- **Startsequenz:** Vorläufig bevorzugt: eine Gruppe Mythlets existiert bereits; zunächst entdeckt nur einer den Spieler. Diese Kombination aus Startvariante B und D ist noch nicht endgültig bestätigt.
- **Bewohnername:** „Mythlets“ ist vorläufig, nicht endgültig beschlossen.

## Umfangskontrolle

Ein modularer Aufbau **bedeutet nicht**, dass alle geplanten Mechaniken sofort umgesetzt werden. Entwickelt wird vertikal: erst eine spielbare Kernschleife, dann kontrollierte Erweiterungen mit Tests und passender Dokumentation. Ideen wie umfassende Evolution, Diplomatie, Kriege, komplexe Ökonomie und riesige Welten bleiben spätere Optionen.

## Beitragsregeln

Bei Änderungen an einer Mechanik stets ihre zugehörige Dokumentation, Lokalisierung, Konfigurationswerte und Tests mitprüfen. Neue Spieltexte dürfen nicht ausschließlich als Literal in Gameplay-Code eingebaut werden. Neue Systeme verwenden stabile IDs, klare Schnittstellen und vorhandene Registries/Events. Designentscheidungen sind von Hypothesen und offenen Fragen unterscheidbar zu dokumentieren.

## Verbindliche kreative Identität
Siehe [Beautiful Madness – Creative Identity](docs/game-design/creative-identity.md). Visuell witzig, grafisch atemberaubend, eigenständiger bissiger/schwarzer Humor und durchgängiger Stil sind verbindliche Qualitätsanforderungen für Grundspiel und alle Erweiterungen. Art Bible und Humor Bible konkretisieren die gemeinsame Identität; spielbare Referenzszene und kreative Qualitätsprüfung sind erforderlich. Gute und böse Ausprägungen bleiben Teil derselben Formensprache. Konkrete Stilparameter und Altersfreigabe bleiben offen.
