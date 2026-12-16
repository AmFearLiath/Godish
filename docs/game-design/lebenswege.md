# Lichtgestalt und Lebenswege

**Spielanleitung vom 15. Dezember 2026** · [Start](../../README.md) · [Prüfbericht](../production/spielstand.md) · [Kernrecht](kernrecht.md)

![Lichtgestalt zwischen Apfelbaum und Dorfplatz](../screens/bar-flight.png)

## Ein Abend auf der Insel

Gib Eydis einen Apfel. Nach dem Essen kannst du sie unter **Bewohner → Patenschaft** auswählen. Bestimme ihren Pflanzplatz, drücke **V** und fliege mit ihr zum Baum. Wenn sie sich gerade über eine Gabe gefreut hat, erkennt sie dich beim nächsten ruhigen Moment wieder. Wer sich vor dir fürchtet, nimmt dieselbe Erscheinung zum Anlass, schleunigst woanders zu beten.

Lege einen Weg vom Dorfplatz zur Tür eines Hauses und beobachte den nächsten Holztransport. Später wird auch die Schneckenpost die Abkürzung nehmen. Mit dem ersten Brief kommt ein Reis ins Dorf. Veredle Eydis’ Baum und begleite ihre erste Kiste bis zum Notfloß. Nach der Heimkehr verraten das Logbuch und ihre Biografie, was aus der Ernte geworden ist.

Ein schneller Einstieg in diese letzte Etappe führt im Solo-Debugbuild über **F3 → Szenarien → Proviant & Wege**. Wähle im Logbuch **Proviant von Eydis**. Steuere das rote Floß und danach den goldenen Ankerplatz an. **J** öffnet die Karte auch unterwegs. In dieser Testwelt sind die Geländewerkzeuge der ersten drei Traditionen verfügbar. Die Werkstatt hält die Ausgangsinsel separat.

## Vom Pfad zum Steinweg

![Vorschau mit einem zusätzlichen Griff](../screens/bar-path.png)

1. Drücke **P** für den Trampelpfad. Klicke den Anfang an. Beim Bewegen der Maus siehst du den berechneten Verlauf.
2. **Umschalt + Klick** setzt zusätzliche Vorgaben. Die **Leertaste** unterdrückt das Einrasten an vorhandenen Verbindungen, Türen, Dorfplatz, Leuchtfeuer und Postinseln. Das Navigationsraster hat weiterhin eine Maschenweite von einem halben Meter.
3. Ein einfacher zweiter Klick legt das Ende fest. Jetzt lassen sich Griffe ziehen und mit Klicks hinzufügen. **Verlängern** setzt am letzten Griff an. **Enter** oder **Bauen** übernimmt den Entwurf. Ein kurzer Rechtsklick verwirft ihn und wählt die Hand.
4. Übernimm einen vorhandenen Abschnitt mit **Strg + Klick**. Mit dem gewählten Material lässt er sich umbauen, mit **Entf** entfernen. Bei Überflutung oder einem verbauten Eckpunkt zeigen rote Kreise im Wegwerkzeug die verbliebenen Griffe. Verschiebe sie oder stelle den Boden wieder her.

Der Planer berücksichtigt Steigungen, Gebäude, größere Felsen, Wald und Patenbäume. Er berechnet bei Änderungen den günstigsten begehbaren Verlauf zwischen den gesetzten Griffen neu. Ein Abschnitt kann sich verschieben. Ein zusätzlicher Griff hält eine gewünschte Kurve oder Kreuzung fest. Die Grenzen sind 32 Wege mit je 12 Griffen und höchstens 320 Rasterpunkten. Für den Gast muss der Gastgeber den Wegebau freigeben. Gäste können eigene Wege ändern.

