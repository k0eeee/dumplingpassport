# Dumpling Passport 🥟
### A mixed-reality cooking journey through Poland, Lithuania and the Philippines
 
<img width="1600" height="2240" alt="poster" src="content/poster.png" />
 
**Team:** Patrycja, Saule, Chloe
**Repository:** [github.com/k0eeee/dumplingpassport](https://github.com/k0eeee/dumplingpassport)
 
---
 
## The Idea
 
*Dumpling Passport* is a mixed-reality cooking game for Meta Quest headsets. The player receives a passport and "travels" to three countries, each one of our home countries. Using **passthrough**, the game turns the player's own room into the kitchen: the cooking station appears on their real table, and a virtual window opens onto each country's kitchen, with a guide character, music and sounds from that place. In every kitchen the player learns to make a traditional dumpling with their own hands, and each finished dish earns a stamp in their passport.
 
| Country | Dumpling | Kitchen setting |
|---------|----------|-----------------|
| 🇵🇱 Poland | **Pierogi** (e.g. ruskie, with potato and cheese) | A cosy family kitchen preparing for Wigilia (Christmas Eve) |
| 🇱🇹 Lithuania | **Cepelinai** | A rustic countryside kitchen |
| 🇵🇭 Philippines | **Siomai** | A busy street-food stall |
 
Dumplings exist in almost every culture, which makes them a great way to show how food connects people. The project is personal to us: each kitchen is based on dishes from our own families and backgrounds.
 
---
 
## What Will the Learner Learn?
 
1. **Ingredients:** what goes into each dumpling, and which ingredients are typical of each country
2. **Techniques:** mixing and kneading dough, rolling and cutting it, preparing fillings, and folding and sealing different dumpling shapes
3. **Cooking methods:** boiling, frying and steaming, and how to tell when a dumpling is done
4. **Recipe order:** how to sequence a recipe from raw ingredients to a finished plate
5. **Culture and language:** where each dish comes from, when it is traditionally eaten, the names of key ingredients in Polish, Lithuanian and Filipino, and the similarities and differences between the three dumplings
 
---
 
## How Will They Learn It?
 
Each kitchen follows the same pattern: **show → try → check**. The steps build on each other: making dough, then filling, then folding, then cooking. Each country also gets slightly harder, from the simple pierogi fold to the more delicate siomai pleats.
 
**1. Show: learn mode.** A friendly dumpling guide from each country cheers the player on, with hints, highlighted objects and culture cards for every step. Each ingredient has a floating label with its name in the kitchen's language and English underneath (e.g. onion: *cebula* in Polish, *svogūnas* in Lithuanian, *sibuyas* in Filipino).
 
**2. Try: learning by doing.** The player uses real hand movements rather than button presses. They pick up ingredients, crack eggs, knead and roll dough, press out circles, spoon in the filling and pinch the edges closed. This builds muscle memory of the actual technique, which is much closer to real cooking than clicking through a menu. Because the game is in passthrough, the player stays safely in their own space and can walk between stations placed around the room: the fridge for ingredients, the counter for preparing, and the stove for cooking.
 
**3. Check: feedback, scoring and progression.**
- The game reacts straight away to mistakes: dough that is too dry, a dumpling that bursts because it wasn't sealed, a pot left boiling too long.
- At the end of each dish the player gets a score (out of three stars) and tips for improving.
- *Challenge mode* removes the hints, so the player has to remember the recipe on their own, against a timer.
 
**Culture cards and passport stamps.** Short facts, stories and traditions unlock as the player completes steps and are collected in their passport, giving a sense of progress and a reason to replay.
 
**The final table.** After earning all three stamps, the player can visit the final table: all three dumplings side by side, each with its mascot and a card comparing the dough, filling, shape and how it's cooked.
 
---
 
## Technology and Interaction Libraries
 
| Technology | Purpose |
|------------|---------|
| **Godot Engine 4** | Game engine for building the kitchens and game logic (GDScript) |
| **OpenXR** (built into Godot 4) | Standard for running the game in XR |
| **Meta Quest headset** | Target hardware; the game will be deployed and tested on the Quest |
| **Godot OpenXR Vendors plugin** | Meta-specific support: exporting to Quest, **passthrough** and **hand tracking** |
| **Meta Scene SDK** (via OpenXR Vendors) | Detecting the player's real table and walls so the cooking station is placed on the real table |
| **Godot XR Tools** | Ready-made interactions: picking up objects, snap zones, pointers for menus, physical buttons |
| **Hand tracking / Touch controllers** | Players can cook with tracked hands or with the controllers |
| **Godot physics (Jolt or built-in)** | Realistic behaviour for ingredients, pots and utensils |
| **Git + GitHub** | Version control and collaboration |
| **Hand Pose Detector** | Recognising hand poses (pinch, fist, flat hand) for kneading, folding and sealing dumplings |
 
We will start from [Godó Hands](https://github.com/skooter500/hands), which already has hand tracking, the Hand Pose Detector, OpenXR Vendors and XR Tools set up, and use [Quest:SDG](https://github.com/skooter500/questsdg) as a reference for Scene SDK placement and 3D UI.
 
### Godot systems we plan to use
 
<details>
<summary>Show the Godot systems</summary>
 
| System | What it does in our game |
|--------|--------------------------|
| **Signals** | Tell the game when a step is completed (dough kneaded, dumpling sealed), which unlocks the next step and updates the score |
| **Timers** | Cooking times and cooking states (raw → cooked → burnt) |
| **Tweens** | Smooth animations: dough changing shape, stamps landing in the passport, UI popping in, the dumpling guides hopping and spinning |
| **Particles** | Steam from pots, flour puffs when kneading, sparkles when a step is done well |
| **Shaders** | Dough and dumplings changing colour as they cook or brown |
| **Scene switching** | Moving between the passport menu, the three kitchens and the final table |
| **Reusable scenes** | One `Ingredient`, `Dumpling` and `CookingStation` scene used in all three kitchens, configured per recipe |
 
</details>
 
### Key interactions
 
<details>
<summary>Show the key interactions</summary>
 
- **Grab:** picking up and placing ingredients and tools
- **Gesture:** kneading, rolling, folding and pinching with hand tracking
- **Point and press:** choosing a country in the passport menu and pressing physical buttons on the stove
- **Snap zones:** a dumpling snapping onto the tray, a pot onto the stove
- **Pour and stir:** adding water, flour and fillings
- **Move around the room:** walking between the fridge, counter and stove stations
 
</details>
 
---
 
## Look, Sound and Feel
 
- **Visual style:** a cosy, cute style with rounded shapes and warm colours. We will make our **own models** of the dumplings, ingredients, tools and guide characters, with materials and UI that match the style of our poster.
- **Sound:** spatial sound effects for every main action (boiling, kneading, rolling, chopping, the stamp) and music for each kitchen. Hints are written in English with the key ingredient words in Polish, Lithuanian and Filipino. *(We planned to record voice-over too, but cut it to focus on the cooking interactions.)*
- **Juice:** tweens, particles, glowing highlights and **haptics** (a small vibration when kneading, pinching a seal or landing a stamp) so every interaction feels good.
- **Comfort:** passthrough and no artificial movement to avoid motion sickness, large readable text, objects at real-world scale, and everything within reach. Any asset we don't make ourselves will be credited with a link.
 
---
 
## Testing Plan
 
<details>
<summary>Show the testing plan</summary>
 
- Test each kitchen on the Quest as soon as it is playable, starting with ourselves.
- Test with classmates, friends and family, including people who have never cooked these dishes, and watch where they get stuck.
- Record what we change after each round of testing and include it in the reflection.
 
</details>
 
---
 
## Project Management
 
<details>
<summary>Show how we managed the project</summary>
 
- **Branches:** one feature branch per feature (e.g. `feature/dough-kneading`, `feature/polish-kitchen`), merged into `main` through pull requests.
- **Commits:** 30–40 commits with clear messages, spread evenly across the three of us.
- **Contributing back:** if we fix or improve anything in a starter repo, we will open a pull request for it.
- **Video:** a public YouTube video showing all features, embedded in this README.
 
</details>
 
## Plan and Milestones
 
<details>
<summary>Show our original four-week plan</summary>
 
We have about four weeks, so we build one complete kitchen first and get it on the Quest straight away. The other two kitchens reuse the same scenes with different ingredients, steps, guide and window view, so each new kitchen is mostly content rather than new code.
 
| Week | Milestone |
|------|-----------|
| 1    | Starter project (Godó Hands) running on the Quest in passthrough. Cooking station placed on the real table with the Scene SDK. Reusable `Ingredient`, `Dumpling` and `CookingStation` scenes. Pick up ingredients, fold one pierogi with hand gestures, and boil it. |
| 2    | Recipe step system using signals (each recipe defined as data so kitchens can share it). Guide hints, feedback for mistakes, timers for cooking states, star score and passport stamp. Polish kitchen complete with show → try → check. First test with classmates. |
| 3    | Lithuanian and Filipino kitchens built from the shared scenes. Passport menu and scene switching. Culture cards for all three. Second round of testing, then fixes. |
| 4    | Juice: tweens, particles, haptics, cooking shader. Challenge mode (hints off). Bug fixing on the Quest, README sections, YouTube video and demo practice. |
 
**Minimum version (end of week 2):** one full kitchen (Poland) with show → try → check, scoring and a passport stamp, running on the Quest.
**If time is short:** the second and third kitchens use simpler fold gestures and fewer steps.
 
</details>
 
---
 
## How to Use It
 
**You need:** a Meta Quest 3 / 3S (or Quest Pro) with developer mode on, a USB-C cable, and a table to cook at.
 
**Install** *[Pati/Saule: check these steps]*
1. Open the project in **Godot 4.7** (standard version, not .NET). Install the Android build template (Project → Install Android Build Template) and set the Java and Android SDK paths in Editor Settings → Export → Android.
2. Plug in the Quest, put it on and allow USB debugging.
3. Press the **Remote Deploy** (Android) button at the top right of the Godot editor. The game builds and starts on the headset.
 
**Play**
1. Put the headset on. The game starts on your **passport**, shown in passthrough so you can still see your room.
2. Point at a country's **Visit** button and pinch (or pull the trigger) to enter its kitchen. You stand just in front of the table.
3. Follow the guide's hints: pick up ingredients and tools, then knead, roll, cut, fill, pinch closed and cook your dumpling, one step at a time.
4. Mistakes have consequences: a dumpling you didn't seal bursts in the water, and anything left too long overcooks.
5. Put the finished dumpling on the plate to get up to **three stars**, a tip, a culture card and a **passport stamp**. Press **Passport** to go back and choose the next country. Collect all three stamps, then visit the **final table** to see all three dumplings side by side!

**Controls:** hand tracking (pinch or grab to pick things up) or the Touch controllers (grip to grab).
 
**Testing without a headset:** open `scenes/ui/passport_book.tscn` and press **F6** to flip through the passport with the mouse. For the game systems, open `scenes/test/systems_sandbox.tscn` and press **F6**. Keys are shown on screen (SPACE completes a step, S seals, C puts the dumpling in or out of the pot, L switches to the Lithuanian recipe).
 
## How It Works
 
### Project layout
 
| Folder | What's inside |
|--------|---------------|
| `assets/` | Models, materials, shaders, particle effects, audio and UI theme |
| `art_source/` | Blender source files for every model |
| `data/recipes/` | Recipe data for pierogi, cepelinai and siomai |
| `systems/` | Game logic scripts: recipe, cooking, filling, effects, passport |
| `scenes/` | Kitchens, UI, gameplay objects and test sandboxes |
| `content/` | Kitchen text (hints, tips, culture cards), the colour palette, the poster and the full credits list |
 
### Recipes as data *[Saule: check/expand]*
Each dumpling is a **Recipe** resource in `data/recipes/` made of **RecipeSteps**. Each step has an id, a title, a hint, and optionally a culture card. The recipe also holds the mistake messages and the tips for one, two and three stars. All three kitchens share the same code: adding a kitchen means writing a new recipe file, not new scripts.
 
The **RecipeManager** runs the current recipe. Interaction code tells it what happened with `complete_step(&"roll_dough")` and `report_mistake(&"burst")`, and it emits **signals** (step completed, mistake made, recipe completed) that the rest of the game listens to. Any script can find it with `RecipeManager.find_in(get_tree())`, so nothing depends on fixed node paths.
 
### Scoring and the passport *[Saule: check/expand]*
The **scorer** turns mistakes and time into a **three-star** score. **PassportData** is an autoload that remembers which stamps the player has earned across scenes. The **RecipePresenter** drives the UI: it shows each step's hint, pops up culture cards, fills in the result card and stamps the passport.
 
The **passport book** (`scenes/ui/passport_book.tscn`) is the player's menu: a cover, a stamps page with each country's stars and a **Visit** button, and a culture page whose cards unlock as stamps are earned. It reads PassportData by itself, plays a banner once all three stamps are collected, and has a hints on/off switch for challenge mode. The result card has a **Cook again** button, and a **Passport** button takes the player back from a kitchen.
 
### Cooking
Every dumpling uses our **cooking shader**, which blends between raw, cooked and burnt colours with one value, `cook_amount` (0 → 1 → 2). The **Cookable** script runs a cooking timer and sets `cook_amount` on every cooking material on the dumpling, so pierogi, cepelinai and siomai all cook the same way. Each material is *local to scene*, so every dumpling cooks separately.
 
The **CookingPot** has a water level and turns on its steam, bubbles and boiling sound while it's heated. A **SnapHeatSource** makes the pot boil while it sits in the stove's snap zone, and stop when it's lifted off.
 
### Mistakes
Each kitchen has a "you didn't seal it" version that gets swapped in at the same spot: a **burst pierogi**, **broken cepelinai** (potato not squeezed enough) and an **opened siomai**. Under- and over-cooking come from the shader, and a **SnapStepTrigger** on the plate checks whether the dumpling you serve is cooked properly.
 
### Filling, scooping and prep
The **filling bowl**, **sour cream** and **flour pile** shrink in tweened steps as the player uses them. The **filling spoon** scoops from a bowl and tips a filling blob onto the dough. Ingredients are prepared with tools (knife, peeler, cracking an egg on a bowl's rim), which swaps them into chopped, peeled or cracked versions. Each kitchen has an empty **mixing bowl** whose contents grow as ingredients go in.
 
### Language labels and guides
Every starting ingredient has an **IngredientLabel**: a floating name that asks the RecipeManager which country's recipe is running and shows the word in Polish, Lithuanian or Filipino with English underneath. The same onion says *cebula*, *svogūnas* or *sibuyas* depending on the kitchen. Each kitchen also has a **dumpling guide** (a 2D cut-out in the poster style) that turns to face the player, bobs, hops on every new step, shakes "no" on a mistake and spins when the dish is done, all by listening to the RecipeManager's signals.
 
### Interactions
Everything the player picks up is an **XR Tools pickable**: the model sits inside an `XRToolsPickable` with a simple box or sphere collision shape (cylinders jittered on the tabletop once gravity was on, so we swapped them for boxes). Saule's systems scenes (cooking pot, cookable dumplings, filling bowl, spoon, flour) go *inside* the pickable, so her scripts still find them. Fixed things like the chopping board are static bodies, so dropped ingredients land on them.

**Snap zones** handle placing things: the pot (or steamer) snaps onto the burner, where Saule's `SnapHeatSource` makes it boil, and the dumpling snaps onto the plate, where `SnapStepTrigger` completes the *serve* step and checks how well it's cooked. Each snap zone only accepts its own group (`pot`, `pierogi`, `cepelinai`, `siomai`), so the wrong object can't snap in.

The cooking steps all use one reusable script, **`StepTouchTrigger`** (`interactions/step_touch_trigger.gd`). It's an `Area3D` that completes a recipe step when something from a chosen group touches it, and only counts while that step is the current one, so the player has to follow the recipe in order. Each trigger is set up in the Inspector:
- **Step Id** – which step it completes (`make_dough`, `grate_potatoes`, `pleat`…)
- **Toucher Group** – what counts: the player's fingertip (`finger_tip`) or a tool (`rolling_pin`, `glass`, `grater`, `cloth`, `spoon`…)
- **Touches Needed / Hold Seconds** – e.g. knead with 5 touches, hold the rolling pin on the dough for 1 second
- **Action** – *Scoop* (fill the spoon), *Tip Filling* (drop the filling on the dough), *Seal* (seal the dumpling so it won't burst), *Add Ingredient* (an ingredient drops into a mixing bowl and fills it). With *Scoop Only When Full* on, the spoon can only scoop once every ingredient is in
- **Hide / Show / Reveal When Done** – swaps the model as the dish changes, so one object goes through the whole recipe: in Poland the dough ball becomes a sheet, a circle, a half-folded pierogi and finally the real cookable pierogi
- **Flour Puff / Water Drip** – effects on every touch
- **Required Pose** – the hand has to make a gesture from the Hand Pose Detector while touching: kneading needs a **Fist**, and sealing, shaping and pleating need an **Index Pinch**
- **Haptics** – the controller gives a short buzz on every counted touch

A small **`CookWatcher`** script listens to the dumpling's `Cookable`: when it's cooked it completes the *boil*, *simmer* or *steam* step, and if an unsealed dumpling bursts it reports the *burst* mistake.

Every trigger talks to the game through the RecipeManager (`complete_step`, `report_mistake`), so the interactions don't need to know anything about scoring, UI or sound.

### Look and feel
- **Toon shading** on every material, with colours taken from our poster (`content/PALETTE.md`), so all three kitchens match.
- **Shaders** add detail without textures: bamboo slats and grain, stainless steel grater holes, woven linen, wet grated potato shreds and a gingham tablecloth in each country's stamp colour.
- **Particles** for steam, bubbles, flour, sparkles, water drips and confetti, and **tweens** for the stars popping in and the stamp thumping down.
- **UI** is made of 2D scenes with one shared theme (Fredoka and Nunito fonts, cream panels, raspberry buttons), shown in VR on XR Tools' Viewport2Din3D panels.
 
## What We Built Ourselves
 
**Chloe – look and sound**
- **3D models (Blender):** pierogi, burst pierogi, cepelinai, broken cepelinai, siomai, opened siomai, pot, stove, plate, spoon, glass (dough cutter), rolling pin, filling bowl, bamboo steamer (basket and lid), box grater, squeezing cloth, knife, chopping board, peeler, slotted spoon, water jug, egg shells, table, tablecloths for each kitchen, half-folded pierogi, and ingredients (potato, cheese, onion, flour, egg, shrimp, carrot)
- **Prepared ingredients and props:** chopped, peeled, cracked and mashed versions of the ingredients, dough sheets and circles, fillings, toppings, wrappers, dipping sauce and mixing bowls
- **Shaders:** cooking (raw → cooked → burnt), onion colour gradient, bamboo slats and wall, grater holes, skimmer holes, linen, grated potato, gingham
- **Particles:** steam, boiling bubbles, flour puff, sparkle, water drip, confetti
- **UI:** theme from our poster, the passport book (cover, stamps page with stars and Visit buttons, culture-card page, hints switch, all-stamps banner), star score, country stamps, result card with Cook again, Passport button, timer badge, hint bubble, culture card, star and heart icons
- **Language labels:** floating ingredient names that switch between Polish, Lithuanian and Filipino with the kitchen
- **Dumpling guides:** 2D pierogi, cepelinai and siomai mascots and the script that makes them react to the recipe
- **Poster:** original design, updated for cepelinai
- **Sound:** audio buses, sound effects (including the steamer's steam), music for each kitchen, the final table's fanfare and song, sounds on the pot, stars and stamp
- **Content:** colour palette, kitchen text and culture cards for all three kitchens, siomai recipe data, credits list
- **App icon:** the three dumplings in a passport stamp, set up for the Quest
- **Kitchen extras:** table and chopping board collision, Lithuanian meat filling, the spirgai dish, the pink plate and grey spoons
- **Art sandboxes** for each kitchen
- **Fixes:** made two XR Tools scripts load in Godot 4.7, stopped Godot's .import files showing as changed (.gitattributes), renamed the Quest app from the Godó Hands starter
- **Final table:** the end scene with all three dumplings, their mascots and comparison cards, and the passport button that opens it
 
**Saule – game systems** *[Saule: check/expand]*
- Recipe step system: `Recipe` / `RecipeStep` resources, `RecipeManager` with signals, pierogi and cepelinai recipes
- Cooking: `Cookable` (raw / cooked / burnt timer with burst swap) and `CookingPot` (water level, steam, bubbles, boil sound)
- Filling: scoopable bowl, filling spoon, flour pile and stock that shrink in tweened steps
- Three-star scoring, `PassportData` autoload, `RecipePresenter` driving all the UI on VR panels, `EffectSpawner`
- Snap helpers (`SnapHeatSource`, `SnapStepTrigger`) and the keyboard systems test bench
 
**Patrycja – interactions and kitchens**
- **All three kitchen scenes** (Poland, Lithuania, Philippines), built from the Godó Hands starter: table layout, game systems, mascots and pointer in each
- **`StepTouchTrigger`** – one reusable script for every cooking step (touch, hold, scoop, tip filling, seal, add ingredient, model swaps, flour and water effects)
- **`CookWatcher`** – completes the boil / simmer / steam step when the dumpling is cooked and reports a burst
- **Pickables** for every ingredient and tool, with collision shapes sized to Chloe's models
- **Snap zones** for the burner and plate in each kitchen, using Saule's snap helpers
- **One-object recipes:** the dough ball (Poland), potato (Lithuania) and wrapper (Philippines) that change step by step into the finished dumpling
- **Siomai extras:** the mixing bowl ingredients drop into, a cookable siomai and a steamer that cooks like the pot
- **Hand gestures and haptics:** fist to knead, pinch to seal, shape and pleat, with a controller buzz on each touch
- **Physics fixes:** turned on gravity, swapped cylinders for boxes, moved everything in from the table edges, stopped held objects colliding with the hand
 
## What We Borrowed
 
- **Starter kit and addons:** [Godó Hands](https://github.com/skooter500/hands) by Bryan Duggan, [Godot XR Tools](https://github.com/GodotVR/godot-xr-tools), [Godot OpenXR Vendors](https://github.com/GodotVR/godot_openxr_vendors), [Hand Pose Detector](https://github.com/Malcolm-Nixon/GodotXRHandPoseDetector) and [Debug Draw 3D](https://github.com/DmitriySalnikov/godot_debug_draw_3d) (all MIT). We fixed two XR Tools scripts so they load in Godot 4.7.
- **Fonts:** [Fredoka](https://fonts.google.com/specimen/Fredoka) and [Nunito](https://fonts.google.com/specimen/Nunito) from Google Fonts (SIL Open Font License).
- **Sound effects and music:** 12 sound effects and the Lithuanian and Philippine music from [Freesound](https://freesound.org) (CC0); the Polish music, Chopin's Mazurka Op. 7 No. 1 played by Christoph Zbinden, from [IMSLP](https://imslp.org) (CC BY 4.0); and the final table's fanfare and song, "Lively Meadow" by [Matthew Pablo](http://www.matthewpablo.com), from [OpenGameArt](https://opengameart.org/node/21325) (CC-BY 3.0).
 
**Full list with every author, licence and link:** [content/credits.md](content/credits.md)


## Video
 
*[Video coming soon.]*
 
## Reflection
 
*[To be completed: what we learned, what went well, and what we would do differently.]*
 
---
 
## Team
 
| Name     | What they did | Country |
|----------|---------------|---------|
| Patrycja | **Interactions and kitchens:** built all three kitchen scenes; XR Tools pickables and snap zones; the `StepTouchTrigger` and `CookWatcher` scripts that turn touches into recipe steps; the one-object recipes (dough ball, potato, wrapper); physics and grabbing fixes | 🇵🇱 Poland – Pierogi |
| Saule    | **Game systems:** recipe step system and signals, cooking and the pot, scoring, passport data, the presenter that drives the UI, game flow and scene switching from the passport, pinch-to-click pointing, challenge mode, and testing on the Quest | 🇱🇹 Lithuania – Cepelinai |
| Chloe    | **Look and sound:** every 3D model, shaders, particles, the UI and passport book, language labels, dumpling guides, the poster, the final table, sound effects and music, and the kitchen text and credits | 🇵🇭 Philippines – Siomai |

Each of us brought the dumpling from our own country: its recipe steps, culture card and the ingredient words in our language. We worked through feature branches and pull requests, and split the work by area (interactions, systems, art), so each of us owned a part of every kitchen.
