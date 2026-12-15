# 03 — Animations, State Machines & Motion Craft Audit

**Agent:** 3 / Opus (`claude-opus-5-5`) · **Scope:** all 14 Noroi clips + all 10 Shilda (keeper) clips, plus the code that drives them.
**Mode:** read-only. No file under `assets/`, `scenes/` or `scripts/` was modified. No PixelLab or gflow credits were spent. Nothing was committed.
**Method:**
- Pixel measurements (PIL) on `assets/characters/noroi_motion/<anim>/NN.png` (96×96 cells) and `assets/characters/keeper_sheet.png` (104×128 cells).
- Line-by-line reads of the controllers.
- Frame-timing arithmetic against the state-machine constants.
- Scratch scripts were kept outside the repo.

**Conventions used below.**
- Noroi:
  - Cell 96×96, `sprite.offset = (0,-44)`, `centered = true`.
  - The feet sit on cell row 91, and the node origin is cell row 92.
  - Cell centre is x = 48.
- Shilda:
  - Cell 104×128, `offset = (0,-59)`, feet row 122, cell centre x = 52.
  - The source art faces right.
- "cx" means the horizontal centre of the opaque bbox. "diff" means the count of pixels that changed between two frames.
- Timings are `frames / fps × 1/speed_scale`. Every frame in `noroi.tres` has `duration = 1.0`.

---

## 0. Verdict in one paragraph

Combat readability is the worst problem, and it is mostly **code timing, not art**:
- Noroi's sword hurts enemies before the sword is swung.
- Shilda's claw hurts Noroi before her claw moves, and from ~30 px beyond where it ends.
- Shilda's charge slides an upright frozen pose for up to 1.4 s.

Separately:
- Locomotion skates: run is 1.45×, while push and carry_run are fully skating.
- The two most important story clips are composites with no new drawing: Shilda's `disappear` (noise confetti with a floating halo) and `human_idle` (observe with the halo erased).
- Noroi's art itself carries the AI-render signature: 750–1 800 colours per frame and ~72 % of pixels changing every idle frame (boil). Shilda's sheet is clean (27 colours).

The fix order is:
1. **Gate hits to frames and lock facing.** Pure code, about one day, biggest perceived-quality win.
2. **Stride-sync locomotion**, code first.
3. **Rebuild** `disappear`, `human_idle`, `soul_cast`, `push`, `carry_*`, and Shilda's `attack`/`dash`.
4. **Requantize Noroi.**

---

## 1. Findings — P0 / P1 / P2

