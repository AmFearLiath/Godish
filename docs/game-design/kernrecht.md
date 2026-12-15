# Das Kernrecht

Eydis bewahrt seit dem ersten Spielstand einen Apfelkern für die nächste Hungersnot auf. Jetzt kann sie ihn pflanzen. Das Dorf hat sich auf ein Eigentumsrecht geeinigt. Der Baum gehört der Person, die ihn einsetzt. Über den Ertrag entscheidet ihre Meinung von dir.

![Eydis und die dritte Bewohneraktion im Spiel](../screens/oath.png)

## Erste Spielminute

1. Zieh Eydis einen Apfel hin und warte, bis sie ihn gegessen hat. Auch ein absichtlicher Schrecken eröffnet diesen Weg. Schon eine erste persönliche Bindung reicht.
2. Unter **Bewohner → Patenschaft** wählst du eine Person, die dich kennt. Ein heller Ring kennzeichnet geeignete Personen. Auch im Personenbuch mit **I** kannst du eine Patenschaft vergeben. Die Vorschau zeigt, was sie von deiner Fürsorge hält.
3. Nach der Wahl wechselt die Hand bei ausreichender Essenz automatisch auf **Terraformen → Kern setzen**. Damit markierst du für vier Essenz erreichbaren Boden. Die Person geht selbst hin. Hunger, Schlaf und Flucht gehen vor. Beobachte den Weg, die Pflanzung und die erste Ernte.
4. Mit **Bewohner → Untersuchen** siehst du die Geschichte der Person oder ihres Baums. Du kannst dieselbe Patenschaft erneut wählen und den Baum versetzen.

## Ein Baum als Gedächtnis

Die Beziehung zur pflanzenden Gottheit entscheidet bei jeder Ernte neu. Bei überwiegendem Respekt reifen Äpfel. Überwiegt die Angst, liefert das Dorf vorsorglich Brennholz. Wer beides erlebt hat und dessen Werte höchstens sechs Punkte auseinanderliegen, erntet Pflaumen. Die sind besonders sättigend. So kann selbst eine als Drohung gemeinte Geste aus einem Apfelbaum einen Pflaumenbaum machen. Hausbau, Geschenke, Donner und der Schutz der Sturmwacht haben alle eine Chance, die nächste Ernte zu ändern.

Die erste Ernte ist nach zwölf Sekunden Wachstum möglich. Danach gibt es höchstens alle 48 Sekunden einen Ertrag, solange am Stamm keine entsprechende Ware liegt. Holz muss jemand einlagern. Obst lässt sich verschenken oder an die Schneckenpost verfüttern. Der Rat zählt weiterhin tatsächlich verzehrte Geschenke. Pro Bewohner gibt es einen Baum und pro Gottheit eine aktuelle Auswahl. Versetzen kostet erneut Essenz, wahrt die Geschichte und verkürzt die Erntefrist nicht. Versunkene Bäume ruhen, bis das Land wieder begehbar ist. Eine Korrektur des Geländes oder ein anderer Standort hilft auch nach einem Wegbruch.

## Probe und Balance

In der Testkopie unter **F3 → Szenarien → Patenschaft** beginnt die Standortwahl mit Eydis. Die Insel im Speicher bleibt beim Verlassen der Werkstatt erhalten. Die Werkstatt kann den Preis und die Bedingungen anpassen. `data/core.json` enthält den Abstand für gemischte Ernten (`balance_gap`), die Wachstumsdauer (`ripen`) und die Erntefrist (`harvest`).

Auf den Inseln 1, 73, 9103 und 9999999 ergab die geskriptete Gabe an Eydis mit sofortiger Standortwahl bei −3 / 1 die erste Ernte bei 17,4 Sekunden Inselzeit. Das Zentrum ist bei allen vier Seeds ähnlich flach. Der Test wechselt anschließend die Beziehung, unterbricht den Weg durch Absenken, stellt ihn wieder her und versetzt den Baum. Die erste und die bisher letzte Ernte bleiben zusammen mit der Anzahl und dem Tag der Patenschaft im Personenbuch erhalten.

