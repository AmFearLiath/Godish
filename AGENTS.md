# GODISH · Verbindliche Pflege der Götterwerkstatt

Die Götterwerkstatt ist Teil des Spiels. Jede Änderung an Mechaniken, Freischaltungen, Ereignissen, Simulationen oder Werkzeugen muss im selben Entwicklungsschritt über **F3** testbar bleiben. Prüfe bei Fehlerkorrekturen auch die betroffenen Testeinstiege.

- Werkzeuge stammen aus dem Spielkatalog. Ergänze bei neuen Typen oder Voraussetzungen die editierbaren Werte und den spielbaren Ausgangszustand in `game/workshop.gd`.
- Verknüpfe Ereignisse mit einem nachvollziehbaren Szenario in `ROUTES`. Ergänze auch dynamisch gebildete IDs, die die Quelltextprüfung nicht selbst erkennt. Nutze die echten Spielregeln für den zu prüfenden Ablauf.
- Halte die Testkopie getrennt von Spielständen und Netzwerkbesuchen. Ergänze deutsche und englische Texte, die [Bedienungsanleitung](docs/technical/admin-and-testing.md) und passende Tests in `game/tests/workshop.gd` oder `game/tests/play.gd`.
- Führe `tools/check.ps1` aus. Prüfe die Bedienung und die Wirkung im Spiel. Dokumentiere neue Testwege, Ergebnisse und bekannte Grenzen im [Prüfbericht](docs/production/spielstand.md). Eine grüne Prüfung der Ereignisnamen allein belegt noch keinen funktionierenden Spielablauf.
