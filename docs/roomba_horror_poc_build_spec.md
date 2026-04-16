# Roomba Horror PoC Build Spec

## 1. Purpose

This document defines the first playable proof of concept for the Roomba horror game.

The purpose of the PoC is **not** to build the full game. It is to validate whether a tiny-machine perspective, uncertain scan-based perception, and an indifferent large presence can create tension in a minimal playable setup.

This document is intended to be handed to Codex and used as the implementation baseline in VS Code.

---

## 2. PoC Goal

Build a playable Godot 4 prototype with:

- Roomba-like movement
- One dark test room
- Scan-based perception
- Simple classification with confidence percentage
- One large moving presence
- Minimal UI feedback
- Fast restart loop

### Validation Question

Can a player feel uncertainty and tension within 2 minutes while controlling a small robot that never sees the world clearly?

---

## 3. Design Intent

### Player fantasy

> I am a small blind machine inferring reality from incomplete data.

### Horror fantasy

> Something much larger exists in the same space, but it barely acknowledges me.

### Tone

- Minimal
- Uncertain
- Mechanical
- Quiet
- Uneasy

### Important

The large presence should **not** behave like a traditional monster that actively hunts the player in the PoC.
It should feel indifferent, large-scale, and dangerous by proximity rather than by intent.

---

## 4. Scope

### Included in PoC

- Player movement
- Low camera angle
- Basic collisions
- One test room
- Scan pulse input
- Simple scan detection using raycasts or equivalent
- Classification labels with confidence %
- One moving presence
- Contact fail state
- Minimal overlay UI
- Placeholder audio hooks

### Explicitly excluded from PoC

- Cleaning loop
- Story or lore
- Full house map
- Persistent low-resolution map
- Advanced enemy AI
- Inventory
- Save/load
- Menus beyond basic restart if needed
- Visual polish beyond what is needed for readability

---

## 5. Success Criteria

The PoC is considered successful if:

1. The Roomba movement already feels distinct from a normal character controller.
2. Scan results are understandable but unreliable.
3. The moving presence creates tension without needing explicit chase behavior.
4. The player hesitates or doubts what they are seeing.
5. The entire loop is testable in under 2 minutes.

The PoC is **not** considered successful because:

- the codebase is elegant
- the model looks polished
- the scan effect is technically sophisticated

Emotion and readability matter more than technical sophistication at this stage.

---

## 6. Core Experience Loop

### PoC loop

1. Move through dark room
2. Trigger scan pulse
3. Receive uncertain classification feedback
4. Notice a larger moving presence
5. Re-scan and doubt the result
6. Avoid contact or get caught
7. Restart quickly

This loop is enough for the first validation.

---

## 7. High-Level Technical Approach

### Engine

- Godot 4
- GDScript only for PoC speed

### Reasoning

GDScript is the fastest option for iteration and testing in a small prototype. There is no need to optimize architecture or performance beyond basic cleanliness.

### Coding approach

- Small scene tree
- Simple scripts with clear responsibilities
- Minimal abstraction
- Test each system independently before integrating

---

## 8. Folder Structure

Use this exact baseline structure:

```text
project/
  scenes/
    main/
      poc_main.tscn
    player/
      roomba_player.tscn
    environment/
      test_room.tscn
    actors/
      presence.tscn
    ui/
      scan_overlay.tscn
  scripts/
    player/
      roomba_controller.gd
    systems/
      scan_system.gd
      classifier.gd
      noise_model.gd
    actors/
      presence_controller.gd
    ui/
      scan_overlay.gd
    main/
      poc_main.gd
  assets/
    audio/
    meshes/
    materials/
  docs/
    poc_build_spec.md
    codex_tasks.md
    feel_notes.md
```

---

## 9. Scene Tree

### Main scene

```text
PocMain (Node3D)
├── TestRoom
├── Player
├── Presence
├── Systems (Node)
│   ├── ScanSystem
│   ├── Classifier
│   └── NoiseModel
├── UI (CanvasLayer)
│   └── ScanOverlay
├── Audio (Node)
│   ├── ScanPulsePlayer
│   ├── PlayerHumPlayer
│   └── PresenceRumblePlayer
└── WorldEnvironment
```

