# Roomba Horror PoC – Phase 3 Implementation (Snapshot Perception)

## 1. Purpose

This document defines the next implementation phase for the Roomba Horror PoC.

The goal of this phase is to replace the current continuous short-range perfect vision model with a **snapshot-based perception system**.

This phase also includes cleanup of outdated prototype code and visuals that no longer support the intended experience, especially the old dot-based detection layer and any logic that assumes continuous clear local vision.

---

## 2. Phase Goal

Transform the prototype from:

- a small machine with limited but still continuous human-readable vision

Into:

- a small machine that only briefly reconstructs the world in unstable snapshots and must rely on sound, memory, and uncertain classification between scans

---

## 3. Core Design Intent

### New perception rule

> The player should not continuously see the world.
> The player should periodically reconstruct it.

### Why this matters

The current 5-meter clear vision bubble feels like a technical rendering limitation.
It does **not** feel like the perceptual reality of the device being controlled.

Snapshot perception solves this by making information:

- time-based instead of constant
- stale instead of permanent
- uncertain instead of reliable
- machine-like instead of human-like

---

## 4. Experience Target

The intended loop for this phase is:

1. Scan
2. Briefly understand the room
3. Move using stale information
4. Hear something uncertain
5. Hesitate
6. Scan again
7. Realize the situation changed

If this works, the player should feel like audio becomes more trustworthy than vision between scans.

---

## 5. Scope

### INCLUDED

- Snapshot-based scanning system
- Periodic scan trigger model
- Storage of scan hit data as temporary perception memory
- Decay/fade of old perception data
- Visual rendering of snapshot hits
- Continued use of text classification and confidence % as a support crutch
- Cleanup/removal of outdated continuous-vision and dot-debug logic

### EXCLUDED

- Full persistent map
- New rooms
- Cleaning gameplay loop
- Advanced enemy AI
- Final visual polish
- Final audio pass

---

## 6. Design Principles

### 1. No continuous perfect local vision

There should not be a zone around the player where the world is simply visible in a normal, stable way.

### 2. Fresh information should feel stronger than old information

Recent scans should look more confident.
Old scans should feel incomplete and unreliable.

### 3. Classification becomes more valuable between scans

The text certainty system should remain useful as a limited interpretive aid while the world fades back into ambiguity.

### 4. Audio should dominate between snapshots

The less recent the visual data is, the more the player should rely on sound.

---

## 7. Snapshot Perception Model

### High-level loop

```text
Scan → Capture → Display → Decay → Uncertainty → Scan again
```

### Snapshot behavior

At each scan event:

- collect hit data from the environment
- store hit positions and related metadata
- render them as temporary world understanding
- gradually fade and destabilize them over time

### Between scans

- no fresh perception data is generated unless the next scan occurs
- existing perception memory becomes progressively less trustworthy
- player must move using old information and audio cues

---

## 8. Scan Timing Model

### Goal

The scan should feel infrequent enough to create uncertainty but frequent enough to remain playable.

### First-pass direction

Use a fixed repeating interval.

Suggested initial values to test:

- 2.0 seconds
- 2.5 seconds
- 3.0 seconds
- 3.5 seconds

### Important

This should be easy to tune through exported variables.

### Note

A manual trigger can remain available as a debug mode, but the intended experience should be driven by automatic timed snapshots.

---

## 9. Perception Memory Data

Each scan hit should store only what is necessary for prototype behavior.

### Minimum stored fields

- world position
- time captured
- age
- freshness/intensity
- optional source object reference if needed
- optional classification result if useful

### Avoid overengineering

Do not build a large data model or permanent world state.
This is temporary perception memory, not a map database.

---

## 10. Visual Rendering Direction

### Goal

Represent temporary machine understanding of the world.

### Important

This is **not** a realistic LiDAR simulation.
The goal is to create the impression of fragmentary sensor-based perception.

### Rendering direction

Use a simple rendering method that is easy to prototype in Godot 4, such as:

- small meshes
- point-like markers
- tiny quads/billboards
- immediate mesh geometry
- simple line/point cluster rendering

### Visual rules

- recent hits should be brighter/clearer
- old hits should dim and fragment
- visibility should decay over time
- the world should never be fully clean and stable

---

## 11. Decay and Instability

### Decay behavior

Each stored perception hit should lose visual strength over time.

### Instability behavior

As hits age, they may also:

- flicker slightly
- reduce opacity
- disappear in patches
- jitter subtly if needed

### Purpose

The player should feel that old visual information is no longer trustworthy.

---

## 12. Classification Support Layer

### Keep the certainty system

The classification and confidence % output works well in this model and should remain.

### Role in this phase

It acts as a crutch between scans by giving the player a limited interpretive aid while the visual snapshot becomes stale.

### Constraints

- keep labels limited
- keep confidence unstable enough to preserve doubt
- do not let the text become a full substitute for vision

### Allowed labels

- Object
- Humanoid
- Unknown

Optional debug-only label if needed:

- Tall Object

---

## 13. Cleanup Requirements

This phase must remove or disable outdated systems that conflict with snapshot perception.

### Remove or refactor

- old dot-based debug visuals if they no longer support the design
- continuous local vision assumptions
- logic that updates environment readability every frame as if perception were always fresh
- any temporary display path that duplicates the new snapshot system in a confusing way

### Goal

The prototype should not present multiple conflicting perception models at the same time.

---

## 14. Recommended Technical Structure

### Suggested systems

#### `scan_system.gd`
Responsibilities:
- trigger timed scans
- collect hit data
- output snapshot entries

