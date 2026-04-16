# Roomba Horror PoC – Phase 2.5 Implementation (Audio, Perception Deprivation, Scale & Movement)

## 1. Purpose

This document defines a focused implementation phase to introduce:

- Audio as a primary perception channel
- Intentional sensory deprivation (visual ambiguity)
- Reduced player scale
- More costly, grounded movement

The goal is to shift the prototype from a *technical system* into a *sensory experience*.

---

## 2. Phase Goal

Transform the prototype into:

> A small, vulnerable machine navigating a space using unreliable perception and sound.

---

## 3. Core Design Principles

### 1. Remove clarity
The player should not clearly see or understand the environment.

### 2. Replace with inference
Information must be partial, unstable, and indirect.

### 3. Movement has cost
Every movement decision must carry inertia and consequence.

### 4. Audio leads perception
Sound should often precede visual confirmation.

---

## 4. Scope

### INCLUDED
- Audio handler system
- Ambient, player, and threat audio layers
- Proximity-based audio response
- Visual perception reduction (filters / limited visibility)
- Persistent LiDAR-style hints (not full reconstruction)
- Player scale reduction
- Movement refinement (inertia, slower control)

### EXCLUDED
- New gameplay systems
- Additional rooms or level design
- Story or narrative
- Advanced enemy AI
- Final art polish

---

## 5. Sensory Model

### Player perception channels

| Channel | Quality | Role |
|--------|--------|------|
| Vision | Weak | Spatial hints only |
| Classification | Unstable | Suggest identity |
| Audio | Strong | Direction, presence, tension |

---

## 6. Audio System Specification

### Structure

```text
AudioHandler
├── PlayerHum
├── AmbientLoop
├── ThreatLoop
├── ScanTick (optional)
├── CollisionSFX
├── DeathSFX
```

### Responsibilities

- Manage looping sounds
- Trigger event-based sounds
- Blend volumes dynamically
- Respond to proximity of presence

---

### Audio Layers

#### 1. Player Noise

- Constant low mechanical hum
- Slight variation with movement speed

Purpose:
- Reinforces machine identity
- Prevents silence from feeling safe

---

#### 2. Ambient Layer

- Low-level room tone
- Subtle environmental noise

Purpose:
- Maintain unease
- Provide baseline audio context

---

#### 3. Threat Layer

- Low-frequency rumble or movement cues
- Activated based on proximity

Purpose:
- Signal danger before visual confirmation

---

### Audio Behavior Rules

- Sound should often appear **before** visuals confirm anything
- Louder does not mean clearer
- Direction should be imperfect but suggestive

---

## 7. Perception Deprivation (Visual)

### Goal

The player should never see a complete, stable representation of the world.

---

### Techniques (PoC Level)

#### 1. Limited Visibility Radius

- Only nearby geometry is visible
- Distance fades rapidly

#### 2. Threshold / Posterization

- Reduce visual detail
- Emphasize silhouettes over textures

#### 3. Instability / Noise

- Slight flicker or distortion
- Inconsistent clarity

#### 4. Partial Rendering

- Show fragments instead of full surfaces
- Allow gaps in perception

---

### Design Rule

> The player should feel like they are *assembling* the world, not observing it.

---

## 8. LiDAR-style Visual Direction

### Important

This is NOT a full LiDAR simulation.

### Goal

Create the *impression* of sensor-based perception.

---

### Implementation Direction

- Render points or small geometry where scans occur
- Make recent data brighter
- Fade older data
- Allow gaps and inconsistencies

---

## 9. Scale Adjustment

### Goal

Increase perceived vulnerability.

### Changes

- Reduce player size noticeably
- Adjust camera to remain low to ground
- Ensure environment feels larger relative to player

---

### Expected Effects

- Objects feel more imposing
- Navigation feels constrained
- Exposure increases in open spaces

---

## 10. Movement Redesign

### Goal

Make movement feel physical, deliberate, and costly.

---

### Required Changes

#### 1. Acceleration
- Slower ramp-up

#### 2. Deceleration
- Cannot stop instantly

#### 3. Turning
- Wider turns at speed
- Requires slowing down for precision

#### 4. Momentum
- Slight continuation after input stops

---

### Design Outcome

Movement becomes a commitment rather than a reflex.

---

## 11. Codex Prompts (Execution Order)

### Prompt 1: Create AudioHandler node

Create a centralized AudioHandler node with child AudioStreamPlayers for PlayerHum, AmbientLoop, ThreatLoop, and basic event sounds. Keep implementation simple.

---

### Prompt 2: Implement player hum loop

Add a looping mechanical hum sound that plays continuously and optionally adjusts volume or pitch based on movement speed.

---

### Prompt 3: Add ambient background loop

Add a low-level ambient loop to the scene that plays continuously and provides environmental tone.

---

### Prompt 4: Add threat proximity audio hook

Implement a simple system where a threat audio layer increases in volume or intensity when the presence is nearby.

---

### Prompt 5: Reduce player scale

Adjust the player scene so the Roomba is smaller relative to the environment. Update collision and camera accordingly.

---

### Prompt 6: Refine movement inertia

Update the movement controller to include slower acceleration, slower stopping, and reduced turning sharpness. Maintain control but increase cost of movement.

---

### Prompt 7: Add limited visibility effect

Implement a simple visibility constraint (distance-based fade or shader) so only nearby geometry is clearly visible.

---

### Prompt 8: Add perception instability

Introduce subtle visual instability such as flicker, noise, or intermittent clarity in the visible scene.

---

### Prompt 9: Integrate LiDAR-style visual hints

Add a simple visual system that displays sensor hits as points or small shapes in the world, fading over time.

---

### Prompt 10: Tune sensory balance

Adjust parameters so that:
- visuals are incomplete
- audio provides direction and tension
- movement feels deliberate

---

## 12. Tuning Parameters

Expose these values:

- player scale
- movement acceleration
- movement friction
- turn speed
- visibility distance
- visual noise intensity
- audio layer volumes
- threat proximity sensitivity

---

## 13. Testing Checklist

- Player feels smaller and more vulnerable
- Movement feels slower and more deliberate
- Audio provides useful but imperfect information
- Visuals are incomplete but readable
- Player relies on sound as much as vision

---

## 14. Exit Criteria

This phase is complete when:

- The prototype feels tense without adding new mechanics
- The player hesitates due to uncertainty
- Audio meaningfully influences decisions
- Movement creates risk

---

## 15. Final Reminder

If the player feels informed, you failed.

If the player feels unsure but engaged, you’re on the right track.
