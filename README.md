# KCDXpMultiply: Fivefold Leveling

A mod for the first **Kingdom Come: Deliverance** (made for version 1.9.7) that multiplies XP gains by 20.

## What it changes

- **Skills and stats:** 20x XP from combat, stealth, lockpicking, pickpocketing, alchemy, herbalism, hunting, riding, reading, drinking, repairing and the dog
- **Stat books:** 20x XP
- **Paid trainers:** 20x XP per lesson, same prices
- **Leg Day perk:** 20 strength XP per herb pick instead of 1

Quest rewards are not changed.

## Install

1. Back up your saves. XP you gain stays in the save even if you remove the mod.
2. Copy the `fivefold_leveling` folder into `KingdomComeDeliverance/Mods/` (create `Mods` if it doesn't exist).
3. Restart the game.

To uninstall, delete `Mods/fivefold_leveling`.

## Change the values

Edit the files in `src/`, then run `python3 build.py`:

| File | Contents |
|---|---|
| `src/Libs/Tables/rpg/rpg_param__fivefold_leveling.xml` | XP for skills and stats |
| `src/Libs/Tables/rpg/document_reward__fivefold_leveling.xml` | Stat books |
| `src/Libs/Tables/rpg/buff__fivefold_leveling.xml` | Leg Day perk (`hgs+20`) |
| `src/Scripts/Script/Trainers.lua` | Trainers (`xp * 20`) |

## Compatibility

Conflicts with other mods that replace `Scripts/Script/Trainers.lua` or change the same XP settings.

## Status

The game loads the skill, stat and book changes. The trainer and Leg Day changes have not been confirmed in game yet.

---

Unofficial fan mod. Kingdom Come: Deliverance and its original files, including the script `Trainers.lua` is based on, belong to Warhorse Studios.
