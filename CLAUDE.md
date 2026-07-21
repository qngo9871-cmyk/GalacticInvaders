# Galactic Invaders Pro

Native iOS Galaxian-style formation arcade shooter. A fixed alien formation swoops
in, sways as a group, and periodically dive-bombs the player; survivors of a dive
loop back into formation instead of vanishing, so a wave can only be cleared by
shooting everyone. Distinct genre from VoidBlitz (endless single-life survival) —
this is wave-based with 3 lives and horizontal-only player movement, matching the
original 1979 Galaxian's actual mechanics (verified before building, not assumed).

## Stack
- iOS (Swift/SpriteKit + a thin SwiftUI wrapper), iOS 17.0+, iPhone-only
- XcodeGen (`project.yml`)
- No external APIs, fully offline, no IAP

## Project Structure
- `GalacticInvaders/Scenes/` — TitleScene, GameScene (core loop, formation/dive logic, contacts)
- `GalacticInvaders/Entities/` — Player, Invader, Bullet, Explosion
- `GalacticInvaders/Formation/FormationGrid.swift` — grid bookkeeping (base slot positions, remaining count), not an SKNode — GameScene owns actual positioning
- `GalacticInvaders/Views/` — ContentView, HUD, HelpOverlay
- `GalacticInvaders/Utils/` — Constants (GameConfig/FormationConfig/WaveConfig/InvaderRank), SpriteLoader, SoundName, DivePaths, ThrusterEmitter, StarfieldNode, GameManager
- `GalacticInvaders/Audio/` — SFX, converted from Kenney's `.ogg` to `.wav` (iOS AVFoundation doesn't decode ogg vorbis natively)
- `rebuild.sh` — xcodegen generate + clean + simulator/device build validation
- `scripts/import_assets.sh` — pulls sprites from `~/VoidBlitz/assets/SpaceShooterRedux` (Kenney CC0, shared across projects, not duplicated)
- `scripts/generate_icon.py` — bold single-emblem icon (alien-invader head silhouette, green, distinct from VoidBlitz's cyan ship)
- `screenshots/appstore/` — 5 screenshots + 1 app preview video, all captured via debug hooks below

## Debug capture hooks (DEBUG builds only, via env vars)
- `GI_START_IN_GAME` — skip TitleScene, launch straight into GameScene
- `GI_SKIP_ONBOARDING` — suppress the first-launch help overlay on TitleScene
- `GI_CAPTURE=action|waveclear|gameover|preview` — jump GameScene into a specific state for repeatable screenshot/video capture:
  - `action` — formation snapped into place, 3 invaders forced into an immediate dive
  - `waveclear` — formation frozen, wave-clear banner shown, player fire suppressed (a stray bullet crossing the banner text was an actual bug caught by reviewing the screenshot)
  - `gameover` — game-over overlay triggered immediately with a preset score/wave
  - `preview` — player is invulnerable (contact still destroys divers, but never costs a life) so unscripted real gameplay can run for a full 15-30s preview-video recording without a stationary (no-touch) ship dying a few seconds in

## Genre-authenticity decisions (verified, not assumed)
- Player moves **horizontally only** — confirmed this matches the original 1979 Galaxian (no vertical movement at all), not VoidBlitz's free-roam drag.
- Only **diving** aliens fire; idle formation rows never shoot — matches the source material and keeps the game readable.
- Diving aliens that survive loop back into formation rather than disappearing — otherwise a wave could be "cleared" by dodging alone instead of shooting everyone.

## Notable bugs found and fixed this session (via actually reviewing screenshots, not just trusting the code)
- Kenney's `Effects/fire00-19.png` frames (inherited from VoidBlitz's explosion pattern) are actually **thruster-flame tongues, not a radial explosion burst** — using them as a destroy animation produced an ugly resizing sliver. Rebuilt `Explosion.swift` from the shield-ring sprite (tinted orange, scaled up, faded) instead.
- `SKAction.follow(..., orientToPath: true)` rotated diving/entering invaders to odd tumbling angles on sharp bezier curves — disabled (`orientToPath: false`), ships keep a fixed nose-down orientation.
- HUD wave-banner/wave-clear text originally positioned at `sceneSize.height * 0.12`, which reads as "near the top" only if you (wrongly) reason in pixel dimensions — the actual runtime `size` is in **points**, and at that scale the banner overlapped the formation's bottom row. Repositioned to scene-vertical-center (`y: 0`).
- A still-fading "WAVE N" banner (spawnWave's own ~1.55s fade sequence) could linger into a game-over or wave-clear overlay if either fired quickly after a new wave started — `HUD.showWaveClear`/`showGameOver` now call `hideWaveBanner()` defensively regardless of caller.
- Ship sat at `playerFixedYFraction = 0.12` (near the very bottom) — a dragging thumb naturally covered it. Raised to `0.22`.
- Enemy fire felt absent on first playtest: only 1 diver at a time at wave 1, dives ~1.7s apart, ~1 shot per dive by the time the dive ended. Retuned `WaveConfig` (2 divers minimum, faster/more frequent dives, diver fire timer given a head start) so the threat reads immediately.

## App Store preview video gotchas (new territory for this portfolio — no prior script to copy)
- `previewType` enum for video is **`IPHONE_67`** (no `APP_` prefix) — different from the screenshot `screenshotDisplayType` value `APP_IPHONE_67`. Confirmed against Apple's published OpenAPI spec (`PreviewType` schema), not guessed.
- `xcrun simctl io <device> recordVideo` captures **video only, no audio track**. Apple's video ingestion pipeline rejects a no-audio file with `MOV_RESAVE_STEREO` in `videoDeliveryState.errors`. Fix: mux in a silent stereo AAC track (`ffmpeg -f lavfi -i anullsrc=channel_layout=stereo:sample_rate=44100 -c:a aac -shortest`) before uploading.
- `previewFrameTimeCode` (poster frame) accepts `HH:MM:SS:FF` timecode format (e.g. `00:00:08:00` for 8s in) — worked on the first attempt at this format.
- A "natural gameplay, no touch input" recording will die almost immediately (~9-10s) because a stationary ship is trivially hit by the first diver — more than half the clip ends up as a frozen Game Over screen. Fixed via the `GI_CAPTURE=preview` invulnerable-recording mode above, not by scripting touch input.
- Video processing (transcode to Apple's delivery formats) takes noticeably longer than screenshot or build processing — plan for several minutes, not the ~30-45s screenshot/build norm.

## Identity
- **Bundle ID:** `com.quyenngo.galacticinvaders` (ASC bundle record `9GY4JAQN36`)
- **Team ID:** `SM99L22Q84`
- **ASC App ID:** `6793270569`
- **App Store title:** "Galactic Invaders Pro" — the plain "Galactic Invaders" was rejected by ASC as a duplicate/reserved name (not a registered trademark by any evidence found — USPTO/Justia/Trademarkia searches turned up no match for the phrase itself, only the unrelated "SPACE INVADERS" (Taito) and an old "GALAXY INVADERS" registration — almost certainly just another developer's app name, not IP risk)
- **appStoreVersion (1.0.0) ID:** `bb0917cb-c7b6-4bce-bc58-fe49d6dd0450`
- **Build 1 ID:** `ddd94ee4-cf44-4f87-ba74-6753e5f5b84a` (state VALID, attached)
- **reviewSubmission ID:** `d12211fe-2cd1-4c5a-943a-cbc2e9ae1b75`
- **Primary locale:** en-US only
- **Categories:** Games (primary), Action + Casual (subcategories)
- **Price:** $1.99 one-time, no IAP, no ads
- **Legal pages:** `qngo9871-cmyk/galacticinvaders-legal` → https://qngo9871-cmyk.github.io/galacticinvaders-legal/
- **ASC automation scripts:** `~/asc-tools/asc_register_galacticinvaders.py`, `asc_push_galacticinvaders.py` (metadata/pricing/age-rating), `asc_review_galacticinvaders.py` (review contact/copyright), `asc_screenshots_galacticinvaders.py`, `asc_preview_galacticinvaders.py`

## Current State
**2026-07-22 — v1.0.0 (build 1) SUBMITTED, WAITING_FOR_REVIEW.**

Full pipeline complete: bundle ID registered, app shell created manually in ASC UI
(name collision on "Galactic Invaders" — went with "Galactic Invaders Pro"),
metadata/categories/age-rating/pricing pushed via API, copyright + usesIdfa set,
App Review contact + test notes set, Release archive built/exported/uploaded
(build VALID, attached to version), 5 screenshots uploaded and CDN-verified, one
~17.5s app preview video uploaded (processing — no errors, just slow), review
submission created/attached/submitted.

Manual-only steps completed by Q: App Privacy nutrition labels (no API exists for
this resource), visionOS/iPhone-on-Mac availability untick (no API field exists).

Playtested and iterated live on-device across the whole build: movement, enemy
fire tuning, sprite detail, sound effects (including a from-scratch synthesized
explosion since no boom asset existed in the Kenney pack), and several real bugs
caught by actually reviewing captured screenshots rather than trusting the code.

## Instructions for Claude Code
At the end of every session, update the **Current State** section above to reflect
progress made (build/version IDs change on every resubmission).

## Reasoning Mode
This is a small, tightly-scoped arcade game — the genre's whole appeal is in the
formation-dive-and-return skill loop, not feature breadth. Resist the urge to add
mechanics (power-ups, multiple weapon types, boss flagships) without Q asking —
the wave-scaling difficulty in `WaveConfig` is the intended sole lever for depth.
When touching dive/entrance paths or formation timing, always verify by capturing
a real screenshot or short recording rather than reasoning about coordinates in
the abstract — this session found multiple real bugs (banner overlap, tumbling
ship rotation, wrong explosion asset) that were invisible from reading the code
alone and only surfaced by looking at actual rendered frames.
