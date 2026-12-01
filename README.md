# Beyond the Barrier

A two-player co-op puzzle platformer about potions, math, and a crumbling magic barrier. Made with Godot 4.6.

## Story

Prince Otto and Princess Lily are the castle's troublemakers, the "royals who aren't royals at all". After they blow up the royal kitchen with gunpowder, their father exiles them to the Edge Forest to live with their Great-Uncle, an alchemist who keeps the barrier around the kingdom strong.

Then their Great-Uncle disappears. With help from his rabbit familiar, the twins must keep reinforcing the barrier while it cracks wider every day. They also start to wonder what is really waiting on the other side.

## How to Play

Every day the barrier needs a fresh seal. Each level has a **lectern**, and its runes tell you which equation it needs:

| Rune colour | Operation | Example |
| --- | --- | --- |
| 🔴 Red | Addition | `? + ? = 120` |
| 🔵 Blue | Subtraction | `? - ? = 45` |
| 🟡 Yellow | Multiplication | `? * ? = 24` |
| 🟢 Green | Division & percentages | `? / ? = 1 1/2` |
| 🩷 Pink | Ratios | `? : ? = 2:5` |

1. Find the lectern first, so you know what equation it needs.
2. Explore the level and pick up potions. The number above each potion is its potency.
3. Each player brings one potion to the lectern. If the two potions solve the equation, the barrier is sealed and the next day begins.
4. If the potions don't solve it, the mixture explodes and the level restarts.

The game has 25 days across five acts, plus a prologue and an epilogue. The puzzles move from basic arithmetic to ratios, mixed fractions and percentages.

## Controls

Both players share one keyboard, or one touchscreen.

| Action | Player 1 | Player 2 |
| --- | --- | --- |
| Move | `A` / `D` | `←` / `→` |
| Jump | `W` | `↑` |
| Pick up / use lectern | `E` | `Ctrl` |
| Drop potion | `Q` | `Shift` |

On phones and tablets, each player gets their own set of on-screen buttons, including diagonal jump buttons. You can also drop a potion by tapping its item slot.

## Features

- Local two-player co-op
- Story cutscenes between acts
- Multiple save slots with custom player names
- Achievements and a stats menu that tracks your attempts and clear times
- An in-game Rune Guide that explains each operation
- Built for both desktop and mobile in landscape

## Running the Project

1. Install [Godot 4.6](https://godotengine.org/download/).
2. Clone this repository and open `project.godot` in Godot.
3. Press **F5** to play.

To build for Android, use **Project → Export** with the included Android preset.

## Project Structure

```
core/       Autoloads: save system, scene transitions, audio, notifications
levels/     Level scenes and level_handler.gd (per-day puzzle settings)
objects/    Lecterns, potions, and other interactables
players/    Player controllers and the co-op camera
ui/         Menus, dialogue, cutscenes, and touch controls
assets/     Sprites, fonts, and music
```

To add a custom layout for a day, save it as `levels/level_N.tscn`. Days without their own scene use their act's shared layout. You set each day's operation, target, potions and dialogue in `LEVEL_CONFIGS` in `levels/level_handler.gd`.

## Credits

- **Game design & programming:** Raine Christine Perez
- **Story:** Raine Christine Perez and Fides Anna Notes
- **Character sprites (Otto & Lily):** Christien Dana Reala
- **Touch controls:** Raine Christine Perez
- **Backgrounds & platforms:** [Sunny Land Collection](https://ansimuz.itch.io/) by Luis Zuno (Ansimuz), CC0
- **Music:** 'Charting' by Hvegel on #Uppbeat (https://uppbeat.io/c/hvegel)
- **Fonts:** Cardo, English Towne, Nickburg

## License

© 2026 Raine Christine Perez. All rights reserved.
