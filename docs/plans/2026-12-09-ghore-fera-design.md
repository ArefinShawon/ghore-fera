# Ghore Fera — Bangladeshi village life game: design

Date: 2026-12-09
Status: approved by owner (2026-12-09)
Title: **ঘরে ফেরা (Ghore Fera, "coming home")** **[Owner]**
Budget: **$0** **[Owner]** — only free tools, free assets and free tiers. The one unavoidable cost, the Apple Developer fee, is deferred until the owner decides to pay it (§8.3).

Marking used below: **[Owner]** = decided by the project owner. **[Claude's call]** = filled in by Claude; the owner may overrule.

---

## 1. Intent

A cozy 3D mobile game where a Bangladeshi city kid visits their grandparents' village home (nanabari) and lives village life: walking the courtyard, feeding animals, fishing in the pond, picking mangoes, farming paddy and vegetables, and seeing all six seasons (ষড়ঋতু) turn.

**Why it exists:** many Bangladeshi city kids know the village only from short holiday visits. The game should give them the feeling of that visit — calm, warm, alive — in a form that looks and feels like a professional game, not an amateur one. It is a passion and portfolio project for the owner. **[Owner]**

**Quality bar:** Hay Day and Stardew Valley for smooth look and feel; Genshin Impact for anime look and free exploring. **[Owner]** The game takes their *quality level and genre conventions*, never their art, names, characters, UI or music. It must be clearly original.

## 2. Audience

- City kids and teens in Bangladesh, age range up to 18. **[Owner]** Design target 8–18; younger kids can play with a parent. **[Claude's call]**
- Bangla is the default language, English is a switch in settings. **[Owner]**
- Devices: mid-range Android (Redmi Note class), iPhone 11 and newer, plus a web version if possible. **[Owner]**

## 3. Goals, non-goals, anti-goals

**Goals**
- Feels like a professional, polished game: responsive touch, smooth animation, juicy feedback on every action, good sound. **[Owner]**
- Anime/toon-shaded 3D look, third-person, explore the village freely. **[Owner]**
- Shows Bangladeshi village life with all six seasons. **[Owner]**
- Runs well on the target devices (numbers in §8.4).

**Non-goals (not now)**
- Ads, in-app purchases, any monetization. **[Owner]**
- Online features, accounts, chat, multiplayer, analytics, cloud saves. **[Claude's call]** — follows from "no ads/IAP" and the kids audience; fully offline.
- Combat, enemies, climbing, gliding. **[Claude's call]** — cozy game; the owner wanted the anime look and free exploring, not Genshin's combat.
- Open world. The world is one small, dense village. **[Claude's call]**
- Reliable play in phone web browsers (desktop browsers only, see §8.3).

**Anti-goals (it fails even if it technically works when…)**
- It looks or feels like a kid made it: placeholder-looking art mixes, stiff movement, laggy touch, silent actions.
- It punishes the player: no failure states, no dying animals, no rotting crops, no timers that nag. Relaxing first. **[Claude's call]**
- It is stuffed with text. Short lines; icons carry meaning.
- It reads as a copy of Hay Day, Stardew Valley or Genshin Impact.

## 4. The experience

### 4.1 Setting and cast
- Setting: the player's **নানাবাড়ি** (mother's parents' village home). **[Claude's call, owner approved the loop built on it]**
- Player character: **player chooses boy or girl**, enters a name, picks a few outfit colors. **[Owner]** Bangla pronouns (সে, তুমি) are gender-neutral, so nearly all dialogue is shared; only names, outfits and a few lines differ.
- **নানা (grandpa):** fields, crops, pond, fishing.
- **নানি (grandma):** home, kitchen, animals, daily chores, pitha in winter.
- Later slices: a cousin/friend to explore with, the হাট (market) shopkeeper, a boatman. **[Claude's call]**

### 4.2 Core loop (approved by owner)
1. Morning at the বাড়ি: Nani/Nana gives 2–3 small chores (feed chickens, milk the cow, water vegetables).
2. Walk to each chore and do it as a short, satisfying physical action (tap, hold, swipe) — not a menu.
3. Free time: fish in the pond, pick mangoes, chase ducks, find hidden spots (kingfisher, boat by the river, secret mango tree), collect entries for a village scrapbook.
4. Farming: plant crops, they grow over in-game days and seasons, harvest with a strong visual moment (golden paddy wave).
5. হাট (market) day: sell produce; buy seeds, tools, clothes, home decorations.
6. Seasons turn: new crops, events (Nobanno harvest, monsoon fishing, winter date-palm juice), new areas open.

**Long goal:** help the grandparents bring the old farm back to life over one full year of six seasons; this gives the game a soft ending. **[Claude's call, owner approved]**

### 4.3 Content the owner asked for **[Owner]**
Rice paddy, many kinds of vegetables, pond fishing, cows, goats, chickens, ducks, mango trees, all six seasons.

### 4.4 Six seasons **[Claude's call on the per-season content]**
| Season | Look | Activities / events |
|---|---|---|
| গ্রীষ্ম Grishmo (summer) | harsh sun, heat haze | mangoes ripen, picking |
| বর্ষা Borsha (monsoon) | rain, grey-blue sky, full pond | best fishing, plant aman rice, frogs |
| শরৎ Shorot (early autumn) | clear sky, white kash flowers | paddy growing |
| হেমন্ত Hemonto (late autumn) | golden fields | rice harvest, Nobanno moment |
| শীত Sheet (winter) | fog, mustard fields | winter vegetables, date-palm juice, pitha |
| বসন্ত Boshonto (spring) | flowers | kokil song |

Seasons follow in-game days, not the real calendar, so players see all six. **[Claude's call]** Exact days per season and day length are left to the builder; target is that one ~10-minute session feels complete.

## 5. Art direction

- **Style:** anime/toon-shaded 3D (cel shading, clean outlines, soft painted light). **[Owner]**
- **Color:** the village's own colors: paddy green, mustard yellow, monsoon grey-blue, mud-wall ochre, pond teal. Each season has its own grade.
- **One-style rule:** all assets, whatever their source, are passed through the same toon shader, outline and palette so they read as one world. Mixed-looking assets are an anti-goal (§3).
- **Art sources** (no artist on the team; owner + Claude only **[Owner]**):
  - Player characters (boy, girl) and NPCs, including Nani and Nana: made by the owner in **VRoid Studio** (free), exported as VRM. Grandparents are stylized anime-style elders (grey hair, older clothes and posture) so all characters share one style. **[Claude's call]**
  - Character animations: **Mixamo** (free, royalty-free for games), retargeted to the VRM humanoid skeleton. **[Claude's call]**
  - Chore animations Mixamo lacks (scattering feed, watering, casting a line, picking): nearest Mixamo clip adjusted in Godot with scripted bone/IK motion, plus props and particles. No extra tool for the owner. **[Claude's call]**
  - Props, buildings, animals, plants: CC0 packs (e.g. Quaternius, Kenney), free tiers of AI 3D-model tools run by the owner from Claude's prompts (only if their terms allow use in a public game), and simple models Claude builds in code. **[Claude's call]**
- **Licensing:** every third-party asset is listed in `ASSETS.md` with source and license. Only CC0, CC-BY (credited), OFL (fonts) or explicitly royalty-free for games.
- Throwaway style-comparison mockup (2D/iso/low-poly, pre-dates the 3D anime decision): https://claude.ai/artifact/5VE9RLHeKviv4PAK1fNgNL

## 6. Audio **[Owner on content; Claude's call on system and sourcing]**

- **Music:** Bangla folk flute (বাঁশি, bhatiali style). Calm mornings, warm evenings, mood shift per season.
- **Ambience:** birds (doel at dawn, kokil in spring, crows), rain — especially rain on a tin roof — frogs in monsoon, crickets at night, ducks.
- **Animals:** cows mooing, goats, hens; positional (louder as you approach).
- **UI and actions:** a soft sound on every tap and action.
- **System:** music layers by season and time of day; ambience layers crossfade; 3D positional audio.
- **Sourcing ($0 budget):** Claude cannot compose or record. From day one use free libraries whose licenses allow use in games (CC0 preferred, CC-BY credited), each logged in `ASSETS.md`. Optional: the owner records real village sounds on a phone. A paid flute-player recording is out of scope unless the budget changes.

## 7. Controls, UX and UI

- **Orientation:** landscape. **[Claude's call]**
- **Movement:** left-thumb virtual joystick; push further to run.
- **Camera:** right-thumb drag to orbit, pinch to zoom; third-person follow camera.
- **Interaction:** one context button that changes by what's nearby (Feed / Fish / Pick / Talk / Water).
- **Feedback:** every action gets animation + sound + light haptic; rewards fly to the HUD counter.
- **Text:** short dialogue lines in natural, light Bangla; English switch. Chores also shown as icons so non-readers can follow.
- **Tutorial:** no instruction screens; Nani teaches each action the first time it's needed.
- **Fonts:** a Bangla font with correct conjunct (যুক্তবর্ণ) support under OFL, e.g. Hind Siliguri or Noto Sans Bengali. Bangla digits (১২০) in Bangla mode.
- **Settings:** language, music/sound volume, quality preset (§8.4), haptics on/off, text size.

## 8. Technical design

### 8.1 Engine **[Owner: Godot 4]**
- Godot 4, latest stable 4.x at project start; exact version pinned in the repo.
- GDScript.
- Renderers: **Mobile** renderer for Android/iOS; **Compatibility** (WebGL2) for web. Toon shaders must work in both, or the web build uses a simpler variant.
- Bangla text uses Godot's advanced text server (HarfBuzz). Verify conjunct rendering on Android and web in the first week.
- VRM import via the godot-vrm addon. If it doesn't support the pinned Godot version: convert VRM to glTF in Blender (VRM add-on) and import as glTF.

### 8.2 Why Godot (see §10)
Godot scenes and project files are text, so Claude can write, run headless, test and export from the command line with little editor time from the owner, whose time is ~3 hours/week. Bangla shaping works by default. Free, no account.

### 8.3 Platforms and builds
- **Android:** APK for testing on the owner's Redmi; AAB later for Play Store.
- **Web:** desktop browsers (Chrome, Edge, Firefox, Safari on Mac). Smaller slice / lower graphics allowed. Phone browsers: nice if it works, never promised. Expect 30–80 MB first load → proper loading screen with progress.
- **iOS:** no Mac available. **[Owner]** Build on a cloud macOS runner (GitHub Actions, free minutes for the public repo). Installing on a real iPhone needs an Apple Developer account (yearly fee) and an iPhone 11+ via TestFlight. With the $0 budget, iOS work waits until the owner decides to pay that fee; the project stays iOS-ready meanwhile.
- **Store release (later):** a Play Store release aimed at kids must meet Google's Families policy (privacy policy, content rating, target-age declaration). Handled when the owner decides to release, not in month 1. **[Claude's call]**
- **CI:** GitHub Actions builds Android APK and web on each push to main. iOS job added later.

### 8.4 Performance targets
| Device | Target | Default preset |
|---|---|---|
| Redmi Note class (Snapdragon 680 / Helio G-series) | steady 30 fps | Balanced |
| iPhone 11+ | 60 fps | High |
| Desktop browser | 30+ fps | Web (reduced) |

- Quality presets Low / Balanced / High control shadows, draw distance, grass density, rain particles, outline pass.
- The village is split into zones (home, fields, pond, river, market), loaded as needed.
- Performance is tested on a real Redmi in week 1 and on every slice, not at the end.

### 8.5 Saves
- Local only, `user://` save file, versioned format so old saves load after updates. Autosave at day end and on app pause.

### 8.6 Repository
- GitHub: `ArefinShawon/ghore-fera`, **public**. **[Owner]**
- Third-party files whose terms forbid redistributing them raw (Mixamo animations, some AI-tool outputs) are **never committed** to the public repo. They live in a separate private store (e.g. a private GitHub repo) that local builds and CI pull in using a secret. Set up in week 1, before any asset is committed. Exact mechanism left to the builder. **[Claude's call]**
- This design doc lives at `docs/plans/`.
- `ASSETS.md` tracks every third-party asset and license.

## 9. Scope

### 9.1 Week 1 go/no-go spike **[Claude's call, owner agreed to the idea]**
On the owner's Redmi: one toon-shaded VRoid character with Mixamo walk/run, joystick + camera, a small courtyard, Bangla text on screen. If the owner's own characters aren't ready, use a free VRoid sample model as a stand-in. **The owner decides go/no-go** after playing it on the Redmi; Claude reports measured fps. **[Claude's call]**
- **Go:** steady 30 fps at Balanced, Bangla conjuncts correct, movement feels smooth.
- **No-go:** if it can't be fixed within the week, switch to Unity 6 before more is built.

### 9.2 First playable — target ~1 month **[Owner: 1 month, as soon as possible]**
- One area: the নানাবাড়ি courtyard with the home, pond and one small vegetable plot.
- Character select: boy or girl, name, outfit colors.
- Walk, run, camera, context button, haptics.
- Nani gives 3 chores: feed the chickens, water the vegetables, catch a fish. Each is a short physical action with feedback.
- One day cycle in শরৎ, lighting from morning to evening.
- Flute music + ambience (birds, ducks, cow).
- Title screen, settings (language, volume, quality), save/load.
- Bangla UI with English switch.
- Builds: Android APK + desktop web.

### 9.3 Later slices (order to be planned)
Other five seasons with weather; crops growing over days; paddy farming and harvest; mango trees; goats and ducks; market (হাট) with buying and selling; other villagers; scrapbook and hidden spots; home decoration; festivals; the full-year ending; iOS build and store releases.

## 10. Approaches considered

| Option | Strengths | Weaknesses | Result |
|---|---|---|---|
| **Godot 4** | Text-based project → Claude builds and tests from the CLI; Bangla shaping correct by default; free; Android + web export built in | Mobile 3D less proven; fewer ready assets; web uses a simpler renderer; iOS needs a cloud macOS runner | **Chosen by owner** |
| Unity 6 | Most proven mobile 3D for anime games; mature VRM (UniVRM); official toon shader; cloud iOS builds | Bangla shaping needs a third-party fix; editor-heavy workflow uses up owner time; account/licensing; heavier web | Fallback if the week-1 spike fails |
| Unreal | Top visuals | Too heavy for mid-range phones; no web export | Dropped |
| Web engine (Three.js/Babylon) wrapped for phones | Best web story | Weak phone performance and native feel for this kind of 3D | Dropped |

Earlier, a 2D Godot game was discussed (flat, isometric, pixel art). The owner moved to 3D third-person after choosing a walking character and a Genshin-like look.

## 11. Roles and time

- **Owner (~3 hours/week):** install tools; make the boy and girl characters in VRoid (week 1–2), then Nani (by week 3) and Nana (later slice); download Mixamo animations and the asset packs Claude picks; run AI model/music tools when needed; install builds on the Redmi and playtest; give feedback on feel and look.
- **Claude:** all code, shaders, scenes, code-built models, tests, build scripts, CI, asset selection and license tracking.

## 12. Left to the builder
- Project folder structure, scene layout, autoloads, signal patterns.
- Exact toon shader technique (ramp vs step lighting, outline method) within the look in §5.
- Day length and days per season, within the "~10-minute session feels complete" target.
- Test framework choice (e.g. GUT or gdUnit4) and which logic gets unit tests.
- Which CC0 packs to use, subject to the one-style rule and `ASSETS.md`.

## 13. Risks
| Risk | Mitigation |
|---|---|
| Godot mobile 3D too slow on Redmi | Week-1 spike; quality presets; Unity fallback |
| Mixed asset sources look inconsistent ("kid-made" feel) | One toon shader + palette for everything; reject assets that don't fit |
| VRM addon not compatible with pinned Godot | Blender VRM → glTF path |
| Bangla rendering broken on web export | Verify in week 1; ship web with correct font/text server or English-only web fallback |
| Owner time (12 h/month) is the bottleneck | Claude works headless; owner tasks batched and listed per week |
| No Mac for iOS | GitHub Actions macOS runner; Apple Developer account when ready |