### Player scene

```text
RoombaPlayer (CharacterBody3D)
├── CollisionShape3D
├── MeshInstance3D
├── CameraPivot (Node3D)
│   └── Camera3D
├── ScanOrigin (Node3D)
└── AudioAnchor (Node3D)
```

### Presence scene

```text
Presence (CharacterBody3D)
├── CollisionShape3D
├── MeshInstance3D
└── DirectionTimer
```

### UI scene

```text
ScanOverlay (Control)
├── MarginContainer
│   └── Label
```

---

## 10. Input Map

Define the following input actions in the Godot project settings:

| Action | Key |
|---|---|
| move_forward | W |
| move_back | S |
| turn_left | A |
| turn_right | D |
| scan | Space |
| restart | R |

Optional later:

| Action | Key |
|---|---|
| debug_toggle | F1 |

---

## 11. Movement Specification

### Goal

The player controller should feel like a small machine, not a floating human avatar.

### Requirements

- Forward/backward movement only
- Rotation-based steering
- Slight inertia
- Smooth start and stop
- Stable wall collision
- Low camera angle close to the body

### Feel targets

- Slightly clumsy
- Deliberate
- Predictable
- Slow enough to create tension
- Never floaty

### Technical notes

- Use `CharacterBody3D`
- No jumping
- No strafing
- Movement should be driven by forward vector
- Camera should sit low and slightly behind or above the body

---

## 12. Test Room Specification

### Goal

Create a simple lab environment for validating perception and scale.

### Requirements

- One rectangular room
- Floor, walls, and basic lighting/darkness setup
- 2 to 4 static props with readable silhouettes

### Suggested prop types

- Short box
- Wide low object
- Tall narrow object
- Ambiguous chair-like or coat-rack-like shape

### Art direction for room

- Minimal geometry
- Dark but readable
- No polish pass required
- Focus on silhouette clarity under uncertainty

---

## 13. Scan System Specification

### Core idea

The player does not receive direct vision. They perform a scan and receive imperfect interpreted feedback.

### First-pass implementation

When the player presses the scan input:

1. Emit a scan pulse
2. Cast multiple rays in a circle or arc from the scan origin
3. Collect hits from nearby colliders
4. Extract simple information from each hit
5. Pass hit data to the classifier
6. Display one or more labels with confidence percentages

### Required outputs

The system should support labels such as:

- `Object (74%)`
- `Tall Object (52%)`
- `Humanoid (21%)`
- `Unknown (63%)`

### Important rules

- Results should not feel perfectly reliable
- Results should be noisier at distance
- Results should be more ambiguous under partial cover
- Results should fluctuate slightly between scans

### Visual representation for PoC

Keep it simple:

- optional short pulse effect
- optional point markers or temporary highlight
- label text on HUD is enough for first pass

Do **not** build the persistent low-resolution map yet.
That is a later phase.

---

## 14. Classifier Specification

### Purpose

Convert raw scan hit information into a label and confidence percentage.

### Important constraint

This is **not** machine learning.
Use simple weighted rules.

### Inputs the classifier should be able to use

- distance to object
- approximate object height
- approximate object width
- whether object is moving
- degree of occlusion if available
- scan noise value

### First-pass labels

Keep labels extremely limited:

- Object
- Humanoid
- Unknown

Optional intermediate label if useful:

- Tall Object

### Confidence behavior

Confidence should be influenced by:

- closer objects become more reliable
- moving tall objects become more humanoid-like
- noisy scans reduce certainty
- partial cover increases unknown results
- some randomness is always present

### Design target

The classifier should be wrong often enough to create tension, but not so wrong that it feels meaningless.

---

## 15. Noise Model Specification

### Purpose

Inject uncertainty into scan results.

### First-pass behavior

Use a lightweight procedural noise model driven by:

- base randomness
- distance penalty
- movement ambiguity
- optional proximity to presence

### Desired result

If the presence is nearby, scan confidence may become slightly less stable.
This should be subtle in the first pass.

---

