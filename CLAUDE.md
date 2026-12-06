# Godot test projects: notes for Claude

The main project is `260901-fishing-game`: a stylised, cel-shaded 3D fishing game made in Godot 4.7.2. You reel fish in by playing a rhythm minigame that is synced to the overworld music.
This file holds the context that used to live only in Claude's memory on the desktop, so a chat on either machine starts with it.

## Machines and paths

- The repo lives on Google Drive. The same folder is `G:\My Drive\3. Personal\17. Godot test projects\godot_test_projects` on the **laptop** and `H:\My Drive\...` on the **desktop**. Older notes say `H:\`; on the laptop read that as `G:\`.
- The Blender work is in `<Drive>\My Drive\3. Personal\11. Blender\`:
  - town: `2026 11 02 Town\261102_town.blend`
  - shared assets: `Personal Asset Library\{tree,fella,triangle_sign,...}.blend`
  - scripts: `Scripts\blender_cel_props.py`
- On the desktop, Blender 5.3 (the Steam version) can run headless: `C:\Program Files (x86)\Steam\steamapps\common\Blender\blender.exe -b <file> --python x.py`.
- GitHub: `m-msyk/godot_test_projects`. `main` has the town, the 36 fish and the 12 tables (PR #1, 2026-12-06). New work goes on a feature branch and into `main` through a PR. `gh` is not installed, so open PRs by hand from the compare URL.
- Python and Node are not installed on the desktop. Use PowerShell for scripting.

## Uncommitted local work (not on GitHub yet)

- `fish/tables/water_01` to `water_04` are untracked on purpose. They were copied on 2026-12-05 from branch `claude/project-thread-7l3zah` and only use the original 5 fish, so they could be re-rolled from the full roster. Everything else from the old uncommitted list (menu UI fixes, fish_06 to fish_36, the other tables) went into `main` with PR #1.
- Ask before committing. The user reviews first.

## Project origin and things not to "fix"

- The project is built on a reused "office" template. The dialogue, NPC profiles (`characters/npc/profiles/*.dch`) and quests still use the old character names (Perkins, Aylisha, Security, Benebolant), while the scene and node names differ (`security.tscn`, `vicky.tscn`, `researcher_1/2.tscn`, `hatch_41.tscn`). This mismatch is cosmetic and pre-existing.
- **Removed on purpose (2026-09):**
  - the mod and upgrade shop economy (`mods/`, ShopUI, BuildTab)
  - player health: battles are pass/fail, and only the fish has a meter (`ReelProgressComponent`, which fills up to `catch_threshold`)
  - the signature win condition
- The shop NPC, `shop_component.gd` and the `ShopNPC` instance in `b1_lobby` were restored but are **inert**: nothing listens to `shop_open`. A shop needs a new UI and wiring.
- QuestManager, Quest, Objectives and floor-unlock gating were kept on purpose.
- **Known-harmless boot error:** `Unrecognized UID "uid://b84qg6ooebobd"` (the default bus layout). Don't chase it.
- `ScreenFade` (an autoload on layer 128) **must start transparent**. If it starts opaque, a scene run on its own with F6 stays black.

## World scale

- On 2026-11-02 the whole game was rescaled x9 so that **1 unit = 1 m**. The player capsule is r0.45, h1.8. Existing GLBs are instanced at scale 0.9; new Blender rooms are modelled 1 BU = 1 m and instanced at 1.0.
- `default_gravity = 88.2` (9.8 x 9) is **intentional**. Speeds, jump and throw values were scaled x9, and so were the Jolt `sleep_velocity_threshold` (0.27) and `bounce_velocity_threshold` (9.0), so the game feels the same as before the rescale. Don't "fix" gravity without retuning those.
- Props are sized relative to the player, not to real-world sizes (a table is about 1.5 m, a chair about 2 m).

## Camera (Phantom Camera)

- The camera uses the **Phantom Camera** addon (v0.12.1.1, `addons/phantom_camera`, MIT), which works like Unity's Cinemachine. The goal is choreographed, A Short Hike style views rather than a fully player-driven camera.
- **How it works:** there is one real `Camera3D`: `CameraComponent` in `player.tscn`, which is `top_level` and has a `PhantomCameraHost` child. Each authored view is a `PhantomCamera3D`, and the highest `priority` wins. The camera blends to a view using the `tween_resource` of the view it is blending **to**.
- **Free roam:** `FreeRoamPCam` in `player.tscn` has priority 1, Follow Simple and Look At Simple on the player. `camera_component.gd` no longer moves the camera itself. J and K (`camera_rotate_left`/`right`) orbit by rewriting `FreeRoamPCam.follow_offset`. The script finds the node with `@onready $"../FreeRoamPCam"`, because assigning it through an exported slot wouldn't stick in the Inspector.
- **Movement** is relative to the active view: `player.gd` passes `camera.global_rotation.y`, not `orbit_angle`. A possible next step is to hold the old direction during a blend until the stick is released.
- **Camera zones:** instance `world/camera_zone.tscn` (an Area3D with a box and a child `PhantomCamera3D` called `View`) and resize the box. While the player (group `player`) is inside, `View` gets priority 10, and it drops back to 0 on exit. If `View` uses a look-at or follow mode, the player is filled in as the target automatically. Look At None gives a fixed shot, and Look At Simple stays put but watches the player. Town has one example zone.
- **Framing a shot:** the addon's viewfinder dock only previews when the open scene contains the host camera, so it's blank in level scenes. Instead, fly the editor view to the shot, select `View` and use Align Transform with View (Ctrl+Alt+M).
- **Harmless warning:** the addon's `camera_3d_resource.gd.uid` upstream is malformed (`...qiatpcheck`), so each machine generates its own UID for it, and scenes may warn and fall back to the path. Don't chase it.
- The occlusion circle and fishing code read the active `Camera3D`, so they work unchanged.

## Fishing, water and gates

- **Casting:** `components/fishing_component.gd`. E casts `fishing/bobber.tscn` (a RigidBody3D). Water detection happens in `_integrate_forces`, and the surface height comes from the water mesh's AABB top. The bobber then floats, with drag, at `FLOAT_HEIGHT_OFFSET` and bobs upward only.
- **Water:** MeshInstance3Ds in group `"water"`.
  - The Blender material name must start with `water`. `water_inside` gives evenly lit indoor water; `water_outside` gets cloud shadows.
  - Keep water out of the collision exports.
  - Reimport the `.glb` after every re-export.
- **Fish tables:** `FishTable` resources in `fish/tables/`. `world/water_tables.gd` resolves a water's table in this order:
  1. the `fish_table` metadata or Blender custom property (glTF extras)
  2. the water node's own name, so `water_valley` loads `water_valley.tres`
  3. otherwise every species, by `catch_weight`
  - Renaming a water mesh in Blender silently drops its table.
- **Waters:** the real ones so far are `water_valley`, `water_fumoto` and `water_mountain_top` (in the town) and `water_convenience_store`. Their numbering (which one is water 05, 10 and so on) is **not decided yet**. `water_fumoto`'s Blender material may still be `road`, so check that it starts with `water`.
- **Gates:** `world/doorway.gd` (an Area3D plus a spawn marker) loads interiors, and `Doorway.required_flag` locks it. `world/flag_gate.gd` opens when a WorldState flag is set. Dialogic signals `give_fish:<id>` then `set_flag:<flag>` handle fish hand-ins (see `dialogue/example_fish_request.dtl`).
- **Upgrade hooks:** `FishingComponent.luck` and `bite_speed_scale` exist for optional rod and bait upgrades.

## Fish roster

- There are 36 species in `fish/*.tres`, and PlayerData loads every `.tres` in that folder:
  - the 5 originals: sardine, bass, catfish, salmon, tuna
  - the placeholders `fish_06` to `fish_36`, which all use the bass icon for now
- Tiers: 10 common, 12 uncommon, 9 rare, 4 very rare and 1 legendary.
- The legendary is `fish_36`. It has `required_flag = "legendary_clues_found"` and is in `water_12` only.
- `display_scale` is capped at 2.0 so encyclopedia icons stay proportionate.

## Design direction (agreed 2026-11-19)

- **Targets:** about 36 fish, 12 bodies of water, and a legendary fish catchable only in water 12, which you can reach only after gathering enough information. Also 3 save slots (add a save version number) and Steam achievements, including 100% of the encyclopedia, behind an `Achievements` autoload wrapping GodotSteam that does nothing without Steam.
- **Progression is information-based, like Outer Wilds.** There are two gate types:
  1. an NPC tells you where a hidden body of water is
  2. an NPC asks for a fish, and handing it over opens a gate
  - Someone with all the knowledge could finish quickly.
  - Rod and bait upgrades are optional: they raise rare-fish odds and shorten the bite wait.
- **Music and beatmaps:** each zone gets its own beatmap and overworld music. Music is spatial, so not every water gets unique music.
- **Not built yet:**
  - content: fish design, waters, NPCs and dialogue
  - save slots (there is one slot now: `user://savefile.json`)
  - Steam
  - the legendary win condition: `PlayerData.WIN_PERCENTAGE = 0.5` is still the rule (18 of 36), which conflicts with the plan
  - a restyle of the rhythm battle HUD and the mouse cursor

## Controls

- No mouse in the game.
- WASD or the arrow keys move and navigate menus.
- The rhythm lanes are S, D, J and K.
- J and K also orbit the free-roam camera outside battles.
- E fishes and interacts.

## Look and UI

- **Visual style:** flat, desaturated, pastel colours, cel shaded. Lighting should be close to Katamari: light or no light, and shadow only dims slightly or shifts the hue. The ramp colours come from Blender.
- **Grass:** only grass gets the blotchy edges. It also gets MultiMesh tufts (`world/grass_scatter.gd`) that keep away from roads.
- **Clouds:** `CloudShadows` is its own node, added to outdoor scenes only.
- **Occlusion:** when the player is fully hidden for 0.2 s, a consistent see-through circle opens around them (`components/occlusion_reveal_component.gd`, physics layer 20 "occluders").
- **Viewport:** 360x240, scaled 3x with nearest filtering, so pixels stay crisp. **Never antialias**: StyleBoxFlat uses `anti_aliasing = false`.
- **UI panels:** filled, borderless, with a constantly animating wobbly outline (`ui/wobbly_style_box.gd`, Animal Crossing text-box style). No black panels, no white borders, no white text on sage. Colours are in `ui/ui_palette.gd`:
  - `PAPER` (0.93, 0.88, 0.76)
  - `PAPER_DARK` (0.86, 0.79, 0.65), for hover and selected
  - `PAPER_LIGHT` (0.97, 0.94, 0.86), for pop-ups
  - `TEXT` (0.42, 0.18, 0.15)
  - `ACCENT` (0.66, 0.28, 0.18)
  - `MUTED` (0.62, 0.45, 0.38)

## Blender to Godot cel-ramp pipeline

- **Material setup:** materials are Diffuse, then Shader to RGB, then Color Ramp, then Emission. glTF can't carry that, so `blender_cel_props.py` writes `cel_ramp`, `cel_interp`, `cel_steps` and `cel_color` as material custom properties.
- **Export and import:** export with Include > Custom Properties. `assets/materials/cel_shader_import.gd` reads them and feeds `cel_ramp.gdshaderinc`. Set it in the `.glb.import` **Import Script** field, not Root Script. Reimport after any importer change.
- **Linked assets:** materials from the asset library are read-only in the town file, so the props must exist in the library files themselves.
- **Stale libraries:** duplicate library entries (such as `tree.blend.001`) go stale. Reload libraries (Outliner > Blender File > Libraries > Reload), re-run the script, then re-export.
- **Troubleshooting:**
  - Linked assets exporting black means the props are missing or the libraries are stale.
  - Down-facing terrain faces show as see-through in Godot because of back-face culling. Check with the Face Orientation overlay.
- **Tonemap:** Blender uses AgX, and `town.tscn` uses the AgX tonemap (4) to match.
- **Startup:** `town.tscn` is the default scene after the start menu. `convenience_store.tscn` is entered through a Doorway.

## Working notes

- Testing approach used so far: copy the project into a scratch folder under a different project name, run headless `--import`, then run test scenes and render to PNG to check visuals.
- After editing `project.godot`, the user must reopen the project in the editor.
- The user likes short, direct answers and wants to review before anything is committed.
