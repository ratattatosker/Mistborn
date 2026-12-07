# INSOMNIAC ADAPTATION PLAYBOOK

## Purpose

This document records design patterns we are deliberately adapting from the publicly described development approach to Insomniac's Spider-Man traversal. It does **not** copy Insomniac code, assets, proprietary data, animation, or game content.

The transferable lesson is the production philosophy: establish a playable physical base, then use authored hero states, targeting assistance, camera, animation and environment design to make the fantasy feel right. Insomniac explicitly describes using concessions to realism, camera movement, FOV, careful character animation, and finding good attachment points to preserve momentum. Spider-Man 2's traversal discussion likewise frames the goal as authentic but still fantastical. The games also expose camera-follow, swing-camera-motion, steering assistance and auto-aim options, illustrating how much of the final feel is supported by invisible/optional assistance.

## Patterns to adapt to Mistborn

### 1. Feel before simulation

Prototype the player's intended fantasy first. Do not let a physically “correct” but unpleasant result become the design merely because it is technically defensible.

### 2. Hero-state movement

Use authored movement states when needed to produce reliable, readable hero motion. The internal implementation may deviate from literal physics.

### 3. Invisible assistance

Use target scoring, stickiness, steering assistance, camera follow and recovery so that the result follows player intent. Assistance is a success when the player does not notice it.

### 4. Preserve momentum

Traversal actions should connect into one continuous movement language. A successful action should create opportunities for the next action instead of resetting the player to a neutral state.

### 5. Camera is part of movement

Use camera follow, FOV, distance, framing and small banking/anticipation cues to communicate speed and direction.

### 6. Animation is part of feel

Animation must communicate weight, speed and body response. It must not visibly fight the actual movement.

### 7. Build the environment for traversal

Architecture should contain deliberate opportunities for traversal, just as Spider-Man's environment is designed around attachment and movement opportunities.

### 8. Playtest as authority

The runtime experience decides whether the mechanic works. Code inspection alone cannot certify feel.

## Mistborn translation

Spider-Man's web is not copied into this project.

The translation is:

- web attachment points → useful metal opportunities;
- web steering assistance → Allomantic target/trajectory assistance;
- swing momentum → Steel/Iron/Coin Jump momentum;
- web zip → rapid Allomantic repositioning;
- camera follow/FOV → Allomantic speed communication;
- parkour recovery → Mistborn traversal recovery;
- city playground → Luthadel metal/height playground.

The output must remain unmistakably Mistborn.

## Sources

- PlayStation Blog — “Insomniac Interview: The Tech Behind Marvel’s Spider-Man” (2018): https://blog.playstation.com/2018/09/06/insomniac-interview-the-tech-behind-marvels-spider-man/
- Game Developer — “How Spider-Man 2's traversal physics sling a faster superhero fantasy” (2024): https://www.gamedeveloper.com/programming/how-spider-man-2-s-traversal-physics-sling-a-faster-superhero-fantasy
- Insomniac Support — Spider-Man Remastered accessibility options: https://support.insomniac.games/hc/en-us/articles/46670280641299-What-accessibility-options-does-Marvel-s-Spider-Man-Remastered-have
