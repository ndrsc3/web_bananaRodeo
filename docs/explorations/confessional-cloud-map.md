---
status: seed
tags: [confessional, audio, interaction, easter]
---

# Confessional Cloud-Map — Spatial Tuning

A spatial successor to the Celestial Uplink rig: instead of a one-dimensional
frequency dial, you aim a **satellite dish across a 2D field of clouds**. Many
confessions transmit at once — an overlapping murmur — and you **steer the dish
through the sky to isolate a single voice** by finding where its signal peaks.

## The Question
The current rig tunes in one dimension (Band = year, Tuner = next clip). What
happens when tuning becomes **spatial and continuous** — the archive is a sky you
sweep, confessions bleed together until you physically locate one? Does isolating
a voice out of the crowd make the eavesdropping feel more earned, more intimate,
more uncanny than stepping through a linear playlist?

## Concept
- The sky / cloud field is a **2D map**. Each confession is a **source pinned at a
  location** in the clouds (invisible, or hinted by a denser / brighter cloud).
- You control a **satellite dish** (cursor / draggable reticle / two-axis aim).
  Wherever it points you hear **everything nearby at once**, each voice mixed by
  **proximity** — a cocktail-party blur of overlapping confessions and static.
- **Isolation = location.** As the dish closes on a source, that confession swells
  and the others duck; landing on the sweet spot **locks** it — clean signal, the
  rest fade to a background hum. Drift off and it dissolves back into the murmur.
- The hunt *is* the interaction: you're doing radio-astronomy for prayers in the
  clouds.

## How it extends the existing rig
- Today (`src/confessional.ts` / `src/confession-audio.ts`): **Band** = year filter,
  **Tuner** = step to the next clip — one `<audio>` element, one clip at a time.
- This idea generalizes Tuner from a 1D step into a **2D continuous aim**, and plays
  **many sources simultaneously** with distance-based gain instead of a single
  stream.
- Could live as a **second mode of the same booth** ("SKY SCAN" vs the current
  linear tuning) or as its own page. Either way it **reuses the manifest, shuffle
  pool, and FX-processed clips as-is.**

## Core mechanic (sketch)
- Assign each manifest clip a 2D coordinate — random per session, or a stable hash
  of the URL → a reproducible "constellation" you could learn.
- Dish position → for each clip, `gain = falloff(distance)` (e.g. inverse-square,
  clamped); optional stereo pan from the x-offset.
- Sum the overlapping gains over a static bed; a clip within a small radius
  **snaps to focus** (its gain → 1, the rest duck low) and shows the `RECEIVING`
  lock state borrowed from the existing rig.

## Technical notes
- **WebAudio multi-source mix:** N `AudioBufferSourceNode`s (or a pool of
  `<audio>` + `MediaElementSource`), each → its own `GainNode` → master. Update
  gains on pointer/aim move via `requestAnimationFrame`. The current single-stream
  `ConfessionStream` becomes a **multi-voice mixer**.
- **Spatialization:** `StereoPannerNode` (or `PannerNode`) for left/right placement;
  distance gain computed manually for control over the falloff curve.
- **Performance:** cap simultaneously-audible sources (nearest ~6–10) to stay light;
  distant clips stay silent / unloaded until the dish approaches (lazy-load by
  proximity).
- **Visual:** a 2D cloud canvas, a dish reticle, the S-meter reused as a
  signal-strength readout, faint blips where sources cluster (or fully blind — see
  Open Questions).

## Open Questions
- **Blind vs hinted:** are source locations invisible (pure audio hunt) or hinted by
  cloud density / glow? Blind is eerier; hinted is friendlier.
- **Layout:** random scatter each visit, or a stable per-clip constellation you can
  learn over repeat visits?
- **Year mapping:** one big sky pool, or do cloud regions / altitudes map to years
  (2024 / 2026)? Could fold the Band concept into vertical position.
- **Input:** mouse-drag the dish, click-to-aim, or device-tilt on mobile?
- **Scope:** a new mode inside the existing booth, or its own page?
- **Lock affordance:** auto-snap when close enough, or a deliberate "lock" action to
  commit to a voice?

## References
- Builds on `docs/explorations/banana-confessional.md` — the Celestial Uplink rig
  (`status: planned`, partially built). Shares the manifest + FX pipeline.
- Current code: `src/confessional.ts` (controls), `src/confession-audio.ts`
  (`ConfessionStream` → generalizes to a multi-voice mixer).
- Prior art to look at: radio-astronomy / SETI dish UIs, "cocktail party"
  spatial-audio demos, map-based sound walks.