#### `snapshot_memory.gd`
Responsibilities:
- store recent scan hits
- age entries over time
- remove expired entries

#### `snapshot_renderer.gd`
Responsibilities:
- visualize stored snapshot entries
- apply fade/instability based on age

#### `classifier.gd`
Responsibilities:
- classify relevant snapshot targets
- provide label + confidence

#### `scan_overlay.gd`
Responsibilities:
- show latest classification text
- support debugging and tuning

### Important

Keep these scripts simple and readable.
Do not create an unnecessary framework around them.

---

## 15. Scene Integration Direction

### Main scene should contain or reference

- player
- presence
- scan system
- snapshot memory
- snapshot renderer
- classifier
- overlay UI
- audio handler

### Integration rule

The snapshot flow should be easy to trace:

1. timer fires
2. scan runs
3. memory stores entries
4. renderer shows entries
5. entries decay
6. overlay updates latest classification

---

## 16. Codex Prompts (Execution Order)

### Prompt 1: Remove or disable outdated dot-debug perception visuals

Clean the prototype by removing or disabling the old dot-based detection visual layer and any related logic that no longer supports the intended perception model. Keep the project functional after cleanup and do not remove systems still needed for classification or debugging.

### Prompt 2: Remove continuous local perfect-vision assumptions

Refactor the current perception and rendering logic so the prototype no longer depends on a constant short-range zone of stable perfect visibility. Keep the project playable while preparing for snapshot-based rendering.

### Prompt 3: Add timed snapshot scan flow

Update the scan system so it performs scans automatically at a configurable repeating interval. Keep a manual trigger path only if it is useful for debugging. The intended runtime behavior should be automatic snapshots.

### Prompt 4: Create snapshot memory storage

Create a lightweight snapshot memory system that stores scan hit entries with world position, capture time, and enough metadata to support fading and removal over time. Keep the data model minimal and prototype-friendly.

### Prompt 5: Add snapshot entry aging and expiration

Extend the snapshot memory system so entries age automatically and expire after a configurable lifetime. Expose tuning values for scan interval and entry lifetime.

### Prompt 6: Create snapshot renderer

Create a renderer for snapshot perception data using a simple Godot 4-friendly approach such as small meshes, point markers, billboards, or immediate mesh geometry. The goal is to render a temporary partial reconstruction of the world, not a final effect.

### Prompt 7: Add freshness-based intensity and decay visuals

Update the snapshot renderer so newly captured entries appear stronger and older entries fade over time. The scene should feel briefly legible after each scan and progressively less trustworthy between scans.

### Prompt 8: Add instability to aging snapshot data

As snapshot entries age, add subtle instability such as flicker, patchy disappearance, or mild jitter so old perception data feels stale and unreliable rather than simply dim.

### Prompt 9: Keep and integrate classification overlay as support between scans

Keep the current classification and confidence % system active, but integrate it into the snapshot model so it behaves like a support crutch between scans. The overlay should reflect the latest relevant interpretation without overwhelming the player with constant clear information.

### Prompt 10: Tune the snapshot perception loop as the main visual model

Tune scan interval, entry lifetime, rendering density, decay speed, and instability so the prototype no longer feels like a game with a visibility limitation. It should feel like a device that periodically reconstructs the world and then loses confidence in it.

---

## 17. Recommended Commit Sequence

Suggested commit messages:

1. `refactor: remove outdated dot perception visuals`
2. `refactor: remove continuous local vision assumptions`
3. `feat: add timed snapshot scan flow`
4. `feat: add snapshot memory storage`
5. `feat: add snapshot entry aging and expiration`
6. `feat: add snapshot perception renderer`
7. `feat: add freshness-based snapshot decay visuals`
8. `feat: add instability to aging snapshot data`
9. `feat: integrate classification overlay with snapshot perception`
10. `tune: make snapshot perception the main visual model`

---

## 18. Tuning Parameters

Expose the following variables for quick iteration:

- scan interval
- snapshot lifetime
- render density or point count
- decay speed
- instability intensity
- classification display duration
- manual debug scan enabled/disabled

These values should be easy to tweak without rewriting code.

---

## 19. Testing Checklist

After Prompt 10, verify all of the following:

- the old dot-debug layer is gone or fully disabled
- there is no more continuous 5-meter perfect readability bubble
- scans occur automatically at a tunable interval
- the room becomes briefly readable after each snapshot
- old scan data fades and becomes less trustworthy over time
- classification text remains useful but not dominant
- audio becomes noticeably more important between scans
- the prototype feels like machine perception rather than limited human vision

If these are not true, do not move forward yet.
Tune the snapshot loop first.

---

## 20. Success Criteria

This phase is successful if:

- the prototype no longer feels like it has an arbitrary visibility cap
- the world is briefly reconstructed instead of continuously visible
- stale information creates hesitation
- the confidence % classification works as a meaningful crutch between scans
- sound becomes more important because vision is intermittent

---

## 21. Exit Criteria

The phase can be considered complete when:

- snapshot perception is the main visual model
- old conflicting perception systems have been removed or disabled
- automatic scan timing works reliably
- snapshot memory and rendering feel readable but unstable
- audio and classification now carry the player between visual updates

At that point, the next phase should focus on bringing the presence fully into this snapshot perception model.

---

## 22. Final Reminder

Do not optimize for visual completeness.
Optimize for unstable understanding.

The player should not feel blind in a technical sense.
The player should feel dependent on a machine that only occasionally knows what is going on.

