# Florida Man

BreakGod Studios • Godot 4.3 stable • GDScript • Landscape • Opening chapter prototype

![Palmetto Pines at sunset](art/sunset.png)

## Play

Import `project.godot` in **Godot 4.3 Standard** and press F5. Use New Game, pick a look and move in. Continue loads the last local save. Completing a mission overwrites the single save slot, including when starting a new character. Pause to save manually before returning to the title.

The art in `art/`, drawn characters, terrain, UI and synthesized impact sound are original placeholders. The UI uses Godot’s bundled fallback font. No plugins, accounts or external assets are required.

| Action | Keyboard | Touch |
| --- | --- | --- |
| Walk or steer | WASD | Left stick |
| Sprint / dodge | Shift / Space | Hold Run / tap Dodge |
| Punch or swing | J or left click toward target | Hit |
| Kick / throw held object | K / Q | Kick / Throw |
| Talk, enter, grab, ride or exit | E | Changing action near right thumb |
| Inventory / pause | I / Esc | Bag / Pause |

Use the red mat to leave interiors. In the bag, select an item to use or equip it. Selling pays $2 per unit. A vehicle at zero durability needs one interaction to repair before boarding. Driving the pickup without buying it attracts the sheriff.

### Opening route

1. **Welcome to Florida** — Enter HOME, walk down to the mat, exit and talk to Buck. Follow the gold minimap marker. White marks your location.
2. **Mow Money, Mow Problems** — Interact with the broken mower east of home to repair and board it. Drive east across three golden tufts.
3. **See You Later, Alligator** — Dismount near the southeastern swamp. Pick up the chair, face the gator and swing or throw. If stranded empty-handed, walk up to the gator for a replacement noodle.
4. **Lawn and Order** — Kick the marked fence. Keep away from the sheriff until pursuit expires or walk to the release mat after arrest.
5. **The Trailer Park Champion** — Cross three road markers eastward in 15 seconds, land a hit on Buck and talk to him. Free roaming continues.

Cyan markers indicate errands. Catch the wallet raccoon, drive the mower east from START to FINISH in seven seconds, find the gnome, bring peas to Flo and carry the trolley to the MART door. Orange marks a passing incident. Approach and use Help for respect, or hit the incident to attract police.

## Test

Run from this directory with the 4.3 executable on PATH as `godot`. In the prepared cloud environment substitute `/workspace/tools/florida-godot`.

```sh
godot --headless --editor --quit
godot --headless --quit-after 5
godot --headless -s Test.gd
```

Expect 30 checks and zero failures. Check stderr for engine errors too. Tests use `user://test-park.dat`, separate from `user://park.dat`. They simulate joystick input and driving, place actors at objectives, exercise mission and errand transitions, combat, arrest, respawn, buying, selling, gear, saves and events. They do not validate a continuous unaided playthrough or real device gestures.

For manual QA, play the route above with keyboard and multi-touch separately. Try saving in a room and during pursuit, restarting, then checking Continue and The Florida Times. Verify safe areas and joystick plus simultaneous action presses on physical devices.

## Scope and limitations

- **World** — 12 trailers, three services, a swamp, picnic area, procedural tiles, prop collisions and a reusable interior scene. Rooms share a layout. Some props are decorative. Collision uses simple footprints and vehicles can overlap characters.
- **Residents** — Ten named locals and five pedestrians use timed wandering, conversation, flight, defense and pursuit states. Named memories store the latest important encounter. Routines are short patrols around home, without a full day/night schedule. NPCs can snag on scenery.
- **Combat and law** — Seven props, throws, stamina, knockback, brief impact pauses and a synthesized hit effect. Durability resets when re-equipping a stored prop. One and two stars deploy the sheriff and backup. Stars three through five are reserved only. Jail is a short walk to release.
- **Progression** — Six activity counters drive displayed attributes. Strength affects damage. Respect affects first meetings and prices. Infamy gates the final contest. Other attribute effects and balancing are unfinished. The mower race is a time trial. The championship uses a scripted rival pace.
- **Events and news** — Five timed outdoor vignettes share intervention logic. They pause indoors and have limited simulation. Ten fixed collectible headlines appear in the scrapbook. Separate achievement editions and shareable front pages remain planned.
- **Persistence** — Appearance, money, inventory, gear, skills, XP, relationships, latest memories, criminal record, chapter, errands, papers, vehicle positions and location persist. Continue resumes on foot. Temporary races, NPC positions and active incidents reset. No save migration, corruption recovery or cloud sync yet.
- **Platforms** — Desktop prototype with landscape touch controls. The web export was smoke-tested in Chromium with emulated iPhone and Android touch settings. Physical devices and Safari remain unverified. No native signing or store integration. Only Palmetto Pines is installed. The entitlement flag is a placeholder for a future single unlock. No payments or ads.

## Browser play and GitHub Pages

After deployment, play at https://sambreakgod.github.io/florida-man/. Turn phones sideways when prompted. Browser tabs control device rotation, so the game keeps its landscape layout and prompts in portrait. Touch controls work directly on the canvas. Saves use browser storage.

A repository administrator must open **Settings → Pages → Build and deployment**, then select **GitHub Actions** as the source. Merge the web export pull request to trigger deployment on `main`. If Pages was enabled after merging, open **Actions → Deploy Florida Man to GitHub Pages → Run workflow** and select `main`. The deployment job reports the published URL. Pull requests build and test without deploying.

The committed Web preset uses Godot 4.3 Compatibility without threads, so ordinary static hosting works without cross-origin isolation headers. For local testing, install matching Godot 4.3 export templates and run:

```sh
mkdir -p dist
touch dist/.gdignore
godot --headless --editor --import
godot --headless --export-release Web "$PWD/dist/index.html"
python3 -m http.server 8080 --directory dist
```

Open the local server in a WebGL 2 browser. Linux x86-64 CI installs the verified engine and templates with `scripts/install-web-toolchain.sh`.

## Roadmap

1. Split mission and dispatch logic out of Main.gd. Expand Test.gd with continuous navigation, save migration and device input tests.
2. Add navigation around buildings, richer interiors, unique daily schedules, event outcomes and combat animation frames. Tune races and the camera on phones.
3. Extend dispatch with roadblocks and dogs, tactical units and the Florida Man Task Force. Add achievement editions and newspaper sharing.
4. Build Downtown, the Swamp, Sunburn Beach, Billionaire Boulevard and the theme park. Validate the free chapter independently before introducing a single full-game unlock.