| Freischaltung | Neue Entscheidung |
| --- | --- |
| Beginn | Trampelpfade geben beim Gehen und bei der Post 22 % mehr Solltempo. Flucht bleibt davon unabhängig. |
| Erste gelernte Tradition | **Terraformen → Höhenstempel** oder Halten von **Alt** beim Ziehen überträgt eine aufgenommene Höhe. |
| Zwei gelernte Traditionen und zwei abgeschlossene Bauten | Steinwege geben 50 % mehr Solltempo. An Kreuzungen gilt der höchste Wert. |
| Drei gelernte Traditionen | Terrassen in Schritten von 75 cm und Pinsel bis 7 m Radius. Vorher sind es höchstens 4 m. |
| Erster zugestellter Brief | **Bewohner → Veredeln** schaltet die Nutzung eigener Patenbäume für Rettungsfahrten frei. |

Das Wissen bleibt beim Wechsel aktiver Traditionen erhalten. Der Bau der Wege kostet kein Holz. So kann man eine schlechte Verbindung korrigieren, ohne das nächste Haus oder das Feuer zu gefährden. Bei kurzen Umwegen, Kurven und Zwischenstopps können die tatsächlichen Zeitgewinne kleiner ausfallen.

## Gelände bearbeiten

![Pinsel und Regler im laufenden Spiel](../screens/bar-brush.png)

Radius und Stärke sitzen unmittelbar über der Leiste. Die Vorschau zeigt die Oberfläche nach einem Auftrag. Grün markiert Anhebungen, Orange Absenkungen. Fundamente, Dorfkern und die drei Postziele sind geschützt. Beim Höhenstempel nimmt **Umschalt + Klick** eine Höhe auf. Stelle die Stärke klein ein, um eine sanfte Rampe zu formen. Mit mehreren kräftigen Aufträgen kannst du eine Furt schließen oder eine Fahrrinne öffnen.

**Strg + Z** und **Strg + Y** nehmen als Gastgeber die letzten zehn Aufträge zurück oder stellen sie wieder her. Beim Ziehen entstehen mehrere Aufträge. Der Verlauf gehört zur laufenden Sitzung. Bauen und Rückbau leeren ihn. Der Schritt verändert die Höhenkarte und prüft die Erreichbarkeit erneut. Die Inselzeit läuft vorwärts, auch wenn bereits jemand auf die Überschwemmung reagiert hat.

## Mit der Lichtgestalt fliegen

| Eingabe | Wirkung |
| --- | --- |
| V oder Siegel mit V | Zwischen Übersicht und Flug wechseln |
| WASD, ZQSD oder Pfeile | Entlang der Blickrichtung fliegen und seitwärts ausweichen |
| Rechte Taste halten und ziehen | Blick drehen |
| Mausrad | Tempo von 1 bis 20 m/s ändern. Beim Naturpinsel hat der Radius Vorrang. |
| Leertaste und Strg | Aufsteigen und sinken. Beim Wegebau und Terraformen haben die Werkzeugfunktionen Vorrang. |
| F über einer Person, H bei einem Schiff, G oder Pos1 | Zur Übersicht mit entsprechendem Ziel wechseln |

Auch im Flug kannst du Gegenstände übergeben, Baustellen untersuchen und Wunder wirken. Die Lichtfarbe folgt deiner göttlichen Identität. Unterhalb von 3,6 m über Grund reagiert in unmittelbarer Nähe ein verfügbarer Bewohner. Persönliche Furcht hat Vorrang, danach die Erinnerung an eine Gabe, Glaube und Veranlagung. Es gibt eine Pause von 32 Sekunden pro Person. Der Besuch bringt keine zusätzlichen Glaubenspunkte. Gäste brauchen für die Reaktion das Recht zum Greifen. Das eigentliche Fliegen ist frei.

[Abend über den Schären](../screens/bar-sea.png) · [Nacht an der Küste](../screens/bar-night.png)

Die Hauptinsel und die drei Postziele sind mit dem Flug erreichbar. Die fernen Schären bilden die Kulisse. Der Übergang zu weiteren bespielbaren Regionen ist offen.