| ID | Sev | Area | Location | Evidence (measured) | Player-visible impact | Fix → spec |
|---|---|---|---|---|---|---|
| P0-1 | **P0** | Noroi attack timing | `scripts/player/player_controller.gd:666`, `:659`, `:275-281` | `attack_area.monitoring = true` is set at frame 0. The strike pose is `attack/03`, shown at t = 0.1875 s (6f@16). The state ends at `ATTACK_TIME` 0.26 s ≈ frame 4.2, so `attack/05` (recover) **never shows**. The combo gate `_attack_timer > ATTACK_TIME*0.45 → return` allows a restart at 0.143 s, **before** f3. Combo hit 3 (0.325 s @ 12.8 fps) also stops at ~f4. | When mashing, enemies take damage while Noroi is still in windup (f1–f2). The strike frame is never seen, and every hit "comes from nothing". The pose pops to idle without recovery. | §3.1, §3.2 |
| P0-2 | **P0** | Shilda claw timing and range | `scripts/keeper/keeper_controller.gd:1051`, `:1056-1060`, `:73` | The windup plays `observe` (no anticipation pose); only an HDR tint `_flash(Color(1.8,0.35,0.4))` (`:1049`) marks it. `_hit_player()` resolves **on the same tick** as `sprite.play("attack")`, i.e. frame 0 of 8f@16. The claw is visibly extended only at f4–f6 (0.25–0.375 s later). bbox max x is 75–76 in observe and 84 at f4–f5, so the visual reach is ≈ 32–34 px from the origin. `CLAW_RANGE = 64`. | Noroi is hurt ~0.25 s before the claw moves, from ~30 px beyond the visible tip. This reads as unfair or a bug. | §3.9 |
| P0-3 | **P0** | Shilda charge | `keeper_controller.gd:1066-1073`, `:1075-1093`, `:73-77` | The windup (0.6 s) plays `observe`. On charge start, `dash` begins (6f@12 = 0.5 s, `loop=false`) at the same moment motion starts at `CHARGE_SPEED` 320. As a result, the crouch frames f1–f3 play **after** she is already moving (inverted anticipation). Travel can last up to `CHARGE_MAX_DIST/CHARGE_SPEED` = 1.44 s, so after 0.5 s she **holds f5**, an upright standing pose (top y 22), while sliding at 320 px/s. f4 is 95 px wide, 8 px from the cell edge. | The signature boss move reads as "a statue on ice". The crouch happens mid-flight. | §3.10 |
| P0-4 | **P0** | Shilda `disappear` | `keeper_sheet.png`, disappear row; `keeper_controller.gd:365-383` | f0 ≈ observe (3.4 % diff), and f1 ≈ observe too. f2: the lower half becomes lilac noise (67 connected components, 56 of them 1–2 px). f3: the whole body is noise, with the **halo still fully intact and floating**. f4: a dust cloud (156 components, 148 tiny, 3 colours). | This is the departure and story beat, and it renders as generic AI dissolve confetti. The floating halo breaks the vanish illusion. Canon: the frozen gothic facility needs a deliberate, authored vanish. | §3.11 |
| P0-5 | **P0** | Locomotion foot-skate | `player_controller.gd:645` + `run`, `push`, `carry_run` art | **run:** the planted foot travels ~26 px over 3 frames ≈ 8.7 px/frame, so at 14 fps it moves 121 px/s against a body speed of `SPEED` 175. The body moves **1.45×** the foot. `speed_scale = clamp(|vx|/SPEED, 0.5, 1.2)` also skates during acceleration, because the 0.5 floor applies below 87 px/s. **push** (105 px/s) and **carry_run** (157.5 px/s): the feet alternate between a wide stance (x 32–42 & 62–73) and a gathered stance (x 47–57) with **zero planted-foot travel**, so they skate 100 %. | Noroi "moonwalks" on every floor. With push and carry, the legs wobble in place while the body glides. | §3.3, matrix rows N2/N12/N14 |
| P1-1 | P1 | Stagger vs attack state | `player_controller.gd:254-258`, `:861-878` | The stagger branch `return`s before the state match and before `_update_anim`. During stagger (0.25 s), `_attack_timer` freezes and **`attack_area.monitoring` stays true**. After stagger, the attack state resumes with its remaining timer while the sprite still shows `hurt`. | Noroi can deal damage while being hit. The hurt pose lingers into the leftover attack time. Verify in game. | §3.1 |
| P1-2 | P1 | Land truncated and sliding | `player_controller.gd:330-331` | `_phase_timer = 0.12` is shorter than the clip (3f@12 = 0.25 s). Only f0 (impact, h 64) and part of f1 (deepest crouch, h 63) show; the **f2 recovery (h 70) never shows**. The sprite then pops to idle (h 74), an 11 px vertical pop. `land` also plays while |vx| is high, so a static crouch slides at 175 px/s. | Every landing "hiccups". Running landings skate in a crouch. | §3.4 |
| P1-3 | P1 | `soul_cast` is reused attack art; wave is off-style | `player_controller.gd:560-575`; `scripts/player/soul_slash_wave.gd:30`, `:41` | Pixel diffs: `soul_cast/00 == attack/00` (0 px) and `soul_cast/03 == attack/05` (0 px). `01/02 ≈ attack/04` (15–50 px), plus an orb. The wave spawns at t = 0, before any release frame. The wave is a smooth `Polygon2D` crescent in `Color(0.78,0.6,1.0,0.85)` (lilac, semi-transparent) and fades through alpha (`:41`). The orb in the cast art is pink-red. In the air, `jump`/`fall` take priority, so the cast pose never shows. | The skill has no identity. The projectile looks like vector UI pasted onto pixel art and clashes with the hand-orb colour. | §3.5 |
| P1-4 | P1 | Dash double smear | `player_controller.gd:424-442`; `dash/02.png` | `dash/02` has a baked crimson streak (h 48, horizontal). On top of it, runtime afterimages appear every 0.035 s, tinted lilac `(0.95,0.9,1.0,0.45)` or `(0.78,0.55,1.0,0.55)`, and fade over 0.28 s. | Two smears in two hues, stacked. This is the "too much VFX" AI look. | §3.6 |
| P1-5 | P1 | Death → corpse pop and float | `scripts/world/corpse.gd:66-69`, `:293`; `scripts/autoload/death_manager.gd:134-165` | `death/04` is prone, 74×19 px (x 9–83), sitting on row 91. The corpse sprite `assets/props/body_echo.png` is a **different drawing**: opaque bbox x 3–60 (57 px wide), y 16–46, 788 colours. With 64×64 centred and `offset (0,-20)`, the lowest opaque pixel ends at local y = −5, so the corpse **floats ≈ 5 px** above the floor ray hit. Verify in game; this assumes scale 1. `record_corpse_at` runs right after `play_death()`. | At respawn the body visibly changes pose, size and palette, and hovers. | §3.7 |
| P1-6 | P1 | Final sequence uses tweens as animation | `scripts/story/final_sequence.gd:254`, `:256`, `:259-260`, `:370`, `:403-411` | Shilda modulate is tweened to HDR `Color(1.35,1.3,1.25)` and **never restored**. Her scale is tweened to `×0.94`, a non-integer scale on pixel art that causes shimmer and resample mush. `set_human_form(true)` hard-swaps the clip at the glow peak. Noroi's "kneel" is a `scale:y ×0.78` squash. Separately, `_update_anim` writes `sprite.scale = _squash` every physics frame (`player_controller.gd:651`), so the squash either fights or is overwritten (verify). X: `play_vanish()` (5f@8 = 0.625 s) runs in parallel with a 1.2 s slide and a 1.2 s alpha tween, giving a double fade. | The ending is the emotional peak, and it is assembled from scale and colour tweens. This reads as placeholder (the file says so at `:7`). | §3.12 |
| P1-7 | P1 | Shilda flip without hysteresis | `keeper_controller.gd:289-290`, `:1054`, `:1129-1132` | `flip_h` follows the player's x every physics frame (except during charge). There is no dead-zone and no lock during windup or attack. | Shilda flickers left/right when Noroi passes under or near her. She can turn mid-claw, so the strike lands on the opposite side. | §3.13 |
| P1-8 | P1 | Combat walk-in-place, walk glide | `keeper_controller.gd:1035-1040`; `walk` row | In the combat idle phase, `walk` always plays, but she only moves when |dx| > `CLAW_RANGE*1.4` = 89.6, so she walks in place. `walk` is 10 fps for both 95 px/s (intervene) and 60 px/s (combat), with no `speed_scale`. The dress hem covers the feet (low cluster x ≈ 23–77), so there are no contact frames. | She marches on the spot, then glides. | §3.14 |
| P1-9 | P1 | Echo replay loses motion data | `corpse.gd:566-610`; `player_controller.gd:913` | A trail sample is `[x, y, anim, flip_h]` every 0.1 s. `_apply_trail_sample` calls `play()` only when the animation name **changes**, so combo restarts and repeated attacks vanish. `speed_scale` is always 1, so the ghost skates more than the player did. Positions are tweened linearly between 0.1 s keys, which reads as floaty. Locked and death periods are not recorded. | The memory echo (the core mechanic) looks mushier than the live player. | §3.8 |
| P1-10 | P1 | Shilda `flower` and `human_idle` are composites | `keeper_sheet.png` rows; `keeper_controller.gd:406-409`, `:587-592` | **flower:** 100 % of its frames are copies of `talk`, `warn` and `grieve` frames; no flower is drawn. A modulate fade does the rest. **human_idle:** identical to `observe` except the halo is erased (plus a 1 px stub); same horns, ribbons, hair and dress, with top y moving 25 → 36. | Two story beats ("she offers a flower", "she becomes human again") have no visual payoff. | matrix S8, S10 |
| P1-11 | P1 | Root and pivot pops | `attack/*`, keeper `grieve` | Noroi attack frames have cx 43–47 vs idle cx ≈ 49, so the root jumps 4–5 px on entry and exit. Shilda `grieve` drifts **11 px left** while kneeling (cx 48.5 → 37.4, h 103 → 69). | Visible "teleport" jitters at state changes. The stunned Shilda slides sideways. | §3.16 |
| P1-12 | P1 | Noroi art not quantized (boil) | all `noroi_motion/*` | 750–1 800 unique colours per frame (idle ≈ 1 150, Shilda sheet 27). Idle frames differ by ~1 100 px each, ≈ 72–73 % of opaque pixels. Run, push and carry show the same full-body re-render. | Shimmering "AI video" texture on a character that should read as hand-pixelled. Noroi also mismatches Shilda's clean palette in the same shot. | §3.15 |
| P1-13 | P1 | `carry_idle` does not carry | `carry_idle/*`; `corpse.gd:22`, `:245-247` | `carry_idle` 0/2/3 ≈ `idle` 0/1/2 (≈ 63 px diff each); the arms are not raised. The corpse hangs at a fixed `CARRY_OFFSET (-3,-50)` with no bob. `carry_run` 1/3 ≈ `run` 2/6 (58 px). | The corpse floats above an idling Noroi. Carry reads as an inventory icon, not weight. Verify the overlay in game. | matrix N13/N14 |
| P2-1 | P2 | HDR modulate as VFX | `keeper_controller.gd:1049`, `:1073`, `:889`, `:927`, `:1158`; `:125` | Flash and charge tints use components > 1, e.g. `(1.8,0.35,0.4)` and `(1.4,0.75,0.8)`. The result depends on the renderer: Compatibility/mobile clamps it, so it posterizes differently on Android vs desktop. | Inconsistent flash on the APK. Saturated tints risk the bible's neon ban. | §3.17 |
| P2-2 | P2 | Non-integer squash | `player_controller.gd:900` (`play_wake` 1.22×0.78), `:651` (`_squash`) | Every frame, `sprite.scale` is lerped to fractional values on nearest-filtered pixel art. | Pixel crawl and uneven pixel widths during squash. | §3.17 |
| P2-3 | P2 | Invisible i-frames | `player_controller.gd:861-878` | The flicker runs 0.25 s, then `_hurt_cooldown` 2.0 s of invulnerability with no visual. The flicker itself uses alpha 0.35, which is semi-transparent. | The player cannot read when they are vulnerable again. | §3.1 |
| P2-4 | P2 | Interact truncated | `player_controller.gd` `INTERACT_POSE_SEC 0.3` | The clip is 4f@12 = 0.333 s, so f3 (≈ idle, 27 px) is cut. Harmless, but the clip and the timer disagree. | Negligible. | matrix N11 |
| P2-5 | P2 | Smear hugs cell edge | `attack/03.png` | The strike smear bbox is x 3–94 (2 px from the 96 edge). | Combo variants or wider smears will clip. | matrix N6 |
| P2-6 | P2 | Orphan pixel | keeper `observe` f0 | A single 1 px orphan at cell (34,58). | Single-pixel speck. | matrix S1 |
| P2-7 | P2 | Hair baked as constant wind | Noroi idle/run; Shilda observe/walk | The hair streams the same way at 0 and at full speed. | Velocity is not expressed. The wind reads as a looped GIF. | matrix cloth columns |
| P2-8 | P2 | Data/doc drift | `data/meta/animations.json`; `keeper.tres` sub_resource ids | `animations.json` is documentation only (the `.tres` files are the source of truth). `keeper.tres` AtlasTexture ids skip 50–57 and 63; there are 69 sub_resources and **no orphans**. Only the numbering is gappy, so this is not a bug. | Docs silently go stale after a rebuild. | §3.18 |
| P2-9 | P2 | Jump/fall clips | `jump/*`, `fall/*` | `jump` f0 is already airborne (feet at row 85); there is no takeoff frame, which is acceptable for responsiveness. `fall` is 3f non-loop, so it holds f2 (h 72) through long falls with no cloth flutter. | A static pose during long drops. | matrix N3/N4 |
| P2-10 | P2 | Run contact heel | `run/00.png`; `player_controller.gd:604` | On contact frame f0 the lowest opaque row is 90, not 91, so the heel floats 1 px on the footstep-SFX frame. | Sub-pixel float on contact. | matrix N2 |

