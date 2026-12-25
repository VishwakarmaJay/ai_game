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
| 1. The Boat | Chapter 1, can be shared as a demo | Dialogue (plus a simple avatar screen and checkpoint save) | same | 1 to 5 | 20 min |
| 2. The Hunter | Chapter 2 | Slips | + Knight | 5 to 15 | 20 min |
| 3. The First Thaw | Chapter 3 | The turn: the world starts again with someone missing | + Priest | 15 to 25 | 20 min |
| 4. No Bell | Chapter 4 | A companion who fights | + Archer | 25 to 30 | 20 min |
| 5. The Lighthouse | Chapter 5 | Keepsakes: give back or use | all five | 30 to 40 | 20 min |
| 6. Two Winters | Chapter 6, in two steps | Finished dual class | all pairs | 40 to 50 | 20 min |
| 7. The First Day of Spring | Chapter 7 and endings, in two steps | Final boss | all pairs | 50 to 60 | 30 min |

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
**Status: built 2026-12-25 in `game/`, changed the same day for the new story, waiting for playtests.** Script: [01-the-boat.md](script/01-the-boat.md).

| Scene | What happens | Place to build |
|---|---|---|
| Before 1A | Avatar: name, a few ready-made faces, hair and colours | One screen |
| 1A The boat | You wake in fire; Oda pulls you out | Shore and boat |
| 1B The house | Two beds, two bowls | One room |
| 1C The street | First snow, mourners, Nell, small wet footprints, Hanno and his bell | Harbour street |
| 1D The oath house | You choose a class; the page burns black | One room |
| 1E The letter | A child's letter under your pillow | Same house |
| 1F The shore | First Hollow, first skill, first name | Same shore, at night |
| 1G The wall | You scratch the name into the wall, and find hundreds behind the plaster. Afterwards the camp fire opens, with the phase 0 crafting screen | Same house |

What was decided while building it:
- The title screen starts the game: go on, new story, training shore (the old arena), quit. The game saves at the start of each scene and after each crafted skill, in one file.
- All five oaths lie on the table. Only Swordsman and Mage can be sworn; the other three pages say that they come later.
- Canon skills are plain fire: "The First Cut" (Swordsman) and "The First Flame" (Mage) [ASSUMPTION: names]. The first use lands, the second gutters out.
- The memory the player pays decides the element: soup is Fire, bells are Storm, the sea is Frost. The save remembers which one, for later chapters.
- The first Hollow can only fall to the new skill. A player who falls first starts the fight again on the spot.
- The player is level 1 in the chapter and level 5 at the camp fire after it.
- The mourners (Berit, Joren, Signe, Ulf) are four different people, so nobody in the street is seen twice. Only Berit speaks.
- The snow starts on Hanno's line and not before. Every winter in the story begins with that snow.
- Hanno's tune is twelve notes, made in `scripts/audio/make_sounds.py`. Tam must whistle the same notes in phase 5.
- The third board creaks where the letter says it does, on the way to the door.
- The wall has 340 names and fifty tally marks. The new name is on the piece of plaster that stays.
- Old saves with four scenes go on at the matching new scene.
- An empty name field gives "Wren" [ASSUMPTION].

**Test:** the player remembers the name of their skill the next day, and has a theory about the wall.

## Phase 2: The Hunter
Scenes 2A to 2F of the [story](STORY.md). New person: Maren. New place: none, if the street from phase 1 is used for the market.

**Test:** the player rebuilds a skill to win a fight they had lost, and is not sure that Maren is wrong.

## Phase 3: The First Thaw
Scenes 3A to 3E. The hard part is the turn: the same scenes load again with one person taken out. It must be a list of who is missing, not a copy of each scene.

**Test:** testers go quiet, or swear, when the bell does not ring.

## Phases 4 to 7: outline only

| Phase | Main scenes |
|---|---|
| 4. No Bell | The same places, a little wrong; the Hollow have names; Maren and you hold the bridge; the skate |
| 5. The Lighthouse | The ice; Tam; the slate and the whistle; the Voice stops pretending |
| 6A. Joining | The five class forms join by one rule; the dream where any class can be tried |
| 6B. Two winters | Oda fades; the bowl; the steps; the second oath |
| 7A. The last night | The held town; the First, who uses the player's own skills; Spring and One More Winter |
| 7B. Many Hands | The ending for players who gave back every keepsake |

There are four keepsakes, in chapters 4 to 6. Many Hands needs all of them given back. The rare twists they give are designed at the start of phase 4.

## Where it is safe to stop
- **After phase 0:** a cheap answer to "is this fun?"
- **After phase 1:** a demo.
- **After phase 3:** a short game with an open ending.
- **After phase 7:** the whole story.
