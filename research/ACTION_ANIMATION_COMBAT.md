# Action, Animation, Combat and Enemy AI

Date: 2026-12-24. Target machine: [HARDWARE_AUDIT.md](HARDWARE_AUDIT.md). Assumes Godot 4.8 + GDScript as recommended in [ENGINE_COMPARISON.md](ENGINE_COMPARISON.md); section 9 covers Three.js.

> Nothing here was run in an engine: none is installed. The GDScript is a design sketch, not tested code. Repository findings come from reading source, not running it.

Evidence labels: **[S]** read in source code or a repository file, **[D]** official documentation or the engine's class reference, **[P]** primary developer material that was read, **[2]** secondary source or search excerpt, **[J]** my judgement. "Listed" means only that the talk's page was confirmed; its content was not watched.

## Bottom line

1. **Godot 4.8 covers most of the foundation natively**: capsule character body, blend trees and state machines, root motion, inverse kinematics (back since 4.6), ragdoll bones, navigation, shape queries and sword trails. Jolt is built in and is the default for new projects since 4.6. [D]
2. **Combat must be written.** No add-on inspected supplies a full melee system. Attack data, hit resolution, hitstop, poise, parry, input buffering and target lock are about ten small scripts. Own them.
3. **Add two add-ons at most at the start: LimboAI** (1.9.0 supports Godot 4.8) and optionally **Phantom Camera** (0.12.1.1, Godot 4.4+). Both MIT. Confidence: high for support status, medium for fit.
4. **Do not start with motion matching.** It needs a large, clean, licensable mocap set, and the main Godot plug-in's last tagged release is from March 2025. A blend space, short cross-fades and foot IK get most of the visible benefit. Confidence: medium-high.
5. **Gameplay time should decide hits, not the animation.** Use phase timers from data and fit the clip to them. Veloren, a shipped open-source action RPG, works this way. [S]
6. **Natural feel is mostly timing**: input buffering, cancel windows, 3 to 8 frames of hitstop, a snapped hit pose, layered sound. All are cheap on this laptop. Draw calls, shadows and skinned characters will limit it long before combat code does. [J]

## 1. Native, add-on or written

| Need | Godot 4.8 native | Add-on | Must be written |
|---|---|---|---|
| Capsule movement, slopes, floor snap | `CharacterBody3D.move_and_slide()` [D] | - | Acceleration curves, step-up, coyote time |
| Animation blending, states | `AnimationTree`: blend spaces, state machine, one-shot, per-bone filters [D] | - | Parameter driving, sync with gameplay state |
| Root motion | `get_root_motion_position()` and `_rotation()` [D] | - | Applying it to velocity |
| IK | `TwoBoneIK3D`, `FABRIK3D`, `CCDIK3D`, `JacobianIK3D`, `SplineIK3D`, `LookAtModifier3D` [D] | - | Foot targets, pelvis offset, foot locking |
| Secondary motion | `SpringBoneSimulator3D` (4.5) [D] | - | Tuning |
| Ragdoll | `PhysicalBoneSimulator3D` [D] | - | Blend in and out, get-up |
| Physics | Jolt module [D] | godot-jolt extension: maintenance mode, not needed [D] | - |
| Hit volumes | `Area3D`, `ShapeCast3D`, `intersect_shape`, `cast_motion` [D] | Health/HitBox/HurtBox components | Sweeps, one hit per target, resolution order |
| Weapon trails | `Trail3D` (new in 4.8) [D] | - | Material and on/off timing |
| Pathfinding, avoidance | `NavigationAgent3D`, navigation regions; asynchronous map updates on by default [D] | - | Combat positioning |
| Behaviour trees | none | **LimboAI**, Beehave | Tasks and conditions |
| Cameras | `SpringArm3D`, `Camera3D` | Phantom Camera | Lock-on framing, shake |
| Motion matching | none | godot-motion-matching | Data set |
| Inertialised transitions | not found in the class files checked | - | Custom `SkeletonModifier3D`, only if needed |

## 2. Movement

### Structure

Use two layers. Mixing them is the usual cause of unmanageable state machines.

- **Gameplay state machine (authoritative).** One node, one active state, runs in `_physics_process`, owns velocity and permissions.
- **AnimationTree (presentation).** Receives state name, speed, direction and lean. It never decides whether an attack hits or a dodge is allowed.

First and third person share the controller; only camera, facing rule and visible mesh differ. First person: body yaw follows the camera, arms are a separate rig. Third person: body turns toward movement, or toward the target when locked on.

### State list