---

## 2. Per-animation Rebuild & Polish Matrix (24 clips)

**Rating:** 1–10. ≥ 7 is shippable; ≤ 3 is slop or broken.
**Verdict:**
- **REBUILD:** redraw from key poses.
- **POLISH:** keep the drawing; fix the listed frames.
- **SHADER_OR_CODE_REPLACE:** the problem lives in code or VFX.
- **MERGE/CLEAN:** dedupe or unify the art.

**Target fps:** the base fps in the `.tres`. "dur" values are per-frame `duration` multipliers in SpriteFrames.

**Hard constraints for every rebuild:**
- 0 semi-transparent pixels.
- Feet on row 91 (Noroi) or row 122 (Shilda).
- Noroi idle height stays ≈ 74 px, because `thematic_canon_audit.gd` sizes enemies against it.
- Noroi's right iris stays red in every frame.
- Palette comes from the bible and is ≤ 32 colours per character.
- Shilda stays 216 cm and Noroi 179 cm.

### 2.1 Noroi (14)

| # | Clip | Now | Rating | Measured defect | Verdict | Target frames @ fps | Key poses → breakdowns | Cloth / hair follow-through rule |
|---|---|---|---|---|---|---|---|---|
| N1 | idle | 4f @8, loop | 4 | Whole-sprite boil: ~1 100 px change per frame (≈ 72 %), ~1 150 colours. Head top bobs 18/17/16/17, which is fine. Feet locked at x 44–63, which is good. | POLISH (requantize + silhouette lock) | 6f @6. dur: f0 = 2.0, f3 = 2.0, rest 1.0 (2-beat breath with holds). | K1 exhale (base) → B rise → K2 inhale top (chest/shoulders +1 px) → hold → B fall → base. **Lower body pixel-identical in all frames.** | Hair tips lag the chest by 1 frame and settle 1 frame after. Coat hem sways 1 px, offset 2 frames from the chest. **No constant wind at rest**: hair hangs. |
| N2 | run | 8f @14, loop | 4 | Stride 8.7 px/frame gives a natural 121 px/s vs 175 px/s, so the body moves 1.45× the planted foot. The speed_scale floor of 0.5 skates during acceleration. f0 contact heel is at row 90 (1 px float). Boil. | **REBUILD** (art) + code stopgap §3.3 | 8f @20 at 175 px/s, with planted-foot travel **8.75 px/frame** (= 175/20). Alternatively keep 14 fps and redraw the stride to 12.5 px/frame. | Contact (f0, f4) → Down (f1, f5: body −1 px, knee bent) → Passing (f2, f6) → Up (f3, f7: body +1 px, toe-off). The contact foot is on row 91 exactly. Arms counter-swing. | Coat hem trails the hip by 2 frames and peaks on Passing. Hair streams back by an amount proportional to `|vx|` (no stream at <40 px/s), with a 1-frame lag on Down→Up. Sword sheath bobs opposite to the body. |
| N3 | jump | 3f @12, non-loop | 5 | f0 is already airborne (feet at row 85, h 69); f1/f2 tuck (h 66/65). ~800 colours. There is no stretch frame. | POLISH | 3f @12. dur: f0 = 0.8 (launch), f1 = 1.0, f2 = hold (loop=false keeps it). | Launch stretch (legs fully extended, +2 px tall, baked; **no scale tween**) → rising tuck → apex pre-pose (knees up, arms out). | Hair and coat **drag downward** during the rise (1–2 px below rest), then go neutral and begin to float on f2. |
| N4 | fall | 3f @12, non-loop | 5 | Holds f2 (legs extended, h 72) for the whole long fall. No secondary motion. | POLISH | 4f @10, **loop = true**: a 2-beat cloth-flutter cycle on the same body pose. Apex transition is covered by jump f2. | Body pose fixed (legs reaching down, arms up 15°). Only the cloth and hair animate. | Hair and coat stream **upward** (inverse gravity) with a 2-frame flutter: tips alternate ±1 px, out of phase with the hem. |
| N5 | land | 3f @12, non-loop | 3 (as played) | Cut at 0.12 s, so f2 never shows and the sprite pops 11 px (h 63 → 74). Plays at full run speed, so the static crouch slides. | SHADER_OR_CODE_REPLACE (§3.4) + POLISH | 3f @20. dur: f0 = 1.0 (0.05 s impact), f1 = 1.4 (0.07 s), f2 = 1.6 (0.08 s) → 0.20 s. Skip entirely when \|vx\| > 40 (go to `run` f0 contact). | Impact (knees bend, torso drops 6 px) → Deepest (torso −9 px, hands forward) → Recover (−4 px) → idle. | Hair and coat continue down **1 frame after** the body stops (overshoot −2 px), then settle back on f2. |
| N6 | attack | 6f @16, non-loop | 4 art / 2 timing | Hitbox live at f0. Strike at f3 (0.1875 s). f5 never shown. Combo restart at 0.143 s hides f3. Root cx 43–47 vs idle 49 (4–5 px pop). Smear bbox x 3–94 (edge). One clip serves all 3 combo hits. | **REBUILD** (re-time + re-root) + code §3.1–3.2 | 5f @20 (0.30 s). dur: f0 = 1.0 anticipation, f1 = 1.2 windup, **f2 = 0.8 STRIKE (active)**, f3 = 1.2 follow-through, f4 = 1.8 recover. Hits 2 and 3 as separate clips (`attack_2`, `attack_3`; needs an audit update, §3.18) or as frame-offset variants (§3.2). | Anticipation (weight back, blade behind the hip, back foot = the idle root x) → Windup (blade overhead) → **Strike** (lunge, blade level, smear arc on THIS frame only, ≤ 2 palette crimsons, keep ≥ 4 px from the cell edge) → Follow (blade low, body forward) → Recover (back to the idle root). | The coat hem whips **opposite** to the blade on Strike and swings back over Follow/Recover (2-frame lag). Hair lags 1 frame, then overshoots forward on Follow. No hair motion on the anticipation frame (the stillness sells the windup). |
| N7 | dash | 3f @16, non-loop | 4 | Baked crimson streak on f2 (h 48, horizontal) plus runtime lilac afterimages: a double smear in two hues. Timing matches `DASH_TIME` 0.18 s. | POLISH + code §3.6 | 3f @16. dur: f0 = 0.6 lean-in, f1 = 1.4 hold body, f2 = 0.9 brake. | Lean-in (torso 30° forward, back foot pushing) → Streak body (horizontal, **no baked streak**; the runtime afterimage provides the smear) → Brake (front foot planted, torso upright). | Hair and coat flatten horizontally **behind** on f1, then snap forward 1 frame after Brake with a +2 px overshoot. |
| N8 | hurt | 2f @10, non-loop | 5 | Only 2 frames, h 74 → 71. Flicker uses alpha 0.35 (semi). The 1.75 s of i-frames have no visual. | POLISH + code §3.1 | 3f @12. dur: f0 = 0.8 snap, f1 = 1.4 hold, f2 = 1.0 recover. | Snap (head and torso jerk away from the hit source, eyes shut; right iris still red if visible) → Hold recoil → Recover to guard. | Hair whips **toward** the hit side 1 frame late. The coat flares on the snap frame only. |
| N9 | death | 5f @10, non-loop | 6 art / 3 continuity | The sequence reads well (h 69 → 52 → 44 → 27 → 19). The last frame (74×19, x 9–83) ≠ the corpse sprite (57 px wide, other pose, 788 colours, floats 5 px). | **MERGE/CLEAN** (§3.7) | 6f @10. dur: last frame = 4.0 (0.4 s hold before the corpse handoff). | Buckle → knees hit → torso folds → impact (1 px bounce) → settle → **final frame = the corpse pose, pixel-identical**. | The coat settles over the body 1–2 frames after impact. Hair spreads on the floor last (the final 2 frames only). |
| N10 | soul_cast | 4f @12, non-loop | 2 | `00 == attack/00`, `03 == attack/05` (0 px), `01/02 ≈ attack/04` (15–50 px), plus an orb. The wave spawns at t = 0. The wave is a lilac vector polygon vs the red orb. Invisible in the air. | **REBUILD** + code §3.5 | 5f @12 (0.42 s). **Release on f2.** dur: f0 = 1.0, f1 = 1.5, f2 = 0.8, f3 = 1.0, f4 = 1.2. | Gather (free hand to chest, orb forms: 3 px → 6 px) → Draw back (shoulder rotates, orb at the hip) → **Release** (arm fully extended, orb leaves: the wave spawns here) → Recoil (−2 px back) → Recover. Must not reuse attack frames. | Hair and coat **lift upward 1–2 px** during Gather (soul pressure), hold on Draw back, drop on Release with 1-frame lag. No wind on Recover. |
| N11 | interact | 4f @12, non-loop | 5 | f3 ≈ idle (27 px). The pose timer is 0.30 s vs clip 0.333 s. | POLISH | 4f @12. dur: f1 = 1.5 hold (touch). Set `INTERACT_POSE_SEC` = clip length. | Reach → **Touch (hold)** → Retract → idle-match. | The sleeve follows the arm with a 1-frame delay. Hair is static. |
| N12 | push | 4f @8, loop | 2 | Lower body shared with carry_run (wide/gathered alternation), **zero planted-foot travel** at 105 px/s, so 100 % skate. The 2-pose wobble is unreadable. The upper body differs from carry_run by only ~700 px. | **REBUILD** | 6f @10, stride **10.5 px/frame** (105/10), loop. | Lean 30° into the object, arms locked straight → Contact (front foot) → Push-off (back leg extended, toe planted) → Passing (hips low). Hips stay ≤ idle −6 px for the whole cycle. | The coat hem **drags behind** (opposite the lean). Hair falls **forward** over the shoulder (gravity, because of the lean) and swings 1 px per step. |
| N13 | carry_idle | 4f @8, loop | 2 | Frames 0/2/3 ≈ idle 0/1/2 (63 px diff each): the arms are not raised. The corpse floats at the fixed `(-3,-50)` with no contact. | **REBUILD** | 4f @6, loop. dur: f0 = 1.5, f2 = 1.5. | Arms up gripping (hands at the corpse contact points, aligned to `CARRY_OFFSET`), knees bent 1–2 px (load), breathing at half the idle amplitude. | The corpse bobs 1 px **down** on the exhale (code-synced, §3.8). Hair hangs pinned; only the tips move 1 px. Coat compressed (no sway). |
| N14 | carry_run | 4f @10, loop | 2 | Frames 1/3 ≈ run 2/6 (58 px). The lower body is push's: zero planted travel at 157.5 px/s, so full skate. The corpse is rigid. | **REBUILD** | 8f @16, stride **9.8 px/frame** (157.5/16), loop. Reuse the rebuilt run legs, with a shorter stride and a lower hip. | Run key poses (Contact, Down, Passing, Up) with a heavier Down (−2 px) and arms locked overhead. | The corpse dips 1 px on Contact frames (0, 4) with a **1-frame lag**. Hair streams less than in run (load slows it). The coat hem bounces on Down frames. |

