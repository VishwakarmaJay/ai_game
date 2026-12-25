# Skill crafting

**Status:** designed · **Updated:** 2026-12-25 · [GDD](../../GDD.md)

At a camp fire the player joins parts into a skill, tests it on a dummy, names it and equips it. It serves "You are the maker" and "Every power has a price".

**Skill = form + essence + twist (optional) + drawback (optional)**

## Rules
1. A **form** is the action. The player can use only the forms of a sworn class, except for one form during a [slip](../dual-class/design.md).
2. An **essence** is the element. It decides colour, sound and the effect on the target.
3. A **twist** changes how the form behaves. One at most.
4. A **drawback** gives budget back in return for a weakness. One at most.
5. Each part costs budget. What is left is **power**, which sets damage or healing.
6. A skill with less than the minimum power cannot be made; the screen says which part is too expensive.
7. Four skills are equipped. The book holds twenty. The first skill made with an essence spends the memory in it; after that the element is yours, and every later skill with it is a free reshaping. A memory of the player's own can pay instead, as in the first scene, and gives its element the same way. Rebuilding at a camp fire is free, so experiments are never punished.
8. The player names the skill. People in the world use that name when they speak of it.
9. The camp fire shows a live preview: shape, damage, cooldown.

## Parts

| Class | Forms |
|---|---|
| Swordsman | Slash, Dash, Flurry |
| Knight | Guard, Slam, Charge |
| Mage | Bolt, Burst, Beam |
| Priest | Blessing, Ward, Judgement |
| Archer | Shot, Volley, Trap |

| Essence | Effect | | Twist | Effect |
|---|---|---|---|---|
| Fire | burns over time | | Split | becomes three weaker copies |
| Frost | slows, then freezes | | Return | comes back to you |
| Storm | jumps to a second enemy | | Linger | leaves an area behind |
| Light | heals you for a part | | Pull | drags enemies in |
| Shadow | weakens the target's hits | | Repeat | happens again after a moment |
| Stone | staggers | | Bounce | leaps between targets |

| Drawback | Weakness |
|---|---|
| Patience | long cooldown |
| Focus | high mana cost |
| Breath | a wind-up before it fires |
| Blood | costs health; can never kill you |

## Numbers

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Budget | 20 + level | points | Growth is felt, old skills stay useful |
| Form cost | 0 to 8 | points | Dash 5, Burst 8, Beam 5, Flurry 3; basic forms 0 |
| Essence cost | 5 | points | All equal, so the choice is about effect |
| Twist cost | 10 | points | Too dear at level 1, natural by level 10 |
| Drawback refund | 10 | points | Players use drawbacks, but not always the same one |
| Minimum power | 5 | points | Refusals are rare after level 10 |
| Damage | weapon damage × power ÷ 20 | — | A normal enemy dies in 2 to 4 hits |

**Example at level 10:** budget 30. Dash 5 + Frost 5 + Linger 10, with Breath giving back 10, leaves 20 power, so 1.0 × weapon damage. The player dashes through a group and leaves an ice trail. They call it "Winter Road".

These parts give 3,150 recipes with one form (15 × 6 × 7 × 5). Many will feel alike; the number that matters is how many a tester can tell apart.

## Edge cases
- Repeat and Bounce have fixed limits, so no skill can loop for ever.
- Healing uses the same budget and is capped per second.
- Guard, Blessing and Ward turn power into protection or healing, not damage.
- Blood stops working at 1 health.

## Open questions
- [ASSUMPTION] Every number above. A script must check every recipe at levels 1, 10, 25 and 50 before balance is trusted.
- [ASSUMPTION] Some twists do nothing useful with some forms, such as Return on Guard. Each pair needs a defined result, or the screen greys it out.

## Phase 0 version
Built: the six Swordsman and Mage forms; Fire, Frost, Storm; Split, Linger, Repeat; Patience and Breath. The numbers are at the top of `game/skill.gd` and `game/skill_runner.gd`. There is no mana yet, so Focus and Blood wait. Skills are not saved when the game closes.

## History
- 2026-12-25: phase 0 version built.
- 2026-12-25: "price" renamed "drawback"; in the story a price is a memory. An essence pays once.
- 2026-12-25: designed.
