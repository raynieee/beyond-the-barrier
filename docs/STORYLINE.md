# Beyond the Barrier: Storyline

The story reference for the game. It was put together from the original story outline, the cutscenes in `core/scene_transition.gd`, and the dialogue in `levels/level_handler.gd`, `level_1.gd`, `level_2.gd` and `level_5.gd`.

Story by Raine Christine Perez and Fides Anna Notes.

## The secret (never shown to the player)

**Otto and Lily think they are reinforcing the barrier. They are actually destroying it.**

The lecterns are a trick. The siblings (and the player) believe each solved lectern repairs the barrier, but every potion actually weakens it. That turns out to be a good thing: **the barrier itself is what fills the creatures outside with a burning bloodlust toward humans.** As it weakens, their rage fades. That is why, at the end, nothing attacks when the barrier is at its weakest. The game has to keep this hidden until the ending:

- The solve animation always *looks* like a successful reinforcement: light blue light, cells sealing, no text that confirms what happened.
- Even so, cracks slowly appear on the barrier from day to day, *despite* what the players are doing. Each day there are a few more than the day before.
- Characters notice the cracks growing and blame something else. They never realise they are the cause.
- Characters (and on-screen instructions) may talk as if the lecterns repair the barrier, for example day 15's "fix the final crack in this section". That's intended: it's what they believe.
- The truth only comes out through the prophecy (Act V) and the ending, when the barrier finally becomes a "veil".

## Characters

| Character | Who they are |
|---|---|
| **Otto** (Player 1) | Prince, Lily's brother (siblings, not twins). One of the "royals who aren't royals at all". The worrier: he keeps pointing out the growing cracks. Name can be changed by the player. |
| **Lily** (Player 2) | Princess, Otto's sister. The empathetic one: she wonders whether the creatures outside are just misunderstood. Name can be changed by the player. |
| **Great-Uncle** | An alchemist who lives in the Edge Forest and maintains the barrier. He teaches the siblings, then disappears on day 4. He was 27 when gunpowder was invented in 1044, decades before the story, so he's simply old. It isn't a clue. |
| **The Rabbit** | Great-Uncle's familiar. It introduces itself as "your Great-Uncle's familiar" and afterwards calls him "my master". It searches for him while the siblings keep working on the barrier. |
| **The Dragon** | Met at the edge of the forest at the end of day 20. The barrier filled its kind with a scorching bloodlust toward humanity. Now that the barrier is weak, and the siblings' aura is calming, it has no wish to hurt them. |
| **The King** | The siblings' father, who exiles them after the kitchen explosion. Nothing else is known about him: no name, no other children. |

## World

- A vast kingdom surrounded by a magical **barrier** (also called the shield).
- **Lecterns** around the forest and town feed the barrier. Each one asks for two potions that solve its equation, and the colour of its runes shows the operation:

| Rune colour | Operation |
|---|---|
| Red | Addition |
| Blue | Subtraction |
| Yellow | Multiplication |
| Green | Division (and later mixed fractions and percentages) |
| Pink | Ratio |

- **Each player can submit only one potion per lectern**, and can carry only one potion at a time.

## Story by act

### Prologue: The Royals of Mischief (before day 1)
Prince Otto and Princess Lily cause a gunpowder explosion in the royal kitchen. Their father exiles them to the Edge Forest to live with their Great-Uncle.

### Prologue continued: Training (days 1–3, basic arithmetic)
- **Days 1–3:** Great-Uncle teaches them how to "reinforce" the barrier: pick up potions, bring them to the lectern, match its number. ("Well since you're here, might as well help me with making the barrier stronger.")

### Act I: The Vanishing (days 4–5, basic arithmetic)
Title card plays before day 4.
- **Day 4:** Great-Uncle **disappears**, leaving his workshop empty, and a huge crack appears in the barrier overnight. With no one else to tend the lecterns, the siblings head into the Edge Forest.
- **Day 5:** They meet the **Rabbit**, who tells them to keep reinforcing the barrier while it searches for clues about where Great-Uncle went.

### Act II: Deception in the Woods (days 6–10, basic arithmetic with larger numbers)
Deeper in the forest, the levels get slightly harder. The rabbit keeps searching, and the cracks seem larger than before. **On day 10 Otto comments on it** ("the cracks are growing massive. Look at the sky!").