### 2.2 Shilda / keeper (10)

| # | Clip | Now | Rating | Measured defect | Verdict | Target frames @ fps | Key poses → breakdowns | Cloth / hair follow-through rule |
|---|---|---|---|---|---|---|---|---|
| S1 | observe | 8f @7, loop | 6 | Clean palette (27 colours). A 1 px orphan in f0 at (34,58). Hair baked as constant wind. | POLISH | 8f @7. dur: f0 = 1.5, f4 = 1.5 (two rest beats). | Keep the drawing. Remove the orphan. Reduce the hair stream to "air-current drift" (± 1–2 px). | Ribbons and hair sway on **two overlapping sine phases**: hair lags the ribbons by 2 frames. The dress hem moves only 1 px. The halo is rigid (no wobble). |
| S2 | walk | 8f @10, loop | 3 | The hem hides the feet, so the clip glides. One fps for both 95 and 60 px/s. Plays in place during combat idle. | POLISH + code §3.14 | 8f @10. `speed_scale = |vx| / natural_speed` (measure: one hem-bob per step). | Contact (toe tip 1–2 px visible under the hem, f0/f4) → Down (−1 px) → Passing → Up (+1 px). | The hem swings forward on Passing and lags 2 frames. Hair streams in proportion to velocity, and at 0 velocity the clip is not used (observe). |
| S3 | attack | 8f @16, non-loop | 4 art / 2 timing | Hit at f0. Visual reach only at f4–f6, max x 84 (≈ +8 px over observe, ≈ 32–34 px from origin) vs `CLAW_RANGE` 64. The windup is `observe`. | **REBUILD** + code §3.9 | 10f @16, played **from windup start** (replaces the `observe` windup). dur: f0–f2 = anticipation, sum ≈ 0.45 s = `CLAW_WINDUP`. **f3 = strike (active)**, f4–f5 = extended hold (active), f6–f9 = recover (0.7 s total with holds). | Coil (shoulder raised, claw drawn back behind the hip, weight on the back foot) → **Lunge strike** (arm fully extended so the claw tip is ≥ 56 px from the origin, matching the gameplay reach) → Hold → Retract → observe-match. | Ribbons and hair whip **opposite** to the strike, then catch up 2 frames later. The dress hem flares forward on the lunge. The halo stays locked to the head. |
| S4 | grieve | 8f @6, non-loop | 5 | Drifts 11 px left (cx 48.5 → 37.4) while kneeling (h 103 → 69). Used as the stun pose. | POLISH (re-pivot) | 8f @6. Last frame dur = hold. | Anchor the **knee contact point at x = 52** in all kneeling frames: stand → buckle → knee down → head bows → hands to face. | The dress pools outward 2 frames **after** knee contact. Hair falls forward over the face on the last 2 frames. Ribbons settle last. |
| S5 | talk | 6f @8, loop | 6 | No defect found beyond the global hair-wind. A source for flower (see S8). | POLISH (minor) | 6f @8. | Gesture on f2–f3 only; the rest is a subtle head tilt. | Hair responds to the head tilt with a 1-frame lag. |
| S6 | warn | 6f @8, non-loop | 6 | Fine. A source for flower. The audit requires frame > 0 to advance. | POLISH (minor) | 6f @8. Last frame dur = 1.5. | Raise hand → palm out (hold) → lower. | The sleeve follows the arm with a 1-frame delay. Ribbons lift 1 px on the palm-out frame. |
| S7 | dash | 6f @12, non-loop | 3 (as used) | Crouch frames f1–f3 play **after** motion starts. f5 (upright, top 22) is held while sliding up to 1.44 s. f4 is 95 px wide (8 px from the edge). | **REBUILD / RE-CUT** + code §3.10 | Split: windup 3f (hold the last frame through the 0.6 s `CHARGE_WINDUP`) · loop 2–4f @12 (lunge body, loops during travel) · recover 2f (brake + upright). Either new clip names or frame-index control of one `dash` clip (§3.10). | Windup: crouch low, claw back, hair forward. Loop: torso horizontal, claw leading, **body ≤ 88 px wide**. Recover: heel brake, then upright. | During the loop, hair and ribbons stream horizontally behind with a 2-frame flutter. On recover they whip forward (+3 px overshoot) and settle over 2 frames. |
| S8 | flower | 6f @6, non-loop | 2 | 100 % composed of talk/warn/grieve frames. No flower drawn. A modulate fade does the work. | **REBUILD** (or cut the beat) | 6f @6. Must end into `grieve` (`keeper_anim_audit.gd` expects completion into grieve). | Kneel → hand reaches into the dress → **flower drawn in the hand** (bible palette; a single dried bloom fits the frozen 1927 facility) → offer (hold) → lower → match grieve f0. | The sleeve drapes after the arm with a 1-frame lag. Hair falls forward as she kneels. |
| S9 | disappear | 5f @8, non-loop (0.625 s) | 1 | f0/f1 ≈ observe. f2 lower half is noise (67 comps / 56 tiny). f3 is all noise with the **halo intact and floating**. f4 is dust (156 comps / 148 tiny / 3 colours). | **SHADER_OR_CODE_REPLACE** + authored frames (§3.11) | 5f @8 (≤ 0.70 s, keeping `keeper_anim_audit.gd:119` at 0.75 s green). | f0 observe → f1 head bows, halo **dims one palette step** → f2 silhouette converts to one solid veil colour **from the feet upward** (2×2 ordered dither edge, no noise) → f3 veil column narrows to ⅓ width, halo **breaks into 3 shards** that drop → f4 two or three ≥ 2×2 px ash/petal flakes, rest empty. | **Extremities go first**: ribbon and hair tips lift and dissolve one frame before the body. The dress hem follows. The head and halo go last. |
| S10 | human_idle | 8f @7, loop | 2 (story) | Equals `observe` with the halo erased (diff = halo + a 1 px stub). Same horns, ribbons, hair and dress. No transformation. | **REBUILD** — needs a canon decision | 8f @6, **must stay loop** (audit). | Posture change at minimum: shoulders down, hands clasped, weight on both feet, no hover. What remains of the horns and ribbons in human form must come from `docs/specs/ENEMY_LORE_ART_BIBLE.md` or the user. **Do not invent it.** | **No wind**: hair hangs naturally (wind belonged to the supernatural state). The dress breathes 1 px with the chest. |

