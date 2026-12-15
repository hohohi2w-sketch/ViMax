# 🐾 Pet Arena Shooter – Roblox-Map

Eine komplette Roblox-Map: eine gerade Strecke nach vorne mit 8 Arenen voller Pets, die du mit Waffen abschießt und auf deiner Base platzierst.

## Schnellstart (ohne Programmierkenntnisse)

1. **`PetArenaShooter.rbxlx`** herunterladen.
2. In **Roblox Studio** öffnen (Datei → Öffnen bzw. Doppelklick).
3. Auf **Play** drücken. Die ganze Map wird beim Start automatisch gebaut.

> Im Bearbeitungsmodus ist die Welt leer: Die Map entsteht erst beim Start des Spiels durch das Script.
> Speichern im Studio: *Spieleinstellungen → Sicherheit → „Studio-Zugriff auf API-Dienste aktivieren“*.

## Was ist drin?

| Bereich | Beschreibung |
|---|---|
| **Gerade Strecke** | Vom Start-Hub geht es geradeaus nach vorne durch 8 Arenen bis zum goldenen Pokal. |
| **8 Arenen** | Sonnenwiese, Goldene Wüste, Eisgipfel, Vulkankrater, Kristallhöhle, Zuckerland, Weltraumstation, Goldener Himmel. Jede Arena hat eigene Deko, Farben und 3 eigene Pets (24 Pets insgesamt, von Gewöhnlich bis Mythisch). |
| **Tore** | Jede Arena wird mit Coins freigeschaltet (E am Tor drücken oder im Teleport-Menü). |
| **Pets abschießen** | Klicken (oder gedrückt halten) zum Schießen. Abgeschossene Pets landen im Inventar und bringen Coins. Ab Arena 2 fliehen die Pets: Du brauchst mehr Reichweite. |
| **Base** | Jeder Spieler bekommt eine eigene Base mit 10 Sockeln. Platzierte Pets bringen jede Sekunde Coins. |
| **Training** | 4 Trainings-Plattformen: Draufstellen erhöht deine Reichweite. Höhere Plattformen trainieren schneller. |
| **Waffenladen** | 9 Waffen von der Wasserpistole bis zum Regenbogen-Laser (mehr Schaden, Feuerrate und Reichweite). |
| **Robux-Shop** | Ein begehbares Gebäude mit automatischen Schiebetüren. Darin: Coin-Pakete, +100 Reichweite, 2x Coins, 2x Training, Turbo-Feuer und die Galaxie-Kanone. |
| **Grafik** | Future-Beleuchtung, Atmosphäre, Bloom, Sonnenstrahlen, Farbkorrektur, Tiefenunschärfe, Wasser mit Spiegelung, Wolken und leuchtende Neon-Effekte. |

**Steuerung:** Klick = schießen · `P` Pets · `G` Waffen · `T` Teleport · `B` Shop · `E` an Sockeln, Toren und Läden.
Beim Zielen färbt sich ein Pet **grün** (in Reichweite) oder **rot** (zu weit weg). Ein Ring am Boden zeigt deine Reichweite.

## Robux-Produkte einrichten

1. Spiel veröffentlichen (Datei → Auf Roblox veröffentlichen).
2. Auf [create.roblox.com](https://create.roblox.com) → dein Spiel → **Monetarisierung**:
   - 4 **Developer Products** anlegen (Coin-Beutel, Coin-Truhe, Coin-Schatz, +100 Reichweite)
   - 4 **Game Passes** anlegen (2x Coins, 2x Training, Turbo-Feuer, Galaxie-Kanone)
3. Die IDs in `ReplicatedStorage → Config` bei `id = 0` eintragen.

Solange die ID `0` ist, sind die Käufe **im Studio gratis**, damit du sie testen kannst. Im echten Spiel kommt dann eine Meldung, dass das Produkt noch nicht eingerichtet ist.

## Zu „4K-Grafik“

Roblox rendert immer in der Auflösung deines Bildschirms. Auf einem 4K-Monitor läuft die Map also in 4K. Die Map nutzt dafür die beste Beleuchtung (**Future**) und alle Nachbearbeitungs-Effekte.
Für die beste Optik: Im Spiel **Esc → Einstellungen → Grafikmodus: Manuell → Grafikqualität ganz nach rechts (10)**.

## Anpassen

Alles Wichtige steht in **`src/ReplicatedStorage/Config.lua`** (im Studio: `ReplicatedStorage → Config`):
Pets (Name, Farbe, Leben, Belohnung, Einkommen), Arenen (Kosten, Fluchtdistanz), Waffen, Trainings-Plattformen und Robux-Produkte.

## Für Entwickler

```
src/
  ReplicatedStorage/     Config, PetModels, WeaponModels (geteilt)
  ServerScriptService/   Main.server.lua + Modules/ (MapBuilder, Data, Pets, Base, Combat, Training, Shop, Graphics)
  StarterPlayerScripts/  Client.client.lua (HUD, Menüs, Schießen, Effekte)
```

- Place-Datei neu bauen: `python3 build_place.py`
- Oder mit [Rojo](https://rojo.space) live syncen: `rojo serve` (nutzt `default.project.json`)
- Der Server prüft alles selbst (Feuerrate, Reichweite, Raycast, Preise). Der Client schickt nur die Zielposition.
