# Dual class: the second oath

**Status:** designed · **Updated:** 2026-12-25 · [GDD](../../GDD.md)

At level 50 the player swears a second class. They gain its forms and the power to **join** one form from each class into a single move. It serves "Two make one". It is also the main turn of the [story](../../STORY.md).

## Rules
1. The first class stays the body: health, main weapon and first passive.
2. The second class adds its three forms and its passive. It cannot be the same class.
3. A **joined skill** uses one form from each class. The second form starts where the first one ends: Dash then Burst explodes at the end of the dash. Order matters.
4. A joined skill takes one essence, one twist and one drawback, like any other skill, and shares the [crafting budget](../skill-crafting/design.md).
5. The choice is permanent in that save, because the story depends on it. Before it, the player can try any class freely in a dream.

## Slips: a taste before level 50
At three points the voice takes over the player's hands, using the forms the player's own hands learned in another winter. For the next stretch of play they may use one form from a class they pick, then it fades. *"Not mine,"* says the Voice. *"One of the others."* It teaches joining early and plants the mystery.

## The ten pairs

| Pair | Title | Example of a joined skill |
|---|---|---|
| Mage + Swordsman | Spellblade | Dash, then Burst where you stop |
| Mage + Knight | Runeguard | Guard, then Beam with what you blocked |
| Mage + Priest | Oracle | Ward, then Bolts from inside it |
| Mage + Archer | Starcaller | Shot, then Burst where it lands |
| Swordsman + Knight | Warlord | Charge, then Flurry |
| Swordsman + Priest | Exorcist | Slash, then Judgement on whoever was cut |
| Swordsman + Archer | Skirmisher | Dash away, leaving a Trap |
| Knight + Priest | Paladin | Slam, then a Ward on the broken ground |
| Knight + Archer | Sentinel | Guard, then Volley |
| Priest + Archer | Pilgrim | Shot, then a Blessing where it lands |

Both orders are allowed, so a Mage who becomes a Swordsman differs from a Swordsman who becomes a Mage: other body, other weapon, other passive first, same title.

## Numbers

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Second oath | 50 | level | Do players reach it? |
| Level cap | 60 | level | Enough time to enjoy the pair |
| Slips | 15, 30, 40 | level | Do players remember them at 50? |
| Joining cost | 10 | points | Joined skills are better in use, not only in damage |
| Level pace | set by [chapter](../../PHASES.md) | — | No grinding: a chapter carries the player through its level range |

There are 10 pairs and 180 ordered joins (10 × 3 × 3 × 2). All of them must work from one rule, "start where the first ended", not from 180 hand-made moves.

## Edge cases
- If the first form is interrupted, the second does not fire and half the cooldown returns.
- If the first form has no landing point, the second starts at the player.

## Open questions
- [ASSUMPTION] All numbers.
- [ASSUMPTION] The choice is permanent. If testers dislike that, allow a change after the story ends.

## Phase 0 version
One joined skill, Dash then Burst, at test level 50. Each half deals 65% damage. The twist belongs to the last form.

## History
- 2026-12-25: first joined skill built.
- 2026-12-25: hour-based level curve replaced by chapter ranges.
- 2026-12-25: designed.