## 16. Presence Specification

### Core fantasy

The presence is large, dangerous, and indifferent.
It is not a hunting monster in the PoC.

### First-pass behavior

- Moves slowly through the room or a route in the room
- Changes direction occasionally
- Ignores player logic entirely
- Causes fail state on direct contact
- Produces sound cues

### Feel targets

- Heavy
- Uncaring
- Larger in scale than player
- More like a force than a game enemy

### Important

Do not implement:

- chase AI
- stealth search states
- complicated state machines
- scripted jumpscares

---

## 17. UI Specification

### Goal

Display scan interpretation clearly without clutter.

### Requirements

- One text label area
- Show latest classification result
- Show confidence percentage
- Fade text over time or replace on new scan

### Example outputs

- `Object (68%)`
- `Humanoid (17%)`
- `Unknown (59%)`

### Style

- Minimal
- Mechanical
- Readable
- No decorative UI work needed in PoC

---

## 18. Audio Specification

### Minimum required hooks

- Player hum loop
- Scan pulse sound
- Presence rumble or heavy movement cue
- Contact/death cue

### Purpose

Audio should support tension before visuals are fully developed.
Even rough placeholders are acceptable.

### Important

Do not spend time on polished sound design yet.
Functional placement is enough.

---

## 19. Restart Loop

### Requirement

The player must be able to restart the PoC quickly.

### Behavior

- Press `R` to reload main scene
- On contact fail state, allow quick reset

Fast iteration is critical for testing feel.

---

## 20. Milestones

### Milestone 1: Playable shell

**Deliverable:** Player can move around a dark room.

Includes:

- Godot project setup
- folder structure
- main scene
- test room
- player movement
- low camera
- restart input

### Milestone 2: Scan perception

**Deliverable:** Pressing scan provides uncertain classifications for nearby objects.

Includes:

- scan system
- hit collection
- classifier
- UI overlay
- initial noise model

### Milestone 3: Presence

**Deliverable:** A large moving presence exists in the space and creates tension.

Includes:

- presence scene
- movement logic
- fail on contact
- basic sound hooks

### Milestone 4: Tension pass

**Deliverable:** Prototype creates at least one convincing moment of uncertainty.

Includes:

- tuning movement feel
- tuning confidence instability
- darkness tuning
- basic audio placement
- small playtest notes

---

## 21. Division of Work

### Programmer responsibilities

- Godot project setup
- repo setup
- scene structure
- movement controller
- scan system
- classifier
- presence logic
- UI overlay
- integration

### Artist/modeler responsibilities

Provide only what is needed for functional blockout first:

- simple roomba model
- room blockout meshes if needed
- 2 to 4 readable props
- one presence silhouette
- simple materials that read in darkness

### Important

Do **not** wait for polished assets before implementing systems.
Functional placeholders are enough for PoC.

---

## 22. Implementation Rules for Codex

These rules are mandatory.

1. Implement each system independently.
2. Keep scripts small and single-purpose.
3. Do not add extra systems not described in this document.
4. Do not create speculative abstractions.
5. Prefer simple readable GDScript over clever architecture.
6. Test each milestone in-engine before moving to the next.
7. Keep labels limited.
8. Do not implement story, cleaning, inventory, or advanced AI.

### Explicit anti-scope

Codex should **not**:

- add pathfinding
- add save systems
- add settings menus
- add shader-heavy visual systems unless explicitly requested later
- build the persistent map system yet
- add full stealth logic

---

## 23. Recommended Script Responsibilities

### `scripts/player/roomba_controller.gd`

Responsibilities:

- movement input
- turning
- velocity smoothing
- triggering scans
- optional restart input forwarding

### `scripts/systems/scan_system.gd`

Responsibilities:

- scan emission
- raycasts
- hit collection
- returning simplified hit data

### `scripts/systems/classifier.gd`

Responsibilities:

- classify hit data
- compute confidence percentage
- format output result data

### `scripts/systems/noise_model.gd`

Responsibilities:

- provide random or procedural instability values
- modify confidence inputs based on context

### `scripts/actors/presence_controller.gd`

Responsibilities:

- presence movement
- periodic direction changes
- collision fail interaction

### `scripts/ui/scan_overlay.gd`

Responsibilities:

- display label + confidence
- fade or replace text

### `scripts/main/poc_main.gd`

Responsibilities:

- bootstrap scene references if needed
- reset handling if centralized
- debug helpers if needed

---

## 24. Suggested Development Order

1. Create project and folder structure
2. Create main scene and room scene
3. Implement player movement
4. Tune camera and movement feel
5. Implement restart loop
6. Implement scan system that prints raw hits
7. Add classifier
8. Add UI overlay
9. Add presence movement
10. Add contact fail state
11. Add placeholder audio hooks
12. Tune ambiguity and tension

---

## 25. Codex Task Prompts

These prompts are intended to be used directly or adapted in VS Code with Codex.

### Task 1: Project structure

Create the baseline Godot 4 project folder and scene structure described in the PoC build spec. Do not add extra systems. Create empty placeholder scenes and scripts where appropriate.

### Task 2: Player movement

Create a Godot 4 GDScript for a CharacterBody3D-based roomba controller with forward and backward movement, turning on A/D, configurable acceleration and friction, and a low-mounted child camera anchor. No strafing, no jumping.

### Task 3: Test room

Create a simple dark test room scene for Godot 4 with floor, enclosing walls, and placeholders for 2 to 4 static props with different silhouettes. Keep it minimal and readable.

### Task 4: Scan system

Create a Godot 4 scan system script that emits a scan from a player origin point using multiple raycasts in a circular pattern, collects hit data, and returns simplified result entries. Keep it independent from UI.

### Task 5: Classifier

Create a simple rule-based classifier for scan hit data that returns one of the labels Object, Humanoid, Unknown, plus a confidence percentage. Confidence should depend on distance and include configurable randomness.

### Task 6: UI overlay

Create a minimal Godot 4 UI overlay that displays the latest scan result as text, including the label and confidence percentage, and fades the text over time.

### Task 7: Presence

Create a simple large presence actor for Godot 4 that moves slowly, changes direction at intervals, ignores the player, and triggers a fail state on direct contact.

### Task 8: Integration

Integrate the player, scan system, classifier, overlay, and presence into the main PoC scene. Keep dependencies simple and avoid unnecessary global singletons.

### Task 9: Restart loop

Add a quick restart flow so the PoC can be reset with a single key press or after fail state.

---

## 26. Initial Tuning Targets

### Player movement

- move speed: low to moderate
- turn speed: moderate
- acceleration: enough to feel mechanical
- friction: enough to stop cleanly without feeling immediate

### Scan behavior

- radius: enough to read nearby room features
- scan cooldown: optional, light if used
- ray count: moderate, enough for readable detection without complexity

### Confidence

- close range: mostly readable
- mid range: unstable
- far range: ambiguous

### Presence

- movement speed: slow
- direction change: every few seconds
- scale: noticeably larger than player

These values should be tuned in-engine, not argued about abstractly for hours like civilized developers do when avoiding work.

---

## 27. Playtest Questions

After first playable integration, test using these questions:

1. Does driving the roomba already feel distinct?
2. Does the scan feel like perception rather than vision?
3. Are the labels readable without being too informative?
4. Does the presence feel more threatening because it is indifferent?
5. Is there at least one moment where the player doubts what they detected?

Record answers in `docs/feel_notes.md`.

---

## 28. Exit Criteria for the PoC

The PoC can be considered complete when:

- the prototype is playable from start to fail state
- movement is stable
- scan and classifier are integrated
- the presence moves and can cause failure
- restart is fast
- at least one short playtest confirms tension potential

At that point, the team can decide whether to move into the next phase:

- cleaning loop
- persistent low-resolution mapping
- stronger audiovisual identity
- expanded house space

---

## 29. Final Reminder

This PoC exists to answer a design question, not to impress anyone with infrastructure.

Build the smallest version that captures the feeling.
If a feature does not help validate the feeling, it does not belong in this phase.

---

## 30. First 10 Codex Prompts (Execution Order)

