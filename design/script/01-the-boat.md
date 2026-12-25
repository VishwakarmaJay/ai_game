# 01 — The Boat

**Act 1 · Level 1 · Draft 1, 2026-12-25** · [Story](../STORY.md) · [Skill crafting](../features/skill-crafting/design.md)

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

ODA (quiet): You were on the steps of the oath house, on Oath Night. Waiting your turn.
ODA: Then the Hollow came out of the fog. That's all anyone saw.
ODA (blunt): The scribe's still there. You missed your oath. Best not miss it twice.

---

## 1C. The oath house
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

## 1D. The shore
*The shingle below the house. Night. Thick fog. The boat's ashes at the tideline.*

[The player cannot sleep. Oda is snoring. The other bed is empty. Player control returns on the shore.]
[A shape steps out of the fog. It has no face. There is a fresh burn on its forearm, half seen. It walks towards the player and does not stop.]
[Tutorial prompt: use {canon_skill}.]
[The first use lands. The Hollow staggers, and keeps walking.]
[The second use gutters out: a thin flicker, then nothing. The Hollow is close.]

MURMUR (urgent, close): Not like that. Give it to me.
[The Hollow's next step hangs in the air.]
[A reduced crafting screen opens: the forms of `first_class`, then one memory.]
MURMUR (quick): Pick a shape. The one your hands know.

[if first_class == swordsman] MURMUR (pleased): A sword. Quick hands. I like quick.
[if first_class == knight] MURMUR (dry): Shield first. Sensible. One of us should be.
[if first_class == mage] MURMUR (eager): Fire from a book. Let's take it out of the book.
[if first_class == priest] MURMUR (warm): A healer. Lovely. Heal us, then.
[if first_class == archer] MURMUR (relieved): From over there. Yes. Far is good. Far is very good.

MURMUR (quieter): Now what it's made of. That costs. Everything does. Give me something small you remember.

YOU (sets `first_price`, which also sets the element):
1. "The smell of the soup." [Fire]
   MURMUR (sorry): She'll make more.
2. "The sound of the bells." [Storm]
   MURMUR: Kareth has plenty of bells.
3. "The cold of the sea." [Frost]
   MURMUR: Nobody will miss that one.

[The memory goes. A small blank where it was.]
MURMUR (fast, frightened, almost laughing): Good. Lovely. Now you swing.

[Time returns. The player uses the new skill. The Hollow comes apart like fog in wind.]
[Something pale is left on the stones.]

MURMUR (breathless): We did that. You did that. It needs a name.
[Naming prompt. Sets `{skill_name}`.]
MURMUR (trying it out): {skill_name}.
MURMUR (warm): Good. Say it like you mean it. Names stay.

YOU:
1. "Who are you?"
   MURMUR (too quickly): Someone on your side. Ask me something easier.
2. "Will it come back?"
   MURMUR (unsure): I don't know. We'll be ready.

MURMUR (gentle): Go home. She'll have kept a plate for you.

[Inside, on the table: a plate under a cloth. Beside it, a second one.]

**End of scene.**