### Act III: Scaling Ratios (days 11–15, ratios)
Now they're actually brewing potions in proportions.
- **Day 11:** the Rabbit teaches them how ratios work.
- **Day 12:** basic ratios.
- **Days 13–15:** scaling ratios.

The Rabbit finds it curious that there are **dragon scales** this far out, and later notices the air smells of ash.

### Act IV: Fraction Calibration (days 16–20, mixed fractions)
The lectern equations get harder, and the cracks reach "critical structural instability".

**End of day 20:** after the last lectern, the siblings **meet the dragon** (played as day 20's closing dialogue):
- A massive Dragon steps out from the edge of the forest.
- It explains that ever since the barrier rose, its kind has burned with bloodlust toward humans. But the barrier has weakened, and the siblings' aura is calming, so it has no wish to hurt them.
- Otto: the cracks keep growing, and they must find Great-Uncle soon.
- Lily: maybe the creatures outside were misunderstood all along.

### Act V: The Dragon's Revelation (days 21–25, percentages)
Title card plays before day 21, picking up right after the dragon leaves.
- The Rabbit suddenly remembers a prophecy Great-Uncle once spoke, which fits everything so far:
  > "When royal blood meets the scale, the shield shall become the veil."
- The last lecterns are in the **Town Square**, where people have reported sightings of Great-Uncle.
- **In the dead of night**, the Rabbit helps the siblings sneak around and submit the remaining potions.
- **Day 25:** Otto remarks that Great-Uncle was 27 when gunpowder was invented in 1044, "decades ago". It's a reminder of how long the barrier has stood, not a clue.

### Epilogue: The Shattered Veil (after day 25)
After the final percentages, the barrier is at its weakest, **but no monster or dragon tries to break through**. The shield shatters into a glittering, peaceful veil. The curse of bloodlust lifts and peace returns.

## Rules for game content

- **Solve animation:** use light blue for the beam, pulse and barrier, whatever the lectern's rune colour. Show no text. The number of cracks left afterwards grows with the day number.
- **Barrier condition by act:**
  - Days 1–3: barely cracked.
  - Day 4 onward: one big crack.
  - Acts II–IV: steadily worse.
  - Act V: very thin.
- **Lighting by area:** `_apply_environmental_color_shift` in `level_handler.gd` tints each area:
  - Days 1–5: normal daylight.
  - Days 6–15: Deep Woods, purple.
  - Days 16–20: Dragon Domain, warm orange-red.
  - Days 21–25: Town Square at night, indigo.
- **Speech bubbles** are short and in character:
  - "Can't carry anymore ;;" (trying to pick up a second potion)
  - "I can only submit 1 potion!" (using the same lectern twice)
- **The solve itself never confirms anything:** no "the barrier is stronger" message after a solve. Lines from characters, or instructions that assume the lecterns repair it, are fine, because that's the trick.

## The prophecy

> "When royal blood meets the scale, the shield shall become the veil."

It's spoken by the Rabbit in the Act V title card, right after the siblings meet the dragon. Line by line:

- **"Royal blood"** means the siblings, a prince and a princess.
- **"Meets the scale"** has two meanings, and both come true:
  - **The dragon.** The siblings literally meet a scaled creature. Dragon scales show up on the forest floor from day 11, leading toward that meeting.
  - **The scales of measurement.** The siblings spend the game weighing out potions: ratios, scaling ratios, exact fractions. Act III is literally called "Scaling Ratios".
- **"The shield shall become the veil"** means the barrier stops being a wall. It weakens into a thin, harmless veil, which is exactly what happens in the epilogue ("The Shattered Veil").

So the prophecy predicted the twist all along: by working the lecterns ("the scale") and meeting the dragon, the siblings were always going to break the shield.

**When do they meet the dragon?** At the end of day 20, in that level's closing dialogue, as the original outline has it. The Act V card before day 21 then opens with the Rabbit recalling the prophecy.

## Open questions

- **Great-Uncle's fate:** the Town Square sightings are set up but never resolved. Did he know the lecterns weaken the barrier, or plan it?