These prompts are intended to be used sequentially. Each one should be completed, tested in-engine, and committed before moving to the next.

### Prompt 1: Initialize the Godot project base

Create the baseline Godot 4 project structure for the Roomba Horror PoC using the folder layout from this document. Create the scenes, scripts, and docs folders, plus placeholder scene files for `poc_main.tscn`, `roomba_player.tscn`, `test_room.tscn`, `presence.tscn`, and `scan_overlay.tscn`. Do not add extra systems or assets.

### Prompt 2: Configure input actions

Set up the Godot input map for the Roomba Horror PoC with these actions and default keys: `move_forward` = W, `move_back` = S, `turn_left` = A, `turn_right` = D, `scan` = Space, `restart` = R. Do not add any other inputs.

### Prompt 3: Create the main PoC scene

Create `poc_main.tscn` as the main integration scene for the Roomba Horror PoC. Add placeholder child nodes for `TestRoom`, `Player`, `Presence`, `Systems`, `UI`, `Audio`, and `WorldEnvironment` following the scene tree in the build spec. Keep the scene minimal and clean.

### Prompt 4: Create the test room blockout

Create `test_room.tscn` as a simple dark rectangular room with a floor, enclosing walls, and basic collisions. Add placeholder meshes or simple primitives for 3 props with clearly different silhouettes: one low box-like object, one wide low object, and one tall narrow object. Keep lighting minimal and readable.

### Prompt 5: Implement the Roomba player controller

Create `roomba_controller.gd` for a `CharacterBody3D` player with forward/back movement, rotation-based turning, configurable acceleration, configurable friction, no strafing, and no jumping. The controller should feel slightly mechanical and support a low camera setup. Keep the script self-contained and readable.

### Prompt 6: Create the Roomba player scene

Create `roomba_player.tscn` using `CharacterBody3D` as the root. Add a collision shape, visible placeholder mesh, a `CameraPivot` with a low-positioned `Camera3D`, a `ScanOrigin` node, and wire the scene to use `roomba_controller.gd`. Use primitive meshes where needed.

### Prompt 7: Add restart flow and basic bootstrap

Create `poc_main.gd` or equivalent minimal main-scene logic to support restarting the prototype with the `restart` input by reloading the current main scene. Keep this logic centralized and simple. Do not add menu systems.

### Prompt 8: Implement the scan system skeleton

Create `scan_system.gd` as an independent Godot 4 system that performs a circular scan from a provided origin using multiple raycasts, collects hit data, and returns simplified result entries. Do not connect it to UI yet. Include exported tuning variables such as scan radius and ray count.

### Prompt 9: Connect player scan input to raw scan output

Connect the player `scan` input so that pressing scan calls the scan system and prints or logs raw hit information for detected colliders. Use a simple integration path through the main scene without introducing global singletons. The goal is only to verify that scan detection is working.

### Prompt 10: Create the first UI overlay for scan text

Create `scan_overlay.tscn` and `scan_overlay.gd` as a minimal UI overlay that can display one line of text for scan results and fade it over time. For now, wire it so it can display placeholder or test strings from the main scene. Keep the UI minimal and readable.

---

## 31. Recommended Commit Sequence

Use one commit per completed prompt where possible.

Suggested commit messages:

1. `chore: initialize godot poc project structure`
2. `chore: add input actions for prototype controls`
3. `feat: add main poc scene scaffold`
4. `feat: block out dark test room`
5. `feat: implement roomba movement controller`
6. `feat: create roomba player scene`
7. `feat: add quick restart flow`
8. `feat: add scan system skeleton`
9. `feat: connect scan input to raw detection`
10. `feat: add minimal scan overlay ui`

---

## 32. Testing Checklist for the First 10 Prompts

After Prompt 10, verify all of the following before moving on:

- Project opens cleanly in Godot 4
- Input actions are correctly configured
- Main scene loads without missing references
- Player can move and turn reliably
- Camera angle feels low and readable
- Room collisions behave correctly
- Restart input reloads the scene
- Scan input produces raw detection output
- Overlay can display and fade a line of text

If any of these fail, fix them before moving to classifier and presence work.

