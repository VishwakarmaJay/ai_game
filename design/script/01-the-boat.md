# 01 — The Boat

**Winter fifty-one · Level 1 · Draft 2, 2026-12-25** · [Story](../STORY.md) · [Skill crafting](../features/skill-crafting/design.md)

Variables: `{player_name}`, `first_class` (swordsman, knight, mage, priest, archer), `{canon_skill}`, `first_price`, `{skill_name}`.
Lines in `[brackets]` are stage directions or conditions. YOU lines are player choices.

---

## 1A. The boat
*The harbour mouth, Kareth. Dusk. Fog, and funeral bells.*

[Black screen. Fire crackling. A bell, far away.]
[The player wakes on their back. Flames run along the side of the boat. Smoke fills the sky.]

ODA (shouting, off): Stay down! Stay down, you fool!
[A boat-hook bites the wood. The boat drags into the shallows. Hands haul the player over the side.]
ODA (breathless): {player_name}. You were dead. I closed your eyes myself.
ODA (angry, shaking): Three days you lay in the front room. Cold as a step.

YOU:
1. "Who are you?"
   ODA (hurt, hiding it): Oda. Oda Marr. I keep your house. You know that.
   ODA (quieter): You don't know that.
2. "I'm cold."
   ODA (blunt): Of course you are. You've been in the sea.

ODA (firm): Up. Lean on me. Don't argue. There's soup.

---

## 1B. The house
*The player's house above the shingle. Night is falling.*

[Two beds against the far wall. Two bowls on the table.]

ODA (brisk): Sit. Eat. Talk after.

YOU (each option once; then "Eat."):
1. "Whose bed is that?"
   ODA (puzzled): Yours. They're both yours, I suppose. That one's always been there.
   ODA (frowning, then letting it go): Never thought about it. Eat.
2. "Why two bowls?"
   ODA (looking at the second bowl a long moment): I always do two. Don't ask me why.
   [She pours the second bowl back into the pot.]
   ODA (gruff): Waste not.
3. "Eat."

ODA (quiet): You went off the harbour wall on Oath Night. In the storm. Before your turn came.
ODA (frowning): Nobody saw why. You never went near that wall in your life.
ODA (blunt): The scribe's still up. You missed your oath. Best not miss it twice.

---

## 1C. The street
*Harbour street. Evening. A bell, slow and near.*

[Neighbours in dark wool stand along the houses. They have come from a funeral. They stop talking.]

BERIT (very still): I washed your hands. I washed them myself.
ODA (walking on): Then you know they're clean. Let us past, Berit.

[A small girl runs up and stops too close.]
NELL (loud): Did it hurt?
YOU:
1. "I don't remember."
   NELL (pleased): That's good. I'd remember. I remember everything.
2. "Yes."
   NELL (nodding): I thought so. You did look cross.
NELL (hopeful): There was going to be cake. Is there still cake?
ODA: Home, Nell.

[The harbour wall. Steps go down to the black water. The player looks at them.]
[Wet footprints come up the steps and stop at the top. They are small.]
ODA (slowly): Child's feet. Up out of the water.
ODA (letting it go): Some child playing. Come away from there.

[Beside the oath house stands a bell in a wooden frame. An old man pulls the rope, humming.]
HANNO (friendly): Evening. Don't mind me. You're paid up till tomorrow.
YOU:
1. "I'm not dead."
   HANNO: No. I can see that.
   HANNO (worried): But it was three days' money. I'd have to give some back.
2. "What is that tune?"
   HANNO (surprised): Was I humming? I always do.
   HANNO: Couldn't tell you where I had it from.
[It begins to snow.]
HANNO (looking up): There. First snow. Now it's winter.

---

## 1D. The oath house
*The square by the harbour. Late evening. Five pages lie on a stone table.*

SCRIBE (tired, exact): Name.
ODA: {player_name}. Same as on Oath Night.
SCRIBE (flat): The register says you are dead.
ODA (blunt): Then the register can cross it out.
SCRIBE (sighing): Choose your oath. The Canon gives each of you the same.

[Class choice: Swordsman, Knight, Mage, Priest, Archer. Sets `first_class`.]

