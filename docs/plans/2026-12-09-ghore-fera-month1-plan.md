# Ghore Fera — month 1 implementation plan

Date: 2026-12-09
Design: [2026-12-09-ghore-fera-design.md](2026-12-09-ghore-fera-design.md) (approved)
Goal: the **first playable** from design §9.2, starting with the **week-1 go/no-go spike** (§9.1).

**Owner** = project owner (~3 h/week). **Claude** = everything else.
Weeks are targets. Each week ends with an owner playtest on the Redmi, and the next week starts from that feedback.

## Starting point (checked 2026-12-09 on the dev machine)
- Android SDK present (`~/Android/Sdk`), `adb` installed, OpenJDK 21 installed. Godot officially targets JDK 17: install JDK 17 if the Android export complains.
- Godot and Blender are **not installed**. Claude downloads Godot (portable binary, no system install).
- Intel UHD laptop GPU: fine for building, not a performance reference. **Only the Redmi counts for fps.**

## Conventions (all tasks)
- Godot: latest stable 4.x, version pinned in `README.md` and CI.
- GDScript with static types, formatted and linted with `gdtoolkit` (`gdformat`, `gdlint`).
- Unit tests with **GUT** for pure logic (save, localization, chores, time/season). Feel and visuals are checked by screenshots and owner playtests, not unit tests.
- Every third-party asset is logged in `ASSETS.md` (source, license, where used) in the same commit that adds it.
- Restricted files (Mixamo, restricted AI outputs, VRoid samples with no-redistribution terms) go only in the private assets repo, never in this public repo.
- Small commits on `main`, each building and passing tests. CI must stay green.

---

## Week 1 — tooling + go/no-go spike

### 1.1 Tooling — Claude
- Download pinned Godot + export templates into `~/tools/godot/`. Install `gdtoolkit`.
- **Verify:** `godot --version` prints the pinned version. `godot --headless --quit` runs.

### 1.2 Project skeleton — Claude
- `project.godot`: Mobile renderer (Compatibility for web), landscape, `canvas_items` stretch, target 30/60 fps setting.
- Folders: `game/` (scenes, scripts), `ui/`, `shaders/`, `assets/` (committable CC0/OFL), `assets_private/` (gitignored), `tests/`, `tools/`.
- Files: `.gitignore`, `README.md` (how to build), `ASSETS.md`, GUT addon.
- **Verify:** headless boot succeeds. One sample GUT test passes from the CLI.

### 1.3 Private assets store — Owner (10 min) + Claude
- **Owner:** create a **private** repo `ArefinShawon/ghore-fera-assets` and add `arefin-invento` as collaborator.
- **Claude:** `tools/fetch_assets.sh` clones or updates it into `assets_private/`. CI does the same with a token secret (week 2).
- **Verify:** script fetches into `assets_private/`. `git status` in the public repo shows nothing from it.

### 1.4 Spike inputs — Owner (~45 min)
- Make a free Adobe account and download from Mixamo, for a humanoid: **Idle, Walking, Running** (FBX, "without skin", 30 fps). Put them in the private repo under `animations/`.
- Download a **free VRoid sample model** (VRM) whose terms allow use in a game. Put it in the private repo under `characters/stand_in/`.
- Claude gives exact click-by-click steps when the owner is ready.

### 1.5 Bangla text check — Claude
- Add **Hind Siliguri** (OFL) to `assets/fonts/`. Test label with conjuncts: `ক্ষ ঞ্জ ন্ত্র স্ক্র যুক্তবর্ণ`, Bangla digits `০১২৩৪৫৬৭৮৯`.
- **Verify:** screenshot via `xvfb-run` rendering shows correct shaping. Re-checked on the Redmi in 1.8.

