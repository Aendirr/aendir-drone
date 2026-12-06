# aendir-drone

A controllable camera drone for FiveM with night vision, thermal vision, a live HUD and Rockstar Editor recording. Works with QBox, QBCore and ESX, and supports ox_inventory, qb-inventory and qs-inventory.

[Türkçe](README.tr.md)

## Features

- Deploy the drone from an item. It takes off in front of you, and the pilot plays a tablet animation
- Smooth physics-based flight: move, strafe, climb/descend, boost
- Mouse look and mouse wheel zoom
- Vision modes: normal, night vision, thermal
- HUD: battery, signal strength, altitude, distance, speed, heading, zoom, mode, LIVE/REC
- Limited battery (boost drains it faster) and limited range, with signal noise as you get far away
- When the battery runs out, the signal is lost or the pilot gets hurt, the drone falls where it is
- Landing drones stay in the world. Anyone can walk up and pick them up (ox_target or an E prompt)
- Recording through Rockstar Editor (R). **Rockstar Editor must be enabled for recording**
- Languages: English, Türkçe, Deutsch, Italiano, Русский, العربية, हिन्दी

## Requirements

- [ox_lib](https://github.com/overextended/ox_lib)
- OneSync (enabled by default on QBox)
- Optional: [ox_target](https://github.com/overextended/ox_target)

## Installation

1. The folder must be named **`aendir-drone`**.
2. Add it to `server.cfg` after ox_lib:
   ```
   ensure aendir-drone
   ```
3. Set `Config.Locale`, `Config.Framework`, `Config.Inventory`, `Config.Target` and `Config.Item` in `config.lua`.
4. Add the item to `ox_inventory/data/items.lua`:

```lua
['drone'] = {
    label = 'Drone',
    weight = 1500,
    stack = false,
    close = true,
    consume = 0,
    server = { export = 'aendir-drone.useItem' },
},
```

`consume = 0` is required. The script removes the item itself when the drone takes off and gives it back when it is picked up. Put a `drone.png` icon in `ox_inventory/web/images/`.

For qb-inventory or qs-inventory, set `Config.Inventory` to `'qb'` or `'qs'`. The item only needs to exist in your inventory.

## Controls

| Key | Action |
|---|---|
| `W A S D` | Move |
| `Space / Left Ctrl` | Up / down |
| `Left Shift` | Boost |
| Mouse | Look around |
| Mouse wheel | Zoom |
| `E` | Switch vision mode |
| `R` | Start / stop recording |
| `Backspace` | Land |

All keys can be changed in `Config.Controls`.

## Recording (Rockstar Editor)

> **Rockstar Editor must be enabled for recording.** If the server has disabled it, recording won't start and the player is warned.

Clips are saved on the player's own computer under Rockstar Editor > Clip Management. Exported videos go to `Documents/Rockstar Games/GTA V/Videos`. Set `Config.Recording.enabled = false` to turn recording off.

## Configuration notes

- `Config.Flight`: speed, boost, acceleration, range, maximum altitude, battery time (seconds).
- `Config.Camera`: field of view, zoom limits, mouse sensitivity, and whether night/thermal vision are available.
- `Config.Model`: the drone prop. The default is `ch_prop_casino_drone_02a`.
- `Config.Pilot`: the pilot's animation and the tablet prop in their hand.
- Set `Config.Target = false` to use an `[E]` prompt instead of ox_target for picking up drones.
- Landed drones are not saved to the database. They disappear on server restart, and a drone that is still flying is removed if the pilot disconnects.

## Languages

Set `Config.Locale` to one of: `en`, `tr`, `de`, `it`, `ru`, `ar`, `hi`. To add one, copy `locales/en.lua`, change `Locales['en']` to your code and translate it. Missing keys fall back to English.

## License

MIT
