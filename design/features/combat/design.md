# Third-person combat

**Status:** designed · **Updated:** 2026-12-25 · [GDD](../../GDD.md)

Moving and fighting should feel smooth and direct: the body answers at once, and every blow is seen to land. It serves "You are the maker": crafted skills must flow out of the basic attacks.

## Rules
1. Walk, run and sprint blend step for step; a foot on the ground does not slide.
2. A press during a blow starts the next one as soon as the blow allows it. After a short pause the combo starts again.
3. A blow lands when the weapon passes the target, not when the button is pressed.
4. The dodge breaks off an attack at any time, before the blow as well.
5. Lock-on turns the camera and the chest to one enemy; the legs still go where the player walks. When the enemy falls, the next one is taken.
6. The weapon in the hand belongs to the last skill used; the clothes belong to the first class. This matters from level 50 on.

## Classes

| | Swordsman | Mage |
|---|---|---|
| Combo | cut, cut, leaping finisher | bolt, bolt, big bolt |
| Holding the button | heavy blow, pushes back 2.5 m | repeats the combo |
| Dodge | roll | blink |
| Passive | a finisher that lands takes 0.5 s off every cooldown | standing still for 1.2 s gives the next skill 35% more damage |

## Numbers

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Walk, run, sprint | 1.4, 6, 8 | m/s | Sprint is used between fights, not in them |
| Basic damage | 0.4 | of a plain skill | Skills stay the main damage |
| Finisher, heavy, big bolt | 1.8, 2.5, 1.8 | times basic | Heavy is chosen, not only the combo |
| Dodge | 4.5 | m | Safe for 0.3 s |
| Lock-on reach | 16 | m | The right enemy is taken first |

The exact timing of each blow is at the top of `game/swordsman.gd` and `game/mage.gd`.

## Edge cases
- A tap is a cut, a hold of 0.18 s is the heavy blow. The arm waits at the end of the wind-up until this is clear.
- A blink never passes a wall.

## Open questions
- [ASSUMPTION] All values. Nobody has judged the feel by hand yet.
- Knight, Priest and Archer have no moves yet; the free clips contain shield moves but no bow.

## History
- 2026-12-25: Swordsman and Mage built.
