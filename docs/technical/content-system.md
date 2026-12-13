# Datengetriebene Inhalte und Konfiguration

## Ziel
Neue Ressourcen, Charaktervarianten, Bauwerke, Werkzeuge, Wunder und Ereignisse sollen ohne Umbau der Kernsysteme ergänzbar sein. **Daten können bestehende Effekte kombinieren; völlig neue Effekttypen benötigen Code.**

## Format
Godot-typisierte Resource-Definitionen für editorfreundliche Daten und Validierung. Stabile interne String-IDs, Schema-Versionen und Import-/Exportpfad für JSON, sofern später notwendig. Keine generische Scriptsprache für beliebige Nutzerlogik im MVP.

## Gemeinsame Felder
- `id`: unveränderliche, eindeutige, namensraumfähige ID (z. B. `miracle.growth.small`)
- `schema_version`: Versionsnummer der Definition
- `name_key`, `description_key`: Lokalisierungsreferenzen
- `icon_id`, `visual_id`, `audio_id`: Darstellungsreferenzen
- `tags`: Klassifizierung
- `enabled`: kontrollierte Aktivierung
- `params`: typisierte, pro Definition dokumentierte Werte

## Definitionstypen
| Typ | Beispiele für Felder |
| --- | --- |
| Entity | Erscheinung, Verhaltenstyp, Grundbedürfnisse |
| Plant | Biome, Wachstumsdauer, Nahrungsertrag |
| Resource | Gewicht, Seltenheit, Aufnahmeregeln |
| Building | Materialbedarf, Baufläche, Zweck |
| TerrainTool | Radius, Stärke, Falloff, Kosten |
| Miracle | Effektliste, Essenzkosten, Unlockbedingungen |
| Unlock | Bedingung, Auswirkung, Anzeigeevent |
| Event | Trigger, Cooldown, Reaktion |
| WorldPreset | Weltgröße, Biome, Seedregeln |
| Animation/Audio | Zuordnung zu visuellen/akustischen Events |

## Beispiel: deklaratives Wunder (Schemaillustration, noch kein ausführbarer Inhalt)
```json
{
  "id": "miracle.growth.small",
  "schema_version": 1,
  "name_key": "miracles.growth_small.name",
  "description_key": "miracles.growth_small.description",
  "enabled": true,
  "cost": {"essence": 10},
  "unlock_id": "unlock.nature.first",
  "effects": [{"type": "grow_plant", "radius": 2.5, "intensity": 1.0}]
}
```

Der Effekt `grow_plant` muss zuvor im Spiel registriert sein. Beispielwerte sind keine endgültige Balance.

## Regeln für Editieren und Testen
- Adminoberfläche zeigt Feldtypen, Einheiten, erlaubte Grenzen und Abhängigkeiten.
- Änderungen in Testwelten können zur Laufzeit überprüft werden; produktive Definitionsänderungen nur kontrolliert und mit Versionswechsel.
- Vor Speichern: IDs, Übersetzungen, Assets, Wertebereiche, Zirkelbezüge und Multiplayer-Berechtigungen prüfen.
- Undo/Diff und Import-/Exportberichte für versehentliche Änderungen vorsehen.
- Spielstände speichern Definitionen nicht als unvalidierte Komplettkopie; referenzieren IDs plus nötige Runtime-Werte.
- Fehlende oder alte Definitionen erhalten Migrations-/Fallbackregeln statt stiller Datenverluste.

## Content-Pipeline
Idee -> Definition -> Validierung -> Ingame-Test -> Lokalisierung -> Balancecheck -> Dokumentation -> freigegebenes Contentpaket.

## Modulare Erweiterungen
Siehe [Modular Expansion & Content Studio](modular-expansion.md). Internes Basispaket, typisierte Definitionen und Handler, stabile IDs, validierte Abhängigkeiten, getrennte Testdaten. P3-Erweiterungstest mit zweitem Contentpaket ohne Kerncodeänderung; keine externe Mod-Plattform im MVP.