| Group | States | Notes |
|---|---|---|
| Grounded | Idle, Move (walk/run blend), Sprint, Crouch, Stop/Pivot | One blend space covers walk to run; Pivot is optional polish |
| Air | Jump, Fall, Land (soft/hard) | Hard landing above a fall-speed threshold |
| Traversal | StepUp, Vault, Mantle, Climb, Swim (surface/under) | Entered by geometry probes |
| Combat | Attack, ChargeAttack, Aim, Cast, Block, Parry, Dodge | Each uses the phase model in section 4 |
| Reaction | Flinch, Stagger, Knockdown, GetUp, ParryRecoil, Grabbed, Dead | Can interrupt anything unless hyper-armour is active |
| Upper-body overlay | Equip, Reload, UseItem | A separate layer, so the legs keep moving |

Transition priority, high to low: Dead, Reaction, Dodge/Parry, Attack, Traversal, Locomotion.

### Root motion or in-place

| | In-place (code moves the capsule) | Root motion (clip moves the capsule) |
|---|---|---|
| Response | Immediate, tunable | Bound to the clip |
| Foot contact | Slides unless speed matches | Correct by construction |
| Use for | Walk, run, air, dodge distance | Heavy attacks, finishers, vault, mantle, get-up |

**Recommendation: hybrid.** Code-driven locomotion; clip-driven or curve-driven displacement for committed moves. Evidence:

- Godot's TPS demo converts root motion to velocity (`orientation.origin / delta`), then calls `move_and_slide()`, so collision still applies. [S]
- GDQuest's controller is the opposite: code-driven at 8 m/s, with an attack impulse of 10. [S]
- Holden's article treats simulation and character as two objects. Correct the visual toward the capsule gradually, capping correction at a fraction of current velocity (0.5 in the article), so it happens while the character is moving. [P]
- The same article gives mocap speeds of about 4 m/s running forward, 3 sideways, 2 backward; walking 1.75, 1.5 and 1.25. [P] Game speeds well above this will slide unless playback is scaled.

### Starting values

| Parameter | Start | Basis |
|---|---|---|
| Walk / run / sprint | 1.8 / 4.5 / 6.5 m/s | [J]. Ecctrl defaults 2 walk, 5 run [S]; GDQuest 8 [S] |
| Time to full speed / to stop | 0.10-0.20 s / 0.08-0.15 s | [J] |
| Turn smoothing (exponential rate) | 10-12 per s | TPS demo 10, GDQuest 12 [S] |
| Air control | 0.3 of ground acceleration | expressobits default 0.3 [S] |
| Coyote time | 0.10 s | Celeste `JumpGraceTime` 0.1 [S]; TPS demo's minimum airborne time is also 0.1 [S] |
| Jump buffer | 0.10-0.15 s | [J] |
| Variable jump hold | 0.20 s | Celeste `VarJumpTime` 0.2 [S] |
| Floor max angle | 45 degrees | Godot default [D] |
| Floor snap | 0.1 m; try 0.2-0.3 on stairs | Default [D]; range [J] |
| Step height | 0.3-0.4 m | [J] |
| Gravity multiplier | 1.5-3 x real | GDQuest uses -30 m/s² [S]; expressobits multiplier 3.0 [S] |

Derive jumps from design values: `gravity = 2h / t²`, `jump_speed = 2h / t`, where `h` is apex height and `t` is time to apex. Use higher gravity when falling.

### Specific mechanics

- **Ground detection.** Use `is_on_floor()` plus one downward `ShapeCast3D` for surface normal, material and coyote logic. A single ray flickers on edges.
- **Slopes.** `floor_constant_speed` is off by default [D]; turn it on for equal uphill and downhill speed. Slide above the maximum angle.
- **Steps.** Not a property in the class reference. Sweep forward at step height, then down, and accept if the surface is walkable. Hide the jump by smoothing the visual mesh, not the capsule.
- **Air control.** Steer toward the wish direction, but do not remove momentum gained on the ground.
- **Mantle and vault.** Three probes: chest-height forward (wall), forward-and-down from above (ledge), capsule overlap at the destination (space). Accept 0.5-1.2 m as vault and 1.2-2.2 m as mantle [J]. Move the capsule along the clip with the hands pinned by IK.
- **Climb.** Ray to the wall, align to its normal, move in the wall plane, stop when the next probe fails. Authored climb volumes are far cheaper than climb-anything.
- **Swim.** Track submerged fraction: above about 0.6 enter Swim, below 0.4 leave. The gap prevents flicker. Replace gravity with drag plus buoyancy. [J]
- **Foot IK.** Cast one ray per foot from the *animated* foot position, lower the pelvis by the larger downward offset, then solve each leg with `TwoBoneIK3D` and tilt the foot to the normal. It needs a pole target [D]. Fade out in air, during dodges and at speed. Skeleton modifiers run after the animation mixer [D], which is the order needed.
- **Foot locking.** Pin the toe during marked contact and release beyond a radius. Holden warns that a little sliding often looks better than a bad pose. [P] Add it last.

