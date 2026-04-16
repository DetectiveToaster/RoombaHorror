# Roomba Horror PoC – Phase 2 Implementation (Perception & Identity)

## 1. Purpose

This document defines the second implementation phase of the Roomba Horror PoC.

Phase 1 proved that the base systems function.
Phase 2 exists to answer whether the **game actually feels like something**.

In other words:
> Stop proving that things work. Start proving that they matter.

---

## 2. Phase 2 Goal

Transform the prototype from:
- “a moving robot with scan output”

Into:
- “a machine experiencing the world through unstable perception”

---

## 3. Core Focus Areas

This phase focuses on four pillars:

### 1. Perspective
- First-person vs third-person comparison

### 2. Perception
- Persistent sensing instead of button-triggered scan

### 3. Visual Identity
- First LiDAR-style rendering pass

### 4. Movement Feel
- From basic tank control → grounded machine motion

---

## 4. Design Constraints

To prevent this from becoming an overengineered mess:

- Keep all systems simple
- Avoid adding new gameplay loops
- No new mechanics outside perception + movement
- No final art or polish work
- No new content systems (cleaning, inventory, etc.)

If it doesn’t improve **feel**, it doesn’t belong here.

---

## 5. Updated Experience Loop

1. Move through darkness
2. Perceive environment continuously
3. Watch shapes emerge and decay
4. Doubt what you are seeing
5. Adjust movement based on uncertainty

No explicit scanning action required.

---

## 6. System Overview

### New/Updated Systems

- Dual camera system
- Persistent sensing system
- Temporal scan memory
- LiDAR visualization layer
- Improved movement controller
- Debug classification overlay

---

## 7. Implementation Order (High-Level)

### Phase A: Perspective
- Dual camera support
- Camera toggle

### Phase B: Perception
- Persistent sensing loop
- Temporal persistence

### Phase C: Visual Identity
- LiDAR rendering
- Decay + fading

### Phase D: Feel
- Movement refinement
- Parameter tuning exposure

---

## 8. Codex Prompts (Execution Order)

### Prompt 1: Add first-person camera

Add a first-person camera to the player scene positioned low on the Roomba body. The camera should face forward and reflect the machine’s perspective. Do not remove the existing camera.

---

### Prompt 2: Implement camera switching

Add a runtime toggle that switches between first-person and third-person cameras. Ensure only one camera is active at a time. Expose a default camera mode as an exported variable.

---

### Prompt 3: Convert scan to persistent loop

Refactor the scan system to run continuously at a fixed interval instead of being triggered by input. Maintain a configurable update rate.

---

### Prompt 4: Store scan results over time

Modify the scan system so detected hits persist for a short duration. Store timestamp or age data per hit.

---

### Prompt 5: Implement decay system

Add logic so scan results fade over time if not refreshed. Results should gradually disappear instead of instantly vanishing.

---

### Prompt 6: Create LiDAR visual layer

Render scan hits in 3D space using a simple visualization method such as small meshes, points, or debug geometry. The goal is readability, not polish.

---

### Prompt 7: Add intensity based on freshness

Make recent scan hits brighter or more visible than older ones. Older hits should appear weaker.

---

### Prompt 8: Keep classification overlay

Maintain the text overlay showing classification results. Update it to reflect the latest persistent sensing output rather than a one-shot scan.

---

### Prompt 9: Integrate classifier with persistent data

Update the classifier so it processes continuously refreshed scan data and produces fluctuating confidence values.

---

### Prompt 10: Improve movement feel

Refine the existing movement controller:
- smoother acceleration
- smoother deceleration
- turning inertia
- slightly heavier feel

Do not switch to full physics simulation.

---

## 9. Tuning Parameters (Expose These)

Make these adjustable via exported variables:

- scan update rate
- scan radius
- hit persistence duration
- visual fade speed
- movement acceleration
- movement friction
- turn speed
- camera mode default

---

## 10. Testing Checklist

After implementing all prompts:

- Can switch between first and third person
- First person feels more immersive
- Environment is partially readable via LiDAR
- Old scan data fades naturally
- Movement feels more grounded than before
- Classification updates continuously

---

## 11. Failure Conditions

This phase fails if:

- The game still feels like a debug tool
- Vision is too clear
- Movement feels floaty or annoying
- LiDAR visuals don’t improve readability

---

## 12. Exit Criteria

Phase 2 is complete when:

- First-person mode feels viable
- Persistent perception works
- LiDAR visuals provide atmosphere
- Movement feels intentional
- The prototype produces at least one moment of uncertainty

---

## 13. Next Phase Preview

After this phase, the next step will be:

- Integrating the presence into the perception system
- Making it unstable and difficult to interpret
- Adding first real tension moments

Not yet. Don’t rush it.

---

## 14. Final Reminder

You are not building a feature set.

You are building a **feeling under constraints**.

If it feels wrong in an interesting way, you are winning.

If it feels clean and understandable, you are making a productivity tool.

