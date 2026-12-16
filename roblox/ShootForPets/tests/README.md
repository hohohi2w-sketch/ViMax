# Spiel-Test ohne Roblox Studio

`roblox_mock.lua` bildet die benutzten Roblox-APIs nach. `game_test.lua` spielt das ganze Spiel durch: Server und Client zusammen, Spieler-Beitritt, 7 Schüsse mit Fang, Training, Shop, Upgrades, Welt freischalten, Robux, alle Menüs, Vollmond-Event und Speichern.

```bash
npm install fengari
node tests/run_game.js "$PWD/src" tests/game_test.lua
```

Am Ende muss `FEHLER GESAMT: 0` stehen. Der Nachbau ersetzt keinen echten Test in Roblox Studio: Grafik, Physik der Spielfigur und Netzwerk werden nicht nachgebildet.