**Clips that pass with polish only:** N1, N3, N4, N7, N8, N11, S1, S5, S6 (plus S4 re-pivot).
**Hard rebuilds:** N2, N6, N10, N12, N13, N14, S3, S7, S8, S9, S10.
**Code-only blockers:** N5, plus the timing parts of N6, S3 and S7.

---

## 3. Godot Animation & VFX Upgrade Spec

Line numbers refer to the current `main` (`a4a5e0b`).
- **[code]:** can ship without art.
- **[art]:** needs new frames.
- **[audit]:** an audit script must change in the same PR.

### 3.1 Player hit-frame gating, stagger cleanup, i-frame read [code]
`scripts/player/player_controller.gd`

1. **`:666`:** delete `attack_area.monitoring = true`. Monitoring is now driven by frames only:
   ```gdscript
   const ACTIVE_FRAMES := { &"attack": [3] }   # current art; becomes [2] after the N6 rebuild
   func _ready() -> void:  # add
       sprite.frame_changed.connect(_on_sprite_frame_changed)
   func _on_sprite_frame_changed() -> void:
       var active: Array = ACTIVE_FRAMES.get(sprite.animation, [])
       attack_area.set_deferred("monitoring", _state == &"attack" and sprite.frame in active)
   ```
   `_hit_this_swing` (already cleared at `:665`) keeps each swing to one hit per target.