## 3. What makes animation look professional

| Quality | Technique | Evidence |
|---|---|---|
| Natural transitions | Short blends. A commentator on God of War's guard entry estimates 3-5 frames, with blending instead of dedicated transition clips | [2] [Game Developer](https://gamedeveloper.com/production/creating-fluid-combat-animations-for-the-new-i-god-of-war-i-) |
| Cheap transitions | Inertialisation: evaluate only the new pose and decay the offset. Gears of War 4 replaced blended transitions with it | [2] summary; [talk listed](https://www.gdcvault.com/play/1025165/) |
| Smooth locomotion | Speed-matched blend space, synchronised foot phase; later, motion matching | [Clavet talk listed](https://www.gdcvault.com/play/1022985/) |
| Few clips, much life | Procedural layering over key poses: lean, bob, springs | [Rosen talk listed](https://www.gdcvault.com/play/1020583/) |
| Responsive attacks | Buffer plus cancel table | [P] [Williams](https://www.gamedeveloper.com/game-platforms/combat-canceled-i-god-of-war-i-action-game-design) |
| Weight | Large arcs, strong follow-through, slower recovery than wind-up | [P] [Wohlwend, Naughty Dog](https://blog.playstation.com/2022/10/04/game-developers-explain-what-makes-god-of-war-2018s-combat-tick/) |
| Weapon contact | Snap the victim to the hit pose and hold both characters on that frame briefly | [P] same article |
| Impact sound | Low-end slam followed by a high slash | [P] same article |
| Camera feedback | God of War *reduces* shake to keep targets readable. Shake is a budget, not a default | [P] same article |
| Shake maths | Store "trauma" 0-1, decay it, shake by trauma² using noise | [2]; [Eiserloh talk listed](https://www.gdcvault.com/play/1023146/) |

**Williams' cancel model** [P], from a former God of War combat designer:

- Buffered inputs are stored and fire when the window opens; a later input should overwrite an earlier one.
- Worked example, 60 frames with hits on 15-20: the next attack is *buffered* in frames 0-21 and *instant* in 21-60; block is instant throughout.
- God of War allows evade, block, jump and magic before the hit; walking and weapon swap only after it.
- High-damage specials wait until after the hit, to prevent lock-down loops.
- Kratos had roughly 4,000 cancel branches in God of War II. Use tags, not hand-wired links.

**Sakurai's hitstop rules** [2], from a [fan translation](https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/) of the Smash Bros. director's column:

- Attacker and victim freeze for the same time. It scales with damage, has a per-attack modifier and a hard cap.
- Projectiles get less. Free-for-all games need shorter stops because a third player can act.
- Vibrate the *visual*, never the hurtbox: sideways on the ground, vertical in air, decaying over the freeze.

## 4. Combat design

### Attack data model

One `AttackData` resource per attack. Seconds, not frames, so it survives a change of tick rate.

```gdscript
class_name AttackData extends Resource
@export var id: StringName
@export var clip: StringName               # playback scaled to fit the phases
# Phases
@export var windup := 0.20                 # no hit, turning allowed
@export var active := 0.10                 # hit volume live
@export var recovery := 0.25               # punishable
# Player control
@export var buffer_from := 0.10            # when follow-up input starts being stored
@export var cancels: Dictionary = {}       # {&"dodge": Vector2(0, 0.55), &"light": Vector2(0.30, 0.55)}
@export var turn_rate_windup := 360.0      # degrees/s
@export var turn_rate_active := 0.0
@export var move_curve: Curve              # forward displacement against normalised time
# Effect
@export var damage := 10.0
@export var damage_type: StringName = &"slash"
@export var poise_damage := 10.0
@export var hitstop := 0.06
@export var knockback := Vector2(2.0, 0.0) # forward, up
@export var stamina_cost := 12.0
@export var attack_weight := 3             # cost against the attack capacity in section 5
@export_flags("blockable", "parryable", "dodgeable") var defence_flags := 7
@export var hyper_armour := Vector2.ZERO   # time range
@export var status: Array[Resource] = []
@export var next: Dictionary = {}          # {&"light": &"slash_2", &"heavy": &"finisher_1"}
@export var hit_shapes: Array[Resource] = [] # shape, bone, time range
```

The closest shipped equivalent is Veloren's `Strike`: `buildup_duration`, `swing_duration`, `hit_timing` (a fraction of the swing), `recover_duration`, plus separate movement and turning modifiers per phase. An `exhausted` flag guarantees one hit event per strike, and pressing attack during the swing skips recovery into the next strike. [S] Veloren is GPL-3.0: learn from it, do not copy code or data into a closed game.

OpenMW shows the alternative: hits triggered by text keys such as `slash hit` inside animations. [S] That suits heavy mod support but couples balance to clips. Prefer data timers.

### Starting timings

Measured from Veloren's sword files (64 combo strikes in 81 ability files) [S]:

| Phase | Min | Median | Max |
|---|---|---|---|
| Buildup | 0.05 s | 0.20 s | 0.50 s |
| Swing | 0.05 s | 0.10 s | 0.20 s |
| Recover | 0.05 s | 0.20 s | 0.70 s |

Suggested starting point by weapon [J], for a 60 Hz tick:

| Weapon | Wind-up | Active | Recovery | Reach | Poise damage | Character |
|---|---|---|---|---|---|---|
| Unarmed | 0.08-0.15 | 0.05-0.08 | 0.10-0.20 | 1.2 m | 5 | Fast, best cancels |
| Sword | 0.15-0.25 | 0.08-0.12 | 0.20-0.35 | 2.0 m | 10 | Baseline |
| Dual-wield | 0.10-0.18 | 0.05-0.08 each hand | 0.15-0.25 | 1.6 m | 5 per hit | Two hit shapes, two events |
| Spear | 0.20-0.35 | 0.06-0.10 | 0.30-0.50 | 3.0 m | 8 | Narrow capsule, weak when close |
| Heavy | 0.40-0.70 | 0.10-0.15 | 0.45-0.80 | 2.3 m | 30 | Hyper-armour from mid wind-up |
| Bow | 0.40-0.80 draw | release | 0.15-0.30 | 40-60 m/s arrow | 8 | Partial draw scales damage |
| Magic | 0.40-1.0 cast | release or area | 0.20-0.50 | varies | varies | Resource cost, interruptible |

Enemy wind-ups should be longer than the player's: 0.5-0.9 s for anything that must be parried or dodged on reaction [J].

### Defence and feel

| Parameter | Start | Basis |
|---|---|---|
| Light / heavy hitstop | 0.05-0.07 s / 0.10-0.13 s, cap 0.17 s | [J]. Community data gives a 15% Smash hit 8-15 frames depending on the game [2] |
| Hit-pose blend | 0-1 frame in, 0.1-0.2 s out | [J], consistent with the God of War account |
| Dodge total | 0.50-0.55 s | Veloren roll: 0.05 + 0.36 + 0.125 s [S] |
| Invulnerability | 0.20-0.35 s from about 0.05 s | [J] |
| Parry window | 0.15-0.25 s | Veloren's basic sword guard parries during its 0.25 s buildup [S] |
| Block arc | 60 degrees either side | Veloren `max_angle: 60` [S] |
| Input buffer | 0.15-0.25 s, last input wins | [J]; overwrite rule from Williams [P] |
| Stagger tiers | 0.2 / 0.35 / 0.75 / 1.5 s | Veloren's own timer values; each poise state sets two stage durations of this length [S] |
| Poise immunity after a break | 1.0 s | Veloren `POISE_BUFFER_TIME` [S] |

- **Combos** are a graph through `next`, not a counter. Reset 0.3-0.5 s after recovery.
- **Hitstop:** freeze the two actors, not the world. Pause their gameplay timers and drive their `AnimationTree` with a zero step. Avoid `Engine.time_scale = 0`: Godot advises staying above 0, it affects every timer, and it does not slow audio. [D]
- **Stagger** uses poise separate from health. Poise breaking triggers a tier, refills poise and grants short immunity, so nobody is stun-locked.
- **Parry** is a blocked hit inside the early window: no damage, attacker enters ParryRecoil, large poise damage to the attacker.
- **Block** costs stamina in proportion to damage. At zero, guard break.
- **Target lock:** score candidates by screen-centre angle first, distance second, line of sight required. Break on death, distance (+20% hysteresis) or 1-2 s without sight. Frame the midpoint, not the enemy.
- **Aim assist for melee:** in wind-up only, turn up to 30-45 degrees and slide up to 1 m toward the best target. This makes attacks connect without looking like a cheat.
- **Weapon switching:** swap the `WeaponData` (move set, sockets, grip IK target, idle overlay) at a marked moment in the equip clip. Allow it after a hit, not before, as God of War does [P].

### Hit detection

1. Each weapon defines 2-4 sample points or one capsule along the blade.
2. Each physics tick of the active phase, **sweep from the previous to the current transform** (`cast_motion`, or shape queries at sub-steps). A tip moving at 25 m/s travels 0.42 m per tick at 60 Hz, so an overlap test at the end position alone misses thin targets.
3. Query only the hurtbox layer. Hurtboxes are capsules on bones: 1 for minor enemies, 3-6 for elites, up to 10 for bosses.
4. Keep `already_hit` per attack instance. For multi-hit moves, clear it per hit window.
5. Test against walls, so a sword does not hit through a door.
6. Sample the pose *after* animation. Set the tree to physics callback mode so the bones match the tick.

Arrows: sweep a ray or thin capsule each tick from old to new position. Hitscan: one ray. Beams and areas: overlap on an interval, not every tick.

### Hit-resolution order

Collect all contacts in the tick, then resolve once in a fixed order. This stops node order from deciding trades.

1. **Validate**: attacker alive and in active phase, target not already hit, faction allows it.
2. **Invulnerability**: dodge frames, scripted. Emit "dodged" and stop.
3. **Parry**: flag allows it, inside the window, attacker inside the arc. Apply recoil and stop.
4. **Block**: inside the arc. Reduce damage, spend stamina, check guard break.
5. **Damage**: `base x move x charge x location x backstab x critical`, then armour, then resistance by type, then a minimum of 1.
6. **Poise**: skip if hyper-armoured, otherwise subtract and choose a tier.
7. **Status build-up**: add to a meter; trigger at the threshold.
8. **Health and death**: death overrides stagger.
9. **Reaction**: direction from the hit normal, tier from step 6, then knockback.
10. **Feedback**: hitstop for both, sound by weapon and surface, particles, trail, camera, damage number, controller rumble.

Veloren follows the same broad shape: dodge test, precision multiplier, block or parry, damage reduction, then poise and other effects. [S] Armour as `armour / (armour + K)` gives diminishing returns; Veloren uses this form with K = 60 for poise reduction [S].

**Status effects:** data with id, duration, tick interval, stack rule (refresh, add, replace), modifiers and a visual. Use one manager per actor with one timer loop. Do not create a node per effect.

## 5. Enemy AI

### Which technique

| Technique | Use when | Cost to author | Verdict |
|---|---|---|---|
| FSM | Up to 8 states, simple enemies | Low | Start here |
| Behaviour tree | Many conditional behaviours, reuse | Medium | Use for standard and elite enemies |
| Utility scoring | Choosing among attacks or positions | Medium | Use *inside* one tree node |
| GOAP | Many actions with emergent sequences | High | Skip for a solo project |

**Recommended hybrid:** hierarchical FSM for modes (Idle, Suspicious, Search, Combat, Staggered, Dead); a behaviour tree inside Combat; utility scores to pick the attack. LimboAI supplies the first two in one package.

- F.E.A.R.'s character FSM has three states (Goto, Animate, UseSmartObject) with a planner choosing sequences. [P] [Orkin](https://pages.cs.wisc.edu/~dyer/cs540/handouts/gdc2006_orkin_jeff_fear.pdf)
- The Last of Us used prioritised skills, each asked every frame whether it wants to run. [P] [McIntosh](http://www.gameaipro.com/GameAIPro2/GameAIPro2_Chapter34_Human_Enemy_AI_in_The_Last_of_Us.pdf) Simple structures shipped the best-known enemies.

**Attack score** = range fit x angle fit x cooldown ready x variety penalty (recently used x 0.3) x phase weight. Pick randomly among scores within 80% of the best. [J]

### Perception

From The Last of Us [P]:

- View angle is **inversely proportional to distance**: wide when near, narrow when far.
- Awareness is a timer that fills when seen and drains when not, about 1-2 s for a typical NPC. It is much shorter in combat and much longer before first contact.
- One visibility ray to one point worked better than many joint rays: chest in stealth, top of the head in combat. Players could then predict cover.
- NPCs share a last-known position with a time stamp instead of reading the player's true position.
- One deliberate cheat: if the player moved more than 5 m from the believed position, an NPC was sent at once. The combat cycle fell from about 2 minutes to about 30 seconds.

Add hearing as events with a radius (footstep, weapon, impact), not continuous checks.

### Groups

Use a **coordinator with two budgets**, from Kingdoms of Amalur: Reckoning [P] ([Dawe](http://www.gameaipro.com/GameAIPro/GameAIPro_Chapter28_Beyond_the_Kung-Fu_Circle_A_Flexible_System_for_Managing_NPC_Attacks.pdf)):

- Eight slots around the player. **Grid capacity** limits who may be close; **attack capacity** limits simultaneous attacks.
- The chapter's worked example: grid capacity 12, soldier 4, troll 8; attack capacity 10, troll charge 6, club 4, lunge 5, swing 3.
- An outer ring for those waiting, an inner ring for those allowed in. Waiting creatures still move toward free angles, which produces flanking.
- A slot is given back right after attacking; an attack in progress locks its slot.
- **Difficulty raises the two capacities without changing any enemy.** This is the cleanest difficulty control found.

### Bosses

Phases by health threshold, each with its own weighted attack table and pacing. Rules [J]: every attack has a distinct silhouette in wind-up; each long combo ends in an opening of at least 1 s; no attack chains into itself more than twice; phase change is invulnerable, short and clears projectiles; tracking stops before the active phase.

### Dynamic difficulty

- Left 4 Dead's Director estimates each survivor's "emotional intensity" and cycles Build Up, Sustain Peak (3-5 s), Peak Fade and Relax (30-45 s, or until the team moves on). [P] [Booth](https://cdn.fastly.steamstatic.com/apps/valve/2009/ai_systems_of_l4d_mike_booth.pdf)
- For melee, change attack capacity, delay between attacks and healing drops. Do **not** silently change parry windows or enemy health, because players learn those. [J]
- Prefer explicit assist options to hidden adjustment.

### Navigation

Repath on a timer (0.2-0.5 s) or when the target moves over 1 m, with random offsets per enemy. Use `NavigationAgent3D` avoidance only for nearby groups. Within about 3 m of the target, leave the path and steer directly to the assigned slot. OpenMW refreshes combat line of sight only every 0.5 s [S].

## 6. Per-frame cost on this laptop

No measurements exist; these are planning budgets [J] for 60 fps (16.7 ms) on a Ryzen 7 6800H and RTX 3050 4 GB.

| Item | Budget | How to stay inside |
|---|---|---|
| Gameplay and AI scripts | 2 ms CPU | Think at 5-10 Hz, staggered. Movement and hit tests every tick |
| Physics | 2 ms CPU | Capsules, not mesh colliders; strict layers; sleep props |
| Animation and IK | 2 ms CPU | IK only within 15 m; lower update rate when far; 40-60 bones for minor enemies |
| Hit queries | Under 0.2 ms | A few live attacks; sweeps only in active phase |
| Pathfinding | Under 1 ms | Cap paths per frame and queue the rest |
| Rendering | GPU-bound | The real limit: skinned meshes repeat in shadow passes |

- Plan for **8-12 active enemies**, 20-30 simplified ones at distance. Profile before raising this.
- Godot's `AnimationTree` and skeletons are engine C++. GDScript loops over bones or many enemies are the risk. The laptop has **no compiler**, so prefer add-ons that ship binaries.
- Hit effects: pool particles, cap decals at 32-64, and warm up shaders before the first fight.
- Keep physics at 60 Hz with interpolation on (it is off by default [D]). 120 Hz roughly doubles physics cost.
- Laptop on battery: the GPU cap was 30 W against 85 W. Test both.
- The Last of Us cast up to 160 cover rays per frame and capped post pathfinds at 20. [P] A small game needs a fraction of that.

## 7. Open-source review: Godot

Stars and dates from the GitHub API or release feeds, 2026-12-24.

| Project | Licence | Activity | Engine support | Finding |
|---|---|---|---|---|
| [LimboAI](https://github.com/limbonaut/limboai) | MIT; demo art CC-BY 4.0 | 3,219 stars; 1.9.0 on 2026-12-12 | **1.9.x: Godot 4.8+**; 1.8.x: 4.6-4.7 [S] | Behaviour trees plus hierarchical states in C++, editor and visual debugger, tasks for animation, cooldown, probability. **Recommended.** The version is tied to the engine version |
| [Beehave](https://github.com/bitbrain/beehave) | MIT | 3,356 stars; 2.9.3 on 2026-08-18 | README maps Godot 4.5+ to Beehave **2.10+**, which is not released [S] | Pure GDScript, readable, `tick_rate` setting. Good fallback; test on 4.8 first |
| [Godot State Charts](https://github.com/derkork/godot-statecharts) | MIT | 1,641 stars; 0.22.5 on 2026-06-26 | Godot 4; exact minimum not verified | Optional alternative to a hand-written FSM |
| [Phantom Camera](https://github.com/ramokz/phantom-camera) | MIT | 3,740 stars; 0.12.1.1 on 2026-12-03 | 4.4+ [S] | Cinemachine-like priorities, follow and look-at. Useful for lock-on and cutscenes |
| [godot-jolt](https://github.com/godot-jolt/godot-jolt) | MIT | 0.16.0 on 2026-02-18 | Superseded | Docs call it maintenance mode. **Use the built-in module** |
| [godot-motion-matching](https://github.com/GuilhermeGSousa/godot-motion-matching) | MIT | 274 stars; commit 2026-11-10; **last tagged release 0.2.1, 2025-03-13** | Minimum 4.4 [S]; 4.8 not verified | An `AnimationTree` node with a KD-tree search. Defaults: 2 queries/s, 0.1 s half-life. One function reads the query object before its null check. Experimental |
| [mrqasuka/godot-motion-matching](https://github.com/mrqasuka/godot-motion-matching) | MIT code | 30 stars; 2026-12-14 | Godot 4.8 | Ports Unreal's Game Animation Sample, including traversal. Content is exported from your own Unreal 5.8 install. **Check Epic's content licence before any use outside Unreal.** Impractical here: needs Unreal |
| [TPS demo](https://github.com/godotengine/tps-demo) | Code MIT-style; assets CC-BY 3.0 | 2026-08-31 | Project features list 4.7 | Best official root-motion reference |
| [GDQuest third-person controller](https://github.com/gdquest-demos/godot-4-3d-third-person-controller) | Code MIT; **art CC-BY-NC-SA** | 1,062 stars; 2026-08-15 | Godot 4 | Clean movement. Melee is a single area; no combo or poise. Replace the art |
| [expressobits character-controller](https://github.com/expressobits/character-controller) | MIT | 441 stars; 2026-03-04 | Godot 4 | Movement as ability nodes: walk, sprint, crouch, jump, swim, climb-step. Good pattern |
| [Advanced Movement System](https://github.com/ywmaa/Advanced-Movement-System-Godot) | MIT | 632 stars; last push 2024-10-03 | Older 4.x | Stale; reference only |
| [Health/HitBox/HurtBox](https://github.com/cluttered-code/godot-health-hitbox-hurtbox) | MIT | 178 stars; 5.0.4 on 2026-07-21 | Godot 4; minimum not verified | Health and damage components. Lacks the ordering in section 4 |
| [godot-goap](https://github.com/viniciusgerevini/godot-goap) | MIT | 309 stars; 2024-08-20 | Older 4.x | A teaching example |
| Souls-like controllers (catprisbrey) | MIT | 125 and 49 stars; 2023 | 3.5, "outdated" 4 port | Not a base to build on |

**Gap:** no maintained, well-tested, permissively licensed Godot 4.8 melee framework was found. Cogito (first-person immersive-sim template) has moved to Codeberg and was inspected in [OPEN_SOURCE_GAME_RESEARCH.md](OPEN_SOURCE_GAME_RESEARCH.md); it includes one non-commercial sound. That report also covers Cat's souls-like template, which is useful for study.

## 8. Useful code from other engines

| Source | Learn | Licence note |
|---|---|---|
| [Veloren](https://github.com/veloren/veloren) (Rust) | Phase data, poise, roll immunities by attack type, input queue, awareness decay. Best open combat reference found | GPL-3.0 |
| [OpenMW](https://github.com/OpenMW/openmw) (C++) | Text-key hits, wind-up strength, block arc, combat AI with flee states | GPL-3.0 |
| [Celeste Player.cs](https://github.com/NoelFB/Celeste) | Published movement constants from a commercial game | MIT for the code only |
| [orangeduck/Motion-Matching](https://github.com/orangeduck/Motion-Matching) | Compact motion matching, inertialisation, foot locking | Code MIT; **data set CC BY-NC-ND**, not for commercial use |
| [crashkonijn/GOAP](https://github.com/crashkonijn/GOAP) (Unity) | Multi-threaded GOAP | Apache-2.0 |
| [Recast/Detour](https://github.com/recastnavigation/recastnavigation) | Standard navmesh toolset | Zlib |

### Motion matching: when to reconsider

Only when all are true: a licensed locomotion set with starts, stops, pivots and strafes; the basic combat loop is already fun; a profile shows spare CPU. Free research mocap is often non-commercial, so check the licence before any retargeting work.

## 9. Three.js and the web

| Layer | Choice | State |
|---|---|---|
| Physics and character | Rapier | The `rapier.js` repository is **archived; bindings moved** into [dimforge/rapier](https://github.com/dimforge/rapier) (`typescript/`). Apache-2.0 |
| Controller | [Ecctrl](https://github.com/pmndrs/ecctrl) 2.0.2 (2026-09-06) | MIT. Requires React Three Fiber 9.4+, three 0.184+, `@react-three/rapier` 2.2+ [S]. Floating capsule |
| Controller without physics | [BVHEcctrl](https://github.com/pmndrs/BVHEcctrl), [three-mesh-bvh](https://github.com/gkjohnson/three-mesh-bvh) | MIT; the first was last pushed in August 2025 |
| Navmesh | [navcat](https://github.com/isaac-mason/navcat) (JavaScript) or [recast-navigation-js](https://github.com/isaac-mason/recast-navigation-js) (WebAssembly) | MIT, both active |
| AI | [Yuka](https://github.com/Mugen87/yuka) | MIT. Steering, goals, fuzzy logic, vision and memory. **Newest commit on master is 2023-01-16** although the API reports later activity; last tagged release 2021. Treat as finished, not maintained |
| Animation | three.js `AnimationMixer` | Cross-fades and additive clips. No blend-tree editor or state machine: you write it |

The combat design above transfers unchanged; it is engine-neutral data plus an ordered resolver. Expect clearly more work than in Godot for animation graphs, IK and tooling.

## 10. Build order

1. Grey-box controller: capsule, camera, buffer, coyote time. Tune until movement alone feels good.
2. One sword attack: data resource, sweep, resolver, training dummy, hitstop, sound. **Do not add a second attack until this one feels good.**
3. Three-hit combo, dodge with invulnerability, cancel table.
4. One enemy: FSM, telegraph, stagger, death.
5. Block, parry, poise, target lock.
6. Coordinator and three enemies at once; LimboAI for the second enemy type.
7. Foot IK, lean, hit-direction variants, surface sounds.
8. Second weapon. If this needs new code rather than new data, fix the data model.
9. Ranged and magic, then a boss.

**Debug tools from step 2:** draw live hit volumes and hurtboxes, show state and phase as text, step frame by frame, log each resolver decision. These save more time than any add-on.

**Automated tests:** the resolver is plain data in, data out. Cover parry against block, dodge edges, simultaneous trades, one hit per swing, and equal results at 30 and 60 fps rendering.

## Limitations

- No engine test, no profiling. Section 6 is judgement throughout.
- GDC Vault recordings were not watched. They are marked "listed" and only their titles and pages were confirmed.
- DOOM (2016)'s attack-token system is often cited, but no source checked confirmed it, so it is not used as evidence.
- Veloren's timings suit its own latency and camera. Treat them as a sanity range.
- Vendor-side numbers for commercial games (exact hitstop, parry frames) were not available from primary sources.

## Sources

Engine: [Inverse kinematics in 4.6](https://godotengine.org/article/inverse-kinematics-returns-to-godot-4-6/) · [Using Jolt](https://github.com/godotengine/godot-docs/blob/4.8/tutorials/physics/using_jolt_physics.rst) · [4.8 class reference](https://github.com/godotengine/godot/tree/4.8/doc/classes) · [4.8 changelog](https://github.com/godotengine/godot/blob/4.8/CHANGELOG.md)

Read in full or in relevant part: [Holden, Code vs Data Driven Displacement](https://theorangeduck.com/page/code-vs-data-driven-displacement) · [Dawe, Beyond the Kung-Fu Circle](http://www.gameaipro.com/GameAIPro/GameAIPro_Chapter28_Beyond_the_Kung-Fu_Circle_A_Flexible_System_for_Managing_NPC_Attacks.pdf) · [McIntosh, The Last of Us AI](http://www.gameaipro.com/GameAIPro2/GameAIPro2_Chapter34_Human_Enemy_AI_in_The_Last_of_Us.pdf) · [Booth, Left 4 Dead AI](https://cdn.fastly.steamstatic.com/apps/valve/2009/ai_systems_of_l4d_mike_booth.pdf) · [Orkin, F.E.A.R.](https://pages.cs.wisc.edu/~dyer/cs540/handouts/gdc2006_orkin_jeff_fear.pdf) · [Williams, Combat Canceled](https://www.gamedeveloper.com/game-platforms/combat-canceled-i-god-of-war-i-action-game-design) · [Developers on God of War](https://blog.playstation.com/2022/10/04/game-developers-explain-what-makes-god-of-war-2018s-combat-tick/) · [Sakurai on hitstop, fan translation](https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/) · [SmashWiki, Hitlag (community data)](https://www.ssbwiki.com/Hitlag)

Worth watching, not reviewed: [Evolving Combat in God of War](https://www.gdcvault.com/play/1026423/) · [Embracing Push Forward Combat in DOOM](https://www.gdcvault.com/play/1024940/) · [Building a Better Jump](https://www.gdcvault.com/play/1023559/) · [50 Camera Mistakes](https://www.gdcvault.com/play/1020460/)

Source files inspected: Veloren `combo_melee2.rs`, `basic_block.rs`, `poise.rs`, `combat.rs`, `ability.rs` and sword abilities; OpenMW `character.cpp`, `combat.cpp`, `aicombat.cpp`; motion-matching `mm_animation_node.cpp`, `mm_animation_library.cpp`; TPS demo and GDQuest `player.gd`; expressobits controller; Celeste `Player.cs`; Ecctrl `Ecctrl.tsx`.
