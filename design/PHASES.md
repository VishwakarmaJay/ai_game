# Twicesworn — Phases and scenes

**Updated:** 2026-12-25 · Proposal · [GDD](GDD.md) · [Story](STORY.md) · Contains story secrets

The game is built one small, playable phase at a time. There is no fixed total length.

## Rules for every phase
1. It ends with something a person can play from start to finish.
2. It adds one new major system at most; the rest reuses what exists. Phase 0 is the exception, because it tests the two biggest risks in throwaway form.
3. It has a test. If the test fails, fix or change the phase before starting the next one.
4. Only the next phase is planned in detail.

## Overview

| Phase | Playable result | New system | Classes | Levels | Play time [ASSUMPTION] |
|---|---|---|---|---|---|
| 0. Arena | Grey test room | Crafting, basic combat, a rough joined skill | Swordsman, Mage | set by hand | 5 min |
| 1. The Boat | Chapter 1, can be shared as a demo | Dialogue (plus a simple avatar screen and checkpoint save) | same | 1 to 5 | 15 min |
| 2. The Street | Chapter 2 | Slips | + Knight | 5 to 15 | 20 min |
| 3. The Lullaby | Chapter 3 | Echoes | + Priest | 15 to 25 | 20 min |
| 4. The Plain Shield | Chapter 4 | A companion who fights | + Archer | 25 to 30 | 20 min |
| 5. The Empty Harbour | Chapter 5 | Large groups of Hollow | all five | 30 to 40 | 20 min |
| 6. Twicesworn | Chapter 6, in two steps | Finished dual class | all pairs | 40 to 50 | 20 min |
| 7. The Open Book | Chapter 7 and endings, in two steps | Final boss | all pairs | 50 to 60 | 30 min |

A chapter carries the player through its level range, so level 50 depends on story progress, not on hours of grinding. Levels are given at set points in the story; experience points are added only if testers miss them. A player can start again with a class added later.

## Phase 0: Arena
**Status: built 2026-12-25 in `game/`, waiting for playtests.** No story. A first human player and a faceless Hollow replaced the capsules the same day, and the grey arena became the night shore of Kareth: the same place scene 1D needs. It answers the two biggest risks first.

| Part | What is built |
|---|---|
| 0A | Move, dodge, basic attack, one simple enemy |
| 0B | Crafting screen: 3 forms each for Swordsman and Mage, 3 essences, 3 twists, 2 drawbacks |
| 0C | One rough joined skill: Dash, then Burst |

**Test:** a new player makes three different skills without help and wants to make a fourth. The joined skill feels better than two separate skills.

## Phase 1: The Boat
**Status: built 2026-12-25 in `game/`, waiting for playtests.** Script: [01-the-boat.md](script/01-the-boat.md).

| Scene | What happens | Place to build |
|---|---|---|
| Before 1A | Avatar: name, a few ready-made faces, hair and colours | One screen |
| 1A The boat | You wake in fire; Oda pulls you out | Shore and boat |
| 1B The house | Two beds, two bowls | One room |
| 1C The oath house | You choose a class; the page burns black | One room |
| 1D The shore | First Hollow, first skill, first name. Afterwards the camp fire opens, with the phase 0 crafting screen | Same shore, at night |

What was decided while building it:
- The title screen starts the game: go on, new story, training shore (the old arena), quit. The game saves at the start of each scene and after each crafted skill, in one file.
- All five oaths lie on the table. Only Swordsman and Mage can be sworn; the other three pages say that they come later.
- Canon skills are plain fire: "The First Cut" (Swordsman) and "The First Flame" (Mage) [ASSUMPTION: names]. The first use lands, the second gutters out.
- The memory the player pays decides the element: soup is Fire, bells are Storm, the sea is Frost. The save remembers which one, for later chapters.
- The first Hollow can only fall to the new skill. A player who falls first starts the fight again on the spot.
- The player is level 1 in the chapter and level 5 at the camp fire after it.
- An empty name field gives "Wren" [ASSUMPTION].

**Test:** the player remembers the name of their skill the next day, and asks who the voice is.

## Phase 2: The Street

| Scene | What happens |
|---|---|
| 2A | At the camp fire, the Murmur teaches twists and drawbacks |
| 2B | Tobin comes to arrest you; his skill gutters out and yours does not |
| 2C | First slip: you fight as another class. *"Not mine."* |
| 2D | A crowd sees your skill. By morning, children shout its name |

**Test:** the player rebuilds a skill to win a fight they had lost.

## Phase 3: The Lullaby

| Scene | What happens |
|---|---|
| 3A | You follow a humming Hollow through the fog |
| 3B | You find the first Echo: a lullaby |
| 3C | You use it for a rare twist, or return it to the old man |
| 3D | You learn that the Hollow are people |

**Test:** testers disagree about what to do with the Echo.

## Phases 4 to 7: outline only

| Phase | Main scenes |
|---|---|
| 4. The Plain Shield | Tobin's oath goes out in battle; second slip; he stays with a plain shield |
| 5. The Empty Harbour | Third slip, *"Closer."*; the harbour with no town; Voss and her flowers |
| 6A. Joining | The five class forms join by one rule; the dream where any class can be tried |
| 6B. Twicesworn | The steps; the silent Murmur; the second oath; the twin's name. The twin uses the player's face with other hair and colours |
| 7A. The Open Book | The tower; Voss; Two Plates and Your Turn |
| 7B. The Gift | The ending for players who returned every Echo; the new-game voice |

There is one Echo in each of chapters 3 to 6, so four in all. More can be added later. The Gift needs all of them returned. The rare twists they give are designed at the start of phase 3.

## Where it is safe to stop
- **After phase 0:** a cheap answer to "is this fun?"
- **After phase 1:** a demo.
- **After phase 3:** a short game with an open ending.
- **After phase 7:** the whole story.