Ein Holzbaum liefert bei sofortiger Einlagerung von Hand höchstens zwei Holz pro 48 Sekunden nach der ersten Ernte. Eine fertige Mühle liefert in 22 Sekunden zwei Holz und kann zusätzlich einen Apfel hervorbringen. Ein Baum braucht dafür keinen Bauauftrag. Die Abwägung zwischen dem ersten Wunder, einem Baum und Essenz für das Leuchtfeuer ist eine erste Balanceannahme. Die automatisierten Tests messen keine Motivation über mehrere Spielabende.

Die Spielstände speichern die Patenschaften ab Format 4. Die früheren Formate 1 bis 3 beginnen ohne Bäume. Im lokalen Besuch darf der Gast nach gesonderter Freigabe mit seiner eigenen Bindung und Essenz pflanzen. Wer einen Standort vergeben hat, behält die Patenschaft. Die andere Gottheit kann ihn nicht verschieben.

## Eine Kiste für das erste Floß

![Eydis steht im Logbuch für den Proviant ein](../screens/bar-supply.png)

Ab der ersten zugestellten Schneckenpost erscheint **Bewohner → Veredeln**. Klicke einen eigenen gepflanzten Baum an. Der Ring am Stamm kennzeichnet die Reservierung. Ein zweiter Klick gibt die Ernte wieder frei. Holz kommt weiterhin direkt ins Dorf. Aus reifem Obst wird bei freiem Platz eine Kiste. Liegt noch gleichartiges Obst am Baum, muss es zuerst abgeholt werden.

Drei Kisten sind das gemeinsame Limit, einschließlich einer ungeöffneten Kiste auf See. Im Logbuch steht, von wem der älteste Vorrat stammt. Die Fahrt ohne Ladung bleibt möglich. Beim Auslaufen mit Proviant nimmt der Segler genau eine Kiste mit. Vor der ersten Rettung gibt ein Abbruch sie zurück. Danach ist sie verbraucht. Wer das erste Floß versorgt, gewinnt bis zu acht Sekunden Licht. Erst die Heimkehr bringt vier zusätzliche Holz und einen Eintrag in der Geschichte des Patenbaums. Der persönliche Kommentar im Logbuch hängt von der Person ab, die gepackt hat.

„Den Kern bitte zurück. Der gehört der Familie.“
— Eydis

Die Lagergrenze und dieselbe Erntefrist wie bei der freien Ernte begrenzen den Ertrag. Das Dorf verzichtet auf eine physische Frucht, die sonst Hunger, eine persönliche Gabe oder die Post bedienen könnte. Der Rat vergibt dafür keine zusätzlichen Siegel. In Format 5 bleiben Reihenfolge und Herkunft der Vorräte sowie die aktuelle Ladung erhalten.

## Eine dritte Verwendung für die Ernte

Die [Gerüchteküche](geruechtekueche.md) holt loses Obst aus der Umgebung. Was gerade in einer Küche verarbeitet wird, fehlt als Gabe für die Post. Mit der Veredelung legst du die künftigen Ernten für Fahrten zurück. Wer alle Bäume umstellt, kann die Küchen weiterhin mit wildem Obst und Früchten aus Mühlen versorgen.

## Nächster Versuch im Inselrat

Prüfen, ob nach zwei Fahrten die Namen der Paten im Gedächtnis bleiben. Die sechs persönlichen Kommentare und die Zahl der erfolgreichen Fahrten sind ein erster Schritt. Für längere Geschichten soll ein wiederholt verwandelter Baum als Zeuge geladen werden. Die Frage im Rat wäre, wem die nächste Ernte zusteht, wenn am Kai eine Kiste fehlt und der Pate selbst hungrig ist. Vor einer weiteren Siegelquelle die bisherige Kurve von zehn bis fünfzehn Runden erneut messen.
