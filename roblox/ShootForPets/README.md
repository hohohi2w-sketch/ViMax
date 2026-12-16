# ⚽ SHOOT FOR PETS – Roblox-Spiel

Multiplayer-Simulator für bis zu 6 Spieler: Fußbälle schießen, Tiere fangen, Geld verdienen, 10 Welten freischalten.

## Starten

1. **`ShootForPets.rbxlx`** in **Roblox Studio** öffnen (Datei → Öffnen von Datei…).
2. Es erscheint ein Schild „Drücke oben auf PLAY“. Oben auf **▶ Play** drücken.
3. Die ganze Welt baut sich jetzt automatisch auf. Das dauert ein paar Sekunden.

Wenn etwas schiefgeht, erscheint **im Spiel oben links ein roter Fehlerkasten**. Davon einfach ein Foto schicken.

**Speichern im Studio:** Datei → Auf Roblox veröffentlichen, dann *Spieleinstellungen → Sicherheit → „Studio-Zugriff auf API-Dienste aktivieren“*.
**6 Spieler:** Spieleinstellungen → Orte → Max. Spieler = 6.
**Mehrspieler testen:** Reiter *Test* → *Clients und Server* → 2–6 Spieler → Start.

## So spielt man

| Was | Wie |
|---|---|
| Schießen | Auf die lange **orange Schusslinie** stellen → **⚽ SCHIESSEN** (oder E) → im richtigen Moment klicken/tippen/Leertaste |
| Kraftleiste | 🔴 Rot = schwach · 🟢 Grün = gut · 🌈 Regenbogen (ganz schmal) = PERFEKT + Glücksbonus |
| Fangen | Der Ball fliegt, hüpft, rollt und bleibt in einer Welt liegen. Das **erste Tier, das ihn berührt**, gehört dir. |
| Training | An deiner **Trainingsmaschine** E drücken → jede Sekunde mehr ⚡ Schusskraft, Klicken = Extra-Kraft. **F** = Maschine verbessern |
| Base | Ausgerüstete Tiere laufen in deinem **Gehege** und bringen Geld pro Sekunde. Die besten 3 stehen auf den Podesten. |
| Menüs | 🐾 Tiere (P) · 📖 Index (I) · ⚽ Bälle (B) · ⬆️ Upgrades (U) · 🗺️ Teleport (T) · 💎 Robux |

## Inhalt

- **Kompakter Startbereich**: 6 Gehege nebeneinander, eine lange Schusslinie an der Kante, dahinter liegt die Strecke in einer Schlucht.
- **10 Welten**, eine hinter der anderen: Wiese, Dschungel, Wüste, Eis, Vulkan, Unterwasser, Süßigkeiten, Weltraum, Kristall und das **Himmelsreich der Ewigkeit**. Jede Welt hat eigene Deko, ein eigenes Wahrzeichen, Tunnel, Wege, Partikel und eigene Licht- und Farbstimmung.
- **84 Tiere** (81 + 3 Vollmond-Tiere) in **8 Seltenheiten**: Gewöhnlich, Selten, Episch, Legendär, Mythisch, Geheimnisvoll, Ultra und Ewigkeit.
- **5 Varianten**: Normal, Silber (≈1/3), Gold (≈1/5), Diamant (sehr selten) und Regenbogen (extrem selten), jede mit eigenen Effekten.
- **Tier-Index**: alle Tiere als 3D-Karten, unentdeckte als Silhouette, dazu Varianten-Punkte und Fortschritt.
- **11 Fußbälle** mit eigenem Design, eigenen Effekten, Kraft- und Glücksmultiplikator. Einer davon ist ein Premium-Ball für Robux.
- **Trainingsmaschine** mit 10 Leveln; sie verändert ihr Aussehen mit jedem Level.
- **Upgrades**: Tier-Plätze (5 → 15), Glück, Geld-Boost, Maschine.
- **Events** alle 30 Minuten (im Studio das erste nach 90 Sekunden):
  - 🌕 **Vollmond**: Nacht, großer Mond, Fledermäuse, Glühwürmchen, Event-Tiere und doppeltes Glück
  - 💰 **Goldrausch**: doppeltes Geld
- **Speichern** per DataStore mit Autosave jede Minute.

**Balancing** (simuliert): Welt 2 nach ca. 4–6 Minuten, Welt 10 nach ca. 8–12 Stunden Spielzeit. Das Spiel ist **komplett ohne Robux durchspielbar**.

## Anpassen

Alle Zahlen stehen in `ReplicatedStorage → Shared → Config`: Tiere, Preise, Welten, Bälle, Event-Zeiten, Robux-IDs und Musik.

- **Robux:** Lege auf create.roblox.com Developer Products und Game Passes an und trage die IDs bei `id = 0` ein. Mit ID 0 sind Käufe im Studio gratis, damit du sie testen kannst.
- **Musik:** Suche im Creator Store Musik aus und trage die IDs in `Config.Music` ein (z. B. `"rbxassetid://123..."`).

## Aufbau (für Entwickler)

```
ReplicatedStorage/Shared/   Config, Economy (Logik), BallPhysics, AnimalModels, BallModels, Util
ServerScriptService/Main    Startet alles
  Modules/                  DataService, HubBuilder, BiomeBuilder, Decor, BuildKit, BaseService,
                            AnimalService, ShootService, TrainingService, ShopService, EventService, Graphics
StarterPlayerScripts/Client Startet die Client-Module
  ClientModules/            UI, State, Hud, Menus, Shooting, Training, World
```

Der Server prüft alles selbst: Timing, Kraft, Flugbahn, Fang, Preise und Geld. Der Client zeigt es nur an.
Place-Datei neu bauen: `python3 build_place.py`. Live-Sync mit Rojo: `rojo serve`.