2. **End of state (`:275-281`):** derive `ATTACK_TIME` from the clip, not from a constant:
   ```gdscript
   func _clip_len(anim: StringName) -> float:
       var sf := sprite.sprite_frames; var t := 0.0
       for i in sf.get_frame_count(anim): t += sf.get_frame_duration(anim, i)
       return t / (sf.get_animation_speed(anim) * maxf(sprite.speed_scale, 0.01))
   ```
   Set `_attack_timer = _clip_len(&"attack")` in `_on_attack`, so the recover frame always shows.
3. **On stagger entry** (`receive_hazard_hit`, `:861-878`): `attack_area.monitoring = false`, and `if _state == &"attack": _state = &"idle"`. This removes the frozen-hitbox case in P1-1.
4. **I-frame read:** replace the alpha 0.35 flicker with a shader flash (§3.17) that blinks every 0.1 s for the **full** `_hurt_cooldown` (2.0 s). The colour stays opaque, so nothing is semi-transparent.

### 3.2 Combo input buffer instead of restart [code; art optional]
At `:659`, the gate `if _state == &"attack" and _attack_timer > ATTACK_TIME * 0.45: return` restarts the clip before the strike. Replace it with a buffer:
```gdscript
var _attack_buffered := false
const CANCEL_FRAME := 4   # first frame AFTER the active frame (current art: 4; rebuilt N6: 3)
# in _on_attack():
if _state == &"attack":
    if sprite.frame < CANCEL_FRAME: _attack_buffered = true; return
# in _on_sprite_frame_changed():
if _attack_buffered and sprite.animation == &"attack" and sprite.frame >= CANCEL_FRAME:
    _attack_buffered = false; _on_attack()
```
Combo variety:
- Without new clip names: hit 2 = `attack` started at `set_frame_and_progress(1, 0)` (skip anticipation); hit 3 = `speed_scale 0.8` plus a 1-frame hitstop.
- With an art rebuild: `attack_2` and `attack_3`. This **requires** updating `NOROI_ANIMS` in `scripts/dev/thematic_canon_audit.gd:29`; the size check is at `:262`.

### 3.3 Stride-synced locomotion [code stopgap now, art later]
At `:645`, replace `clampf(absf(velocity.x) / SPEED, 0.5, 1.2)` with a per-clip natural speed:
```gdscript
## px of planted-foot travel per frame, MEASURED from art (update after each rebuild)
const STRIDE_PX := { &"run": 8.7, &"carry_run": 9.8, &"push": 10.5 }
var base_fps := sprite.sprite_frames.get_animation_speed(sprite.animation)
var natural := STRIDE_PX.get(sprite.animation, 8.7) * base_fps
sprite.speed_scale = clampf(absf(velocity.x) / natural, 0.25, 1.6)
```
- For the current run art this gives 175/121.8 = **1.44** (≈ 20 fps), which removes the skate today.
- `push` and `carry_run` cannot be fixed by code, because their planted travel is 0. They need the N12 and N14 rebuilds.
- **Optional new audit (follow-up):** `scripts/dev/foot_skate_audit.gd`. It finds the lowest-row foot cluster per frame, computes planted-foot Δx between consecutive contact frames, and asserts `|natural − gameplay speed| / gameplay speed < 0.1` for run, carry_run and push.

### 3.4 Land phase [code]
At `:330-331`:
```gdscript
if absf(velocity.x) > 40.0:
    _air_phase = &"none"; sprite.play(&"run"); sprite.set_frame_and_progress(0, 0.0)  # contact frame
else:
    _phase_timer = _clip_len(&"land")   # full impact→recover, no 11 px pop
```
Optionally lock horizontal input acceleration to 50 % during land, so the crouch never slides.

### 3.5 Soul cast release frame and a pixel projectile [code + art]
- **`:560-575`:** do not spawn on input. Set `_pending_soul_wave = true` and spawn it in `_on_sprite_frame_changed` when `sprite.animation == &"soul_cast" and sprite.frame == 2` (the release frame after the N10 rebuild).
  - When airborne, keep the immediate spawn, but force-play `soul_cast` over jump/fall for its length (an action pose beats the air pose in `_update_anim` at `:633-651`).
