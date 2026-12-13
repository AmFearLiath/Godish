# Mehrsprachigkeit ab der ersten Zeile

## Verpflichtung
**Alle sichtbaren Spieler- und Admintexte werden lokalisiert**, auch Bewohnergedanken, Tooltips, Tutorials, Warnungen, Spielstände, Multiplayer-Systemmeldungen und Debugtexte, die für Tester relevant sind.

## Initiale Sprachen
Deutsch (`de`) und Englisch (`en`). Die Codearchitektur darf keine Annahme über genau zwei Sprachen treffen.

## Architektur
- Godot TranslationServer und lokalisierte Tabellen/Translation-Resources, abhängig von der finalen Engine-Version.
- Schlüssel wie `ui.menu.play` oder `mythlet.thought.gift_received` statt direkt eingebauter deutscher/englischer Literale.
- ID-/Parameter-basierte Netzwerkereignisse; Client formatiert in eigener Sprache.
- Plural, Zahl, Datum, Genus und Fälle gesondert beachten; keine bloße Wortverkettung.
- Fehlende Keys sichtbar im Testmodus; konfigurierbare Fallbacksprache (vorgeschlagen Englisch).
- Dynamische Spielinhalte verwenden strukturierte Text-Templates mit benannten Parametern.
- Namen von Figuren können prozedural erzeugt werden; kulturelle Namensregeln dürfen sprachenabhängig sein.

## Beispiel
Eventdaten: `{ "message_key": "events.mythlet_received_food", "args": {"mythlet": "Bumble"} }`

Deutsch: `{mythlet} hat Nahrung bekommen.`
Englisch: `{mythlet} received food.`

Bei komplexeren Nachrichten: sprachspezifische Templates statt Grammatik durch Aneinanderhängen.

## Admin-Editor
- Alle Keys und vorhandenen Sprachen anzeigen.
- Suche und Filter „fehlend“, „nicht geprüft“, „veraltet“.
- Übersetzungen nebeneinander editieren.
- Live-Vorschau bei Umstellung der Sprache ohne Neustart, sofern Engine-Elemente dies zulassen.
- Parameter und Formatierung bei Änderungen validieren.
- Import/Export für Übersetzungsdateien; Konfliktprüfung bei Keys.
- Sprachtest mit überlangen Texten und abweichenden Zeichensätzen.

## Qualitätskriterien
- Kein UI-Text hart im Gameplay-Code.
- Deutsch und Englisch für alle MVP-Spielinhalte vorhanden.
- Ein Spielstand lässt sich mit beliebiger Sprache laden.
- Zwei Clients derselben Welt können unterschiedliche Sprachen anzeigen.
- Fehlende Übersetzungen werden protokolliert und in der Adminverwaltung sichtbar gemacht.