### 1.6 Spike scene — Claude
- VRM import (godot-vrm addon; fallback per design §8.1). Retarget Mixamo clips to the humanoid skeleton.
- Toon shader v1: stepped light ramp, rim light, inverted-hull outline. Applied to the character and greybox.
- Greybox courtyard (~30×30 m): ground, house block, pond plane, a few trees. Toon-shaded, simple sky.
- Controls: left virtual joystick (walk → run past threshold), right-side drag orbit camera, pinch zoom, camera follow with smoothing.
- Debug overlay: fps, frame time, draw calls. Quality preset switch (Low/Balanced/High).
- **Verify:** runs on desktop. Screenshot looks toon-shaded and correct.

### 1.7 Android build — Claude
- `export_presets.cfg` for Android (arm64, debug keystore). `tools/build_android.sh` builds the APK from the CLI.
- **Verify:** APK builds with no errors.

### 1.8 Go/no-go playtest — Owner (~30 min)
- Install the APK on the Redmi (USB `adb install` or copy the file). Walk and run for 5 minutes in each preset.
- Report: fps shown in Balanced, does movement feel smooth, does Bangla look right, phone heat.
- **Go:** steady ~30 fps in Balanced, Bangla correct, owner says it feels smooth. **No-go:** Claude gets one fix attempt. If it still fails, switch to Unity 6 (design §9.1).

**Owner week-1 total:** ~1.5 h, plus starting the boy character in VRoid Studio with the remaining time.

---

## Week 2 — movement feel, characters, foundations

### 2.1 Movement and camera polish — Claude
- Acceleration and turn smoothing, run blend, foot slide check, camera collision (no clipping into walls), recenter behind player when idle.
- AnimationTree blend: idle ↔ walk ↔ run by speed.
- **Verify:** owner feel check in 2.8.

### 2.2 Player characters — Owner (~2 h) + Claude
- **Owner:** finish the **boy and girl** in VRoid (anime style, Bangladeshi-village-appropriate clothes: e.g. boy in t-shirt and shorts or panjabi, girl in salwar kameez or frock). Export VRM into the private repo.
- **Claude:** import both, apply toon shader, check retargeted animations on both.

### 2.3 Localization — Claude
- CSV translations (`bn` default, `en`), language switch at runtime, helper for Bangla digits.
- **Verify:** GUT tests for digit conversion and fallback to English when a key is missing.

### 2.4 Save system — Claude
- `user://save.json` with `version` field + migration hook. Autosave on day end and app pause.
- **Verify:** GUT tests for save, load, corrupted file → safe defaults, old version → migrated.

### 2.5 Settings — Claude
- Language, music/SFX volume, quality preset, haptics on/off, text size. Saved.
- **Verify:** GUT tests for persistence. Manual check on the Redmi.

### 2.6 Character select screen — Claude
- Pick boy or girl (3D preview turning slowly), enter a name (Bangla or English keyboard), 3 outfit color choices.
- **Verify:** choice is saved and used in game.

### 2.7 CI — Claude
- GitHub Actions on push to `main`: lint, GUT tests, Android debug APK + web build as downloadable artifacts. Private assets fetched with a token secret.
- **Owner (5 min):** create a fine-grained token with read access to the private assets repo and add it as a repo secret (Claude gives exact steps).
- **Verify:** a green run with both artifacts.

### 2.8 Playtest — Owner (~30 min)
Movement, camera, character select, language switch, settings. Report what feels off.

---

## Week 3 — the courtyard, time of day, sound, Nani

### 3.1 Courtyard world — Claude (+ asset picks)
- Replace greybox with real assets: mud-and-tin house, courtyard (উঠান), small vegetable plot, pond with ghat steps, banana and mango trees, chickens. Sources: CC0 packs + code-built models. All toon-shaded with one palette.
- Water shader for the pond (toon ripples, works in Compatibility for web).
- **Verify:** screenshot review against the design's anti-goal ("mixed-looking assets"). Anything that doesn't match is reworked or replaced.

### 3.2 Day cycle in শরৎ — Claude
- Sun angle and color, sky gradient, ambient color and a shadow tint from morning to evening. Kash flowers near the pond.
- **Verify:** GUT test for time → phase mapping. Screenshot set: morning, noon, evening.

