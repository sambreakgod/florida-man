# Florida Man 0.2 — Trailer Park Chaos

BreakGod Studios • Godot 4.3 stable • GDScript • Landscape • Palmetto Pines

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

Cyan markers indicate errands. Catch the wallet raccoon, drive the mower east from START to FINISH in seven seconds, find the gnome, bring peas to Flo and carry the trolley to the MART door. Orange marks one of 15 rotating encounters. Approach and interact to help, earn cash and respect, and occasionally get supplies or a mower repair. Strike an encounter to cause a disturbance, earn infamy and attract police. Both choices can produce a Florida Times headline. Find those alongside the original mission editions in the pause menu.

A park day lasts six real minutes while playing. The HUD shows park time, and residents change destinations and dialogue by time of day. Break or throw flamingos, cones and coconuts, or open the picnic cooler for a soda and take the cooler with you.

The sheriff responds at one star. At two, patrol officers join in. At three, a roadblock obstructs one lane and a K9 drains stamina while officers try to arrest you. Dodge, break contact until the pursuit clock expires, or serve time and use the release mat.

## Test

Run from this directory with the 4.3 executable on PATH as `godot`. In the prepared cloud environment substitute `/workspace/tools/florida-godot`.

```sh
godot --headless --editor --quit
godot --headless --quit-after 5
godot --headless -s Test.gd
```

Expect 64 checks and zero failures. Check stderr for engine errors too. Tests use `user://test-park.dat`, separate from `user://park.dat`. They simulate joystick input and driving, place actors at objectives, exercise mission and errand transitions, combat, arrest, respawn, buying, selling, gear, saves and events. They do not validate a continuous unaided playthrough or real device gestures.

For manual QA, play the route above with keyboard and multi-touch separately. Try saving in a room and during pursuit, restarting, then checking Continue and The Florida Times. Verify safe areas and joystick plus simultaneous action presses on physical devices.

## Scope and limitations

- **World** — Twelve trailers and three service buildings share a shell with distinct furniture arrangements, palettes and collision. Palmetto Pines remains the playable district.
- **Residents** — Ten named locals have three outdoor schedule destinations and situation-dependent dialogue. The grid planner routes them around solid scenery. Routines remain outdoors so story characters stay accessible.
- **Combat and law** — Eleven props, melee and swept throws, breakable scenery, directional knockback, three impact sounds, sheriff, patrol, K9 and roadblock. Stars four and five are reserved. Durability still resets when re-equipping a stored prop.
- **Progression** — The existing opening chapter, errands and activity counters remain. The mower race is a time trial and the championship uses a scripted rival pace.
- **Events and news** — Fifteen incidents rotate in shuffled order. Headlines use the actual outcome, player name, prop and milestone where applicable. Incidents pause indoors.
- **Persistence** — Existing saves gain defaults for time of day, headlines and broken props. Continue resumes on foot. Temporary races, NPC positions and active incidents reset.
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

- Test on physical iPhone and Android devices and tune safe areas.
- Expand encounter-specific behavior, resident schedules and the newspaper scrapbook.
- Add stronger save recovery and extend patrol behavior before adding more districts.