- **`scripts/player/soul_slash_wave.gd:30`:** remove the `Polygon2D` (`Color(0.78,0.6,1.0,0.85)`). Replace it with an `AnimatedSprite2D` using 4f pixel frames (crescent drawn in Noroi's palette: crimson core, ivory edge, 0 semi-transparent pixels).
- **`:41`:** replace the alpha fade with a frame-stepped dissolve (last 2 frames are the breakup). If a fade is unavoidable, use the dither-threshold shader from §3.11.

### 3.6 Dash smear: one source, one hue [code + art polish]
`:424-442`. Pick **one** smear source:
- **Recommended:** remove the baked streak from `dash/02` (art polish N7), and keep the runtime afterimage.
- The afterimage's `modulate` becomes a solid silhouette shader with `tint = Noroi shadow colour from data/meta/palette.*` and an opacity that steps 1.0 → 0.66 → 0.33 → free (discrete steps, 0.07 s each). This replaces the continuous 0.28 s alpha tween.
- Use one hue for both the normal and the shadow dash. Mark the shadow dash with a 1 px outline colour, not a different tint.

### 3.7 Death → corpse continuity [code + art merge]
- **Art:** `assets/props/body_echo.png` must be the `death/04` pose (or the reverse: `death/` final frame == corpse), pixel-identical in silhouette and palette. Size: 74 px prone length, the same as `death/04`.
- **Float fix, `scripts/world/corpse.gd:66-69`:** the current `offset (0,-20)` leaves the lowest opaque row (46) ending 5 px above the origin. With the current PNG, use `offset = Vector2(0, -15)`. After the art merge, compute the offset from the art (`-(lowest_opaque_row + 1 - h/2)`) rather than hard-coding it. Verify at scale 1.
- **Handoff:** `scripts/autoload/death_manager.gd:134-165` currently calls `record_corpse_at` right after `play_death()`.
  - Show the corpse only after the death clip finishes (`await player.sprite.animation_finished`), so the last death frame and the corpse frame coincide.
  - Or record immediately but keep the corpse hidden until then.

### 3.8 Echo replay fidelity and carry bob [code]
- **Trail sample, `player_controller.gd:913`:** extend it to `[x, y, anim, flip_h, frame, speed_scale]`. Optionally sample at 0.05 s while attacking.
- **`corpse.gd:603` `_apply_trail_sample`:**
  - Restart the clip when `anim` is unchanged but `frame < previous_frame` (this catches combo restarts).
  - Apply `speed_scale`.
- **Linear position tween between keys:** acceptable at 0.05 s; keep `TRANS_LINEAR`.
- **Ghost tint `Color(0.72,0.6,1.0)` (`corpse.gd:582`):** route it through the same echo silhouette shader as §3.6, so ghosts, afterimages and the corpse share one "memory" hue family.
- **Carry bob, `corpse.gd:245-247`:**
  ```gdscript
  global_position = _carrier.global_position + Vector2(CARRY_OFFSET.x * facing, CARRY_OFFSET.y + _carrier.carry_bob_px())
  ```
  `carry_bob_px()` returns `1` on carry_run frames 0 and 4 (delayed one frame) and on carry_idle exhale frames, else `0`. Use integer pixels only.

### 3.9 Shilda claw: frame-gated, range-true, facing-locked [code + art S3]
`scripts/keeper/keeper_controller.gd`:
- **`:1049-1051`, windup:** play `attack` here (the anticipation frames f0–f2 now are the windup), instead of `observe`. Keep the `_show_hint("!")`. Replace `_flash(Color(1.8,0.35,0.4))` with the shader flash (§3.17).
- **`:1056-1060`:** remove the immediate `_hit_player()`. Add:
  ```gdscript
  const CLAW_ACTIVE := [4, 5]          # current art; [3,4,5] after the S3 rebuild
  func _on_sprite_frame_changed() -> void:
      if _combat_phase in [&"claw_windup", &"recover"] and sprite.animation == &"attack" \
         and sprite.frame in CLAW_ACTIVE and not _combat_hit_done:
          if _claw_overlaps_player(): _combat_hit_done = true; _hit_player()
  ```
- **Range:** until S3 is rebuilt, set `CLAW_RANGE` (`:73`) to the visible reach plus the player's half-width (≈ 34 + 8 → **42**). After the rebuild, the art reaches ≥ 56 px, so 64 is fine again. Prefer a `ClawHitbox: Area2D` whose `CollisionPolygon2D` traces the f4–f5 claw, mirrored with `flip_h`.
- **Facing:** `_face_player()` at `:1054` runs every tick of the windup. Call it **once** on windup entry and lock it until `recover` ends (see §3.13).

### 3.10 Shilda charge: anticipation before motion, loop during travel [code now, art S7]
`:1043-1048` (windup entry), `:1066-1093`.
- **Cheap path, no new clip names, no audit churn.** Recommended for the next patch:
  ```gdscript
  # charge_windup entry: sprite.play(&"dash"); sprite.pause(); sprite.frame = 2   # crouch, held 0.6 s
  # charge start (:1071-1072): sprite.frame = 3; sprite.play()                    # lunge frames
  # in _on_sprite_frame_changed: if _combat_phase == &"charge" and sprite.frame == 5: sprite.frame = 3  # loop 3–4 while travelling
  # on stop (:1089-1093 / _wall_impact): sprite.frame = 5                          # upright only at the end
  ```
- **Clean path, with the art rebuild:**
  - Add the clips `charge_windup`, `charge_loop` (loop = true) and `charge_recover`.
  - This **requires** both audits to change together:
    - `KEEPER_ANIMS` at `scripts/dev/thematic_canon_audit.gd:33`, with its size check at `:275`.
    - The exact-10-clip assertion in `scripts/dev/keeper_anim_audit.gd`.
  - Keep `dash` for `_process_intervene` (`:394`).
- **Modulate:** replace `modulate = Color(1.4,0.75,0.8,1)` (`:1073`) with the shader tint (§3.17).
- **Width:** keep the f4/loop body ≤ 88 px wide (it is 95 now) for flip safety in the 104 cell.

### 3.11 Shilda `disappear`: authored veil collapse plus an optional pixel-dissolve shader [art + code]
- **Art (primary):** 5 frames, per the S9 matrix row.
  - 0 semi-transparent pixels and no 1 px confetti: the minimum particle is 2×2.
  - The halo dims, then breaks; it must never float intact over an empty body.
  - Total ≤ 0.70 s at 8 fps, so `keeper_anim_audit.gd:118-120` (invisible after 0.75 s) stays green. If the clip grows, update `create_timer(0.75)` at `:119`/`:127` in the same PR.
- **Shader (optional, for the departure with a background):** a future `res://shaders/veil_dissolve.gdshader` (not created by this audit). It is a `canvas_item` shader with:
  - `uniform float progress : hint_range(0,1)`, and `uniform vec4 region` (the AtlasTexture `region` in texture pixels, set on `frame_changed`).
  - A 4×4 Bayer matrix sampled on `floor(UV * TEXTURE_PIXEL_SIZE⁻¹)`, so the pattern is pixel-snapped.
  - A threshold of `(1 − local_v) * 0.8 + bayer * 0.2 < progress → discard`, which dissolves from the feet upward.
  - A 1 px edge band, `progress − 0.05 < t < progress`, replaced by the bible's veil colour.
  - Output alpha is only 0 or 1.
  - The halo pixels are tagged by colour index and use `progress + 0.15`, so they go last and break rather than float.
- **Code:** `keeper_controller.gd:365-383` (`play_disappear`) is unchanged except that, if the shader is used, it tweens `progress` 0 → 1 over the clip length and then hides.

### 3.12 Final sequence: frames, not tweens [code + art]
`scripts/story/final_sequence.gd`:
- **`:254`:** the HDR `modulate → (1.35,1.3,1.25)` is never restored. Replace it with a shader `glow_mix` (mix toward the bible ivory, clamped ≤ 1.0), and reset it to 0 after `set_human_form`.
- **`:256`:** delete `scale * 0.94`. A non-integer scale on pixel art is never acceptable. If "smaller" matters to the story, draw it in `human_idle` (S10).
- **`:259-260`:** make the hard swap at the glow peak happen behind a 2-frame full-silhouette white-out (shader `glow_mix = 1.0`), so the clip change is masked.
- **`:365-371`:** Noroi's kneel squash `scale:y × 0.78` will either be overwritten by `_update_anim` writing `sprite.scale = _squash` (`player_controller.gd:651`), or the two will fight. Verify whether physics runs during the finale. Replace it with a held pose:
  - Add `func hold_pose(anim: StringName, frame: int)` to the player: it pauses, sets the frame and sets `_input_locked`.
  - Short term, use `land` f1 (the deepest crouch) as the kneel.
  - Long term, add a `kneel` clip, which requires the `NOROI_ANIMS` update in §3.18.
- **`:403-411`:** X's `play_vanish()` (0.625 s) plus a 1.2 s slide plus a 1.2 s alpha fade is a double fade. Drop the alpha tween and let the vanish frames do it. Shorten the slide to the clip length with `EASE_OUT`.
- **`:279`, `:406`:** X's `flip_h` is set from position. This is fine; just keep it consistent with §3.13 (no per-frame flipping).

### 3.13 Facing hysteresis and attack lock (Shilda) [code]
`keeper_controller.gd:289-290`:
```gdscript
const FLIP_DEADZONE := 12.0
var _facing_locked := false   # true from claw_windup/charge_windup entry until recover ends
if not _facing_locked and _player:
    var dx := _player.global_position.x - global_position.x
    if absf(dx) > FLIP_DEADZONE: sprite.flip_h = dx < 0.0
```
Set `_facing_locked = true` at `:1043-1048`, and false where the phase returns to `idle` (`:1098-1104`). Remove the per-tick `_face_player()` at `:1054`.

### 3.14 Combat locomotion (Shilda) [code]
At `:1035-1040`:
- Play `walk` **only** when she actually moves (`absf(dx) > CLAW_RANGE * 1.4`); otherwise play `observe`.
- Set `sprite.speed_scale = 60.0 / 95.0` during combat walking, and `approach_speed / 95.0` in `_process_intervene` (`:386-399`).
- After the S2 polish adds toe contacts, replace 95 with the measured natural speed.

### 3.15 Noroi palette quantization and silhouette lock [art pipeline]
- **Master palette:** ≤ 32 colours, defined in `data/meta/palette.*` (Noroi block). It must include the red right iris, the crimson accents and the coat darks.
- **Remap** every `noroi_motion/*/*.png` to it with nearest-colour matching and **no dithering**. Then hand-fix the face, the iris and the sword edge.
  - Expected result: colours per frame drop from 750–1 800 to ≤ 32.
  - The frame-to-frame diff for idle drops from ~1 100 px to < 150 px (only the breathing pixels).
- **Silhouette lock:** for idle, carry_idle and the hold frames, pixels outside the "moving parts" mask (torso, shoulders, hair tips) must be byte-identical across frames.
- **New audit check (follow-up)** in `thematic_canon_audit.gd`:
  - `unique_colors(noroi frame) ≤ 48`, which allows outline variants.
  - 0 semi-transparent pixels in `noroi_motion`. The rule already exists for the keeper sheet and enemies; extend it to Noroi.

### 3.16 Root / pivot normalization [art]
- **Noroi:** in every clip, the **weight-bearing foot** on ground frames sits at the same x as in idle (cx ≈ 48–49) on the first and last frames. Shift `attack/*` right by 4–5 px; `idle → attack f0` must have a 0 px root delta. Do the same check for soul_cast, interact and hurt.
- **Shilda `grieve`:** anchor the knee contact at x = 52 (removes the 11 px drift).
- **Shilda `dash`:** the windup crouch and the recover upright share the same root x. Travel is done by code, never baked into the cell.

### 3.17 Replace HDR modulate and non-integer scale with shaders and authored frames [code]
- **Shared shader:** one `canvas_item` shader for both characters, `res://shaders/character_fx.gdshader` (future). Uniforms:
  - `flash_color` (a palette colour) and `flash_amount` (0–1, step 0 / 0.5 / 1). Use `mix`, not multiply, so the result is never > 1.
  - `silhouette` (0/1), for afterimages and echoes.
  - `tint_mix` (for the glow in §3.12).
- **Call sites to migrate:**
  - `keeper_controller.gd`: `:125`, `:889`, `:927`, `:1049`, `:1073`, `:1158` (`_flash`).
  - `player_controller.gd`: `:424-442` (afterimage) and the hurt flicker.
  - `final_sequence.gd:254`.
- **Squash:** remove the fractional `sprite.scale` squash/stretch (`player_controller.gd:651`, `:900`). Squash and stretch come from baked frames instead (land f0/f1, jump f0). If a code squash is kept, snap it to whole-pixel offsets of the sprite, never to scale.

### 3.18 Audit and contract changes that must ship with the rebuild [audit]

| Change | File:line | Why |
|---|---|---|
| Clip-name contract for new Noroi clips (`attack_2`, `attack_3`, `kneel`) | `scripts/dev/thematic_canon_audit.gd:29` (`NOROI_ANIMS`), `:262` (size equality) | The size must match exactly, or failures > 0. |
| Clip-name contract for new Shilda clips (`charge_windup`, `charge_loop`, `charge_recover`) | `thematic_canon_audit.gd:33` (`KEEPER_ANIMS`), `:275`; `scripts/dev/keeper_anim_audit.gd` (exact 10-clip check) | Both audits pin exactly 10 keeper clips. |
| Disappear duration | `keeper_anim_audit.gd:119`, `:127` (`create_timer(0.75)`) | The keeper must be invisible 0.75 s after the start, so the clip must be ≤ 0.70 s. |
| `human_idle` must loop and must survive talk/warn/departure; `play_disappear()` returns false while human | `keeper_anim_audit.gd` (human_idle block) | Keep these behaviours in the S10 rebuild. |
| `flower` must complete into `grieve` | `keeper_anim_audit.gd` (flower block) | Keep this in the S8 rebuild. |
| Noroi idle height ≈ 74 px | `thematic_canon_audit.gd` enemy size rules (crawler ≤ 58, warden ≥ 72, whisper 42–68 vs Noroi 74) | Requantize and re-root without changing the idle height. |
| New: hitbox gating test | follow-up `scripts/dev/combat_timing_audit.gd` | Assert `attack_area.monitoring == false` on attack frames ≠ active, and that the keeper does not call `_hit_player()` before `CLAW_ACTIVE[0]`. |
| New: foot-skate test | follow-up `scripts/dev/foot_skate_audit.gd` (§3.3) | Prevents P0-5 from regressing. |
| Docs | `data/meta/animations.json` | Regenerate it from the `.tres` files after the rebuild, or add an audit diff check. It is documentation-only today. |

**Acceptance for any PR from this spec:**
1. `TORIMON_TEST=1 godot --headless --path . --script res://scripts/dev/thematic_canon_audit.gd` reports `failures=0`.
2. `keeper_anim_audit.gd` passes.
3. The `canon-art-critic` review passes against `docs/specs/ENEMY_LORE_ART_BIBLE.md` for every new frame.
4. Before/after capture of run, attack (mash), claw, charge, disappear and the final scene, using the existing capture tooling.
5. Measured numbers are re-reported:
   - Run skate ratio ≤ 1.1.
   - Attack damage frame = the visible strike frame.
   - Claw damage frame = the visible extension frame.
   - Noroi colours per frame ≤ 48.
   - Disappear tiny components (≤ 2 px) = 0.

---

## 4. Recommended order (cost → impact)

1. **Code only, ~1 day, no art, no audit churn:**
   - §3.1 (hitbox gating, stagger cleanup)
   - §3.2 (combo buffer)
   - §3.3 (run speed_scale)
   - §3.4 (land)
   - §3.9 (claw frame-gate, `CLAW_RANGE` 42)
   - §3.10 cheap path (charge frame control)
   - §3.13 (flip hysteresis)
   - §3.14 (combat walk)
   - §3.7 offset fix (−15)

   This fixes P0-1, P0-2, P0-3, the run part of P0-5, and P1-1, P1-2, P1-5 (float), P1-7, P1-8.
2. **Shader pass:** §3.17 (character_fx), §3.6, §3.8 tint, §3.12 glow. This removes all HDR modulate and non-integer scale.
3. **Art rebuild wave A (combat):** N6 attack, S3 claw, S7 charge (with the §3.10 clean path and audit update), N10 soul_cast plus the projectile, N5/N7/N8 polish.
4. **Art rebuild wave B (locomotion):** N2 run, N12 push, N13/N14 carry, S2 walk toes. Then update `STRIDE_PX` with the measured values.
5. **Art rebuild wave C (story; canon decisions needed from the user):** S9 disappear, S10 human_idle, S8 flower, the N9 death/corpse merge, and the final sequence (§3.12).
6. **Noroi requantization (§3.15),** done last over the rebuilt frames so it is not done twice.

**Open questions for the orchestrator / user** (canon, not mine to decide):
- What does Shilda's human form keep from her current silhouette (horns, ribbons, halo)?
- Is the flower beat kept?
- Is a dedicated Noroi `kneel` clip wanted for the finale, or is a held land frame acceptable?