### 3.3 Audio — Claude (sources) + Owner (optional)
- Music manager (crossfade by time of day). Ambience layers: birds (doel at dawn), crows, ducks, cow. 3D positional animal sounds. UI and footstep SFX.
- Free libraries only (CC0 preferred), each in `ASSETS.md`.
- **Verify:** listening check by the owner in 3.6.

### 3.4 Nani — Owner (~1.5 h) + Claude
- **Owner:** make Nani in VRoid (stylized elder: grey hair, sari, gentle posture).
- **Claude:** import, idle and talking loop, look-at player when near.

### 3.5 Interaction + dialogue — Claude
- Context button (shows Talk / Feed / Water / Fish based on the nearest interactable).
- Dialogue box: short lines, speaker name, tap to continue, Bangla/English from the translation CSV.
- **Verify:** GUT tests for nearest-interactable selection. Manual check.

### 3.6 Playtest — Owner (~30 min)
Walk the courtyard morning to evening. Report on look, sound and Nani.

---

## Week 4 — chores, HUD, polish, release v0.1

### 4.1 Chore system — Claude
- Data-driven chores (id, giver, target, action, reward, text keys). Daily list from Nani. Chores shown as icons in the HUD.
- **Verify:** GUT tests for chore state: assign, progress, complete, daily reset, save/load.

### 4.2 The three chores — Claude
- **Feed the chickens:** pick up the grain bowl, hold the button to scatter (scripted arm motion + grain particles), chickens run in and peck.
- **Water the vegetables:** fill the can at the pond, walk to the plot, hold to water. Plants perk up and gain color.
- **Catch a fish:** cast at the ghat, wait for the float to bob, tap in time. Gentle: a missed tap just means try again, never a fail screen.
- Each with animation + sound + haptic + reward flying to the HUD.
- **Verify:** each chore completes end to end on desktop and on the Redmi.

### 4.3 HUD and title screen — Claude
- HUD: season/day chip, coins, chore icons, settings button. Title screen: game name ঘরে ফেরা, continue/new game, settings.
- **Verify:** readable at Redmi resolution; 44 px+ touch targets.

### 4.4 Web build — Claude
- Desktop web export (Compatibility renderer, single-threaded so it works on GitHub Pages), loading screen with progress, deployed to GitHub Pages by CI.
- **Verify:** loads and plays in Chrome and Firefox. Bangla renders correctly.

### 4.5 Performance and polish pass — Claude
- Profile on the owner's Redmi report: draw calls, shadow cost, outline cost. Tune presets to hold 30 fps in Balanced.
- Polish list from playtests 2.8, 3.6.

### 4.6 Final playtest + v0.1 — Owner (~1 h) + Claude
- Owner plays a full in-game day: character select → 3 chores → evening. Sign-off or a final fix list.
- **Claude:** tag `v0.1.0` and create a GitHub release with the APK. The web demo link goes in `README.md`.

---

## Done when (month 1)
- [ ] Owner said "go" in week 1.
- [ ] Boy/girl select, name, outfit colors.
- [ ] Walk, run, camera, context button, haptics feel smooth to the owner on the Redmi.
- [ ] Nani gives 3 chores. All 3 completable, none can fail.
- [ ] Day cycle in শরৎ with music and ambience.
- [ ] Bangla default, English switch. Conjuncts correct on Android and web.
- [ ] Save/load works across app restarts.
- [ ] Steady ~30 fps in Balanced on the Redmi.
- [ ] CI green. APK in a GitHub release. Web demo on GitHub Pages.
- [ ] `ASSETS.md` complete. No restricted files in the public repo.

## If it slips
At ~3 owner hours a week, the first thing to slip is owner-made characters. Fallback order:
1. Keep the stand-in VRoid sample for one gender.
2. Ship v0.1 with one chore fully polished instead of three rough ones.
3. Move the web demo to month 2.

Quality beats quantity, because of the "kid-made" anti-goal.
