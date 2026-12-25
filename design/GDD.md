# Twicesworn — Game Design Document

**Version:** 0.3 (proposal) · **Updated:** 2026-12-25 · [Story](STORY.md) · [Phases](PHASES.md) · [Features](#feature-index) · [Decisions](#decisions) · [Change log](#change-log)

## Summary
You wake in a funeral boat with no memory and a voice in your head. You swear the oath of a class, then do what no other fighter can do: make your own skills, name them, and fight with them. At level 50 you swear a second oath, which the world says is impossible, and learn whose voice it is. The town has lived the same winter fifty times, and only what you make by hand stays.

| | |
|---|---|
| Core fantasy | "I invented that move." |
| Hook | It is like a class-based action RPG, **and also** every skill is one you built, and the second class you choose decides who you were in another winter |
| Genre and camera | Action RPG, third person, behind the shoulder [ASSUMPTION] |
| Players | Single player first [ASSUMPTION] |
| Platforms and input | Windows PC; gamepad, keyboard and mouse [ASSUMPTION] |
| Look | Stylised, painterly, medium-poly: dark sea and stone, bright skills [ASSUMPTION] |
| Length | Not fixed: grows by chapter, about 15 to 30 minutes each [ASSUMPTION] |
| Engine | Godot 4.8, Forward+ |
| Title | Working title; not checked for trademarks or existing games |

## Pillars
1. **You are the maker.** Powerful skills are built, never found whole. If a designer wants to hand out a finished skill as loot, the answer is no: hand out a part.
2. **Every power has a price.** No part is free, and the story follows the same rule. If a skill is best in every situation, it is broken.
3. **Two make one.** Dual class creates joined moves, not a second toolbar. If a feature works the same with one class, it does not belong at level 50.
4. **Readable at a glance.** The player must see what a crafted skill does from its shape and colour. We cut parts that cannot be read in motion.

**Not this game:** an online world, a loot treadmill, a hundred classes, or random skill drops.

## Core loop
```
fight the Hollow → win essences and learn twists → make or change a skill → try it at once → reach a harder place
```
- **Seconds:** four crafted skills, a basic attack, a dodge.
- **Minutes:** a fight teaches a weakness; the camp fire is where you rebuild for it.
- **Hours:** new forms, a keepsake with a hard choice, the next level band.

## Classes
Five, added one at a time by [phase](PHASES.md). Each brings a weapon, a passive and three forms; [skill crafting](features/skill-crafting/design.md) owns the forms.

| Class | Plays like | Passive |
|---|---|---|
| Swordsman | Fast, close, combos | Third hit in a row refunds a little cooldown |
| Knight | Slow, tough, controls space | A blocked hit strengthens the next skill |
| Mage | Distance and area, fragile | Standing still briefly charges the next skill |
| Priest | Heals self, punishes over time | Damage dealt inside a ward heals |
| Archer | Precise, mobile, traps | Bonus for hitting from far away |

Later, only after these five are fun: rogue, summoner, monk, bard, necromancer.

## Feature index

| Feature | Status | Scope | Summary | Docs |
|---|---|---|---|---|
| Skill crafting | designed | MVP | Form + essence + twist + drawback, under a power budget; the player names it | [design](features/skill-crafting/design.md) |
| Dual class | designed | MVP | Second oath at level 50; joins two forms into one move | [design](features/dual-class/design.md) |
| Third-person combat | designed | MVP | Move, dodge, lock on, one combo per class | [design](features/combat/design.md) |
| Avatar creator | idea | MVP | Built simply in phase 1: two bodies, name, ready-made faces, hair and colours | — |
| Keepsakes | idea | later | Four things that belonged to one boy: give each one back, or use it for a rare twist | — |
| Story and dialogue | idea | MVP | One winter that comes again, one companion voice. Chapter 1 is built from its script | — |

## Milestones
Built in eight small phases, each playable and each with a test: see [Phases and scenes](PHASES.md). Built: phases 0 and 1, both waiting for playtests. Next: **phase 2, The Hunter**.

## Decisions

| ID | Date | Decision | Alternatives considered | Why | Affects |
|---|---|---|---|---|---|
| D-001 | 2026-12-25 | Players craft skills, choose a class, and gain a second class at level 50 | — | The user's idea | everything |
| D-002 | 2026-12-25 | Proposed: single player first | co-op; online world | Networking and servers multiply the work, and freely built skills are hard to balance between players | scope |
| D-003 | 2026-12-25 | Proposed: five classes at launch | "many more" at once | Five classes already give ten pairs to animate and balance | scope |
| D-004 | 2026-12-25 | Build in small phases, scene by scene, with no fixed length | 4 hours with 3 classes; 15 hours with 5 | The user's decision | scope, milestones, level pace |

| D-005 | 2026-12-25 | New main story: The Same Winter | the earlier story about twins and a forgotten city; a tyrant without memory; a ferry of the dead | The user's choice. Play and story are the same thing, and places are used again | story, phases, chapter 1 |

## Open questions
- **To confirm:** every [ASSUMPTION] in this folder.
- **Risk, fun:** is building a skill fun, or homework? Phase 0 answers it.
- **Risk, wait:** level 50 arrives in chapter 6. "Slips" let players taste other classes earlier, and phase 0 tests a joined skill first.
- **Risk, scope:** all seven chapters are still a large project for one person. Each phase is a safe place to stop or change.
- **Risk, animation:** fifteen forms need good animation, the weakest part of the current pipeline.

## Change log
**0.4 (2026-12-25):** new [story](STORY.md), The Same Winter; phases 2 to 7 changed to match.

**0.3 (2026-12-25):** milestones and fixed length replaced by [phases](PHASES.md).

**0.2 (2026-12-25):** story rules repaired after review; crafting "price" renamed "drawback".

**0.1 (2026-12-25):** first proposal, with [story](STORY.md), [skill crafting](features/skill-crafting/design.md) and [dual class](features/dual-class/design.md).