[if first_class == swordsman] SCRIBE: The sword. Every cut you will ever need is on this page.
[if first_class == knight] SCRIBE: The shield. Stand where you are told, and nothing passes.
[if first_class == mage] SCRIBE: The fire. The same fire as every mage in Kareth. It is enough.
[if first_class == priest] SCRIBE: The ward. Heal what you can. Judge the rest.
[if first_class == archer] SCRIBE: The bow. Strike from far away, and live long.

[The scribe presses the page to the player's forearm. It burns. The page turns black, edge to edge.]
SCRIBE (still): ...That is not how it burns.
ODA (sharp): Is it done or isn't it?
SCRIBE (after a pause, careful): It holds. It is done. Go home, {player_name}.

[UI: "Oath sworn: {first_class}. Canon skill learned: {canon_skill}."]

---

## 1E. The letter
*The house. Night. The fire is low.*

[The player cannot sleep. Oda is snoring. The other bed is empty. There is paper under the pillow.]
[A letter, in a child's very neat hand:]
LETTER: You will be cold. The third board creaks. Please eat something. Do not trust the ice.
[There is no name. The player gets up and crosses the floor. The third board creaks.]

---

## 1F. The shore
*The shingle below the house. Night. Thick fog. The boat's ashes at the tideline.*

[Player control returns on the shore.]
[A shape steps out of the fog. It has no face. There is a fresh burn on its forearm, half seen. It walks towards the player and does not stop.]
[Tutorial prompt: use {canon_skill}.]
[The first use lands. The Hollow staggers, and keeps walking.]
[The second use gutters out: a thin flicker, then nothing. The Hollow is close.]

VOICE (urgent, close): Not like that. Give it to me.
[The Hollow's next step hangs in the air.]
[A reduced crafting screen opens: the forms of `first_class`, then one memory.]
VOICE (quick): Pick a shape. The one your hands know.

[if first_class == swordsman] VOICE (pleased): A sword. Quick hands. I like quick.
[if first_class == knight] VOICE (dry): Shield first. Sensible. One of us should be.
[if first_class == mage] VOICE (eager): Fire from a book. Let's take it out of the book.
[if first_class == priest] VOICE (warm): A healer. Lovely. Heal us, then.
[if first_class == archer] VOICE (relieved): From over there. Yes. Far is good. Far is very good.

VOICE (quieter): Now what it's made of. That costs. Everything does. Give me something small you remember.

YOU (sets `first_price`, which also sets the element):
1. "The smell of the soup." [Fire]
   VOICE (sorry): She'll make more.
2. "The sound of the bells." [Storm]
   VOICE: Kareth has plenty of bells.
3. "The cold of the sea." [Frost]
   VOICE: Nobody will miss that one.

[The memory goes. A small blank where it was.]
VOICE (fast, frightened, almost laughing): Good. Lovely. Now you swing.

[Time returns. The player uses the new skill. The Hollow comes apart like fog in wind.]
[Something pale is left on the stones.]

VOICE (breathless): We did that. You did that. It needs a name.
[Naming prompt. Sets `{skill_name}`.]
VOICE (trying it out): {skill_name}.
VOICE (warm): Good. Say it like you mean it. Names stay.

YOU:
1. "Who are you?"
   VOICE (too quickly): Someone on your side. Ask me something easier.
2. "Will it come back?"
   VOICE (unsure): I don't know. We'll be ready.

VOICE (gentle): Go home. She'll have kept a plate for you.

[Inside, on the table: a plate under a cloth. Beside it, a second one.]

---

## 1G. The wall
*The house. Later. The player stands at the bed with a nail.*

[Prompt: scratch the name into the wall.]
VOICE (too fast): Not there. Anywhere but there.
[The player scratches the first stroke. A crack runs up the plaster, and a piece as big as a door falls away.]
[Behind it the wall is covered with names. Skill names, hundreds, over and under each other. All in the same hand.]
[Below them, fifty tally marks, in fives.]
YOU:
1. "Who wrote these?"
   VOICE (after a long time): Go to sleep.
2. "This is my writing."
   VOICE (very quiet): I know. Go to sleep.
[The last thing in view is {skill_name}, white and new, in the same hand as all the others.]

**End of chapter 1.**
