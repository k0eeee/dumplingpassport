# Dumpling Passport 🥟
### A mixed-reality cooking journey through Poland, Lithuania and the Philippines
 
<img width="1600" height="2240" alt="poster" src="content/poster.png" />
 
**Team:**

| Name | Student number | Class group |
|------|----------------|-------------|
| Patrycja Palka | C23472222 | TU858-4 |
| Saule Stancikaite | C23405722 | TU858-4 |
| Chloe Vegiga | C23444496 | TU858-4 |

**Video:** [Watch on YouTube](https://www.youtube.com/watch?v=vkc8lwByecg)

**Repository:** [github.com/k0eeee/dumplingpassport](https://github.com/k0eeee/dumplingpassport)
 
---
 
## The Idea
 
*Dumpling Passport* is a mixed-reality cooking game for Meta Quest headsets. The player receives a passport and "travels" to three countries, each one of our home countries. Using **passthrough**, the player stays in their own room: a cooking table appears in front of them, with a dumpling guide, music and sounds from that country, and a settings panel lets them match the table's height and distance to their real table. In every kitchen the player learns to make a traditional dumpling with their own hands, and each finished dish earns a stamp in their passport.
 
| Country | Dumpling | Inspired by |
|---------|----------|-----------------|
| 🇵🇱 Poland | **Pierogi** (e.g. ruskie, with potato and cheese) | A cosy family kitchen preparing for Wigilia (Christmas Eve) |
| 🇱🇹 Lithuania | **Cepelinai** | A rustic countryside kitchen |
| 🇵🇭 Philippines | **Siomai** | A busy street-food stall |
 
Dumplings exist in almost every culture, which makes them a great way to show how food connects people. The project is personal to us: each kitchen is based on dishes from our own families and backgrounds.
 
---
 
## What Will the Learner Learn?
 
1. **Ingredients:** what goes into each dumpling, and which ingredients are typical of each country
2. **Techniques:** mixing and kneading dough, rolling and cutting it, preparing fillings, and folding and sealing different dumpling shapes
3. **Cooking methods:** boiling, simmering and steaming, and how to tell when a dumpling is done
4. **Recipe order:** how to sequence a recipe from raw ingredients to a finished plate
5. **Culture and language:** where each dish comes from, when it is traditionally eaten, the names of key ingredients in Polish, Lithuanian and Filipino, and the similarities and differences between the three dumplings
 
---
 
## How Will They Learn It?
 
Each kitchen follows the same pattern: **show → try → check**. The steps build on each other: making dough, then filling, then folding, then cooking. Each country also gets slightly harder, from the simple pierogi fold to the more delicate siomai pleats.
 
**1. Show: learn mode.** A friendly dumpling guide from each country cheers the player on, with hints, highlighted objects and culture cards for every step. Each ingredient has a floating label with its name in the kitchen's language and English underneath (e.g. onion: *cebula* in Polish, *svogūnas* in Lithuanian, *sibuyas* in Filipino).
 
**2. Try: learning by doing.** The player uses real hand movements rather than button presses. They pick up ingredients, make a fist to knead the dough, roll it out, press out circles with a glass, grate and squeeze potatoes, spoon in the filling and pinch the edges closed. This builds muscle memory of the actual technique, which is much closer to real cooking than clicking through a menu. Because the game is in passthrough, the player stays safely in their own space, standing at one table with everything within reach.
 
**3. Check: feedback, scoring and progression.**
- The game reacts straight away to mistakes: a dumpling that bursts because it wasn't sealed, potato that wasn't squeezed dry, a dumpling served raw or left cooking too long.
- At the end of each dish the player gets a score (out of three stars) and a tip that matches their biggest mistake.
- *Challenge mode* removes the hints, so the player has to remember the recipe on their own, against a timer.
 
**Culture cards and passport stamps.** Short facts, stories and traditions unlock as the player completes steps and are collected in their passport, giving a sense of progress and a reason to replay.
 
**The final table.** After earning all three stamps, the player can visit the final table: all three dumplings side by side, each with its mascot and a card comparing the dough, filling, shape and how it's cooked.
 
---
 
## Technology and Interaction Libraries
 
| Technology | Purpose |
|------------|---------|
| **Godot Engine 4** | Game engine for building the kitchens and game logic (GDScript) |
| **OpenXR** (built into Godot 4) | Standard for running the game in XR |
| **Meta Quest headset** | Target hardware; the game is deployed and tested on the Quest |
| **Godot OpenXR Vendors plugin** | Meta-specific support: exporting to Quest, **passthrough** and **hand tracking** |
| **Meta Scene SDK** (via OpenXR Vendors) | Planned for placing the cooking station on the player's real table. We didn't get to it, so a table settings panel lets the player line the virtual table up with their real one instead |
| **Godot XR Tools** | Ready-made interactions: picking up objects, snap zones, pointers for menus, physical buttons |
| **Hand tracking / Touch controllers** | Players can cook with tracked hands or with the controllers |
| **Godot physics** | Realistic behaviour for ingredients, pots and utensils |
| **Git + GitHub** | Version control and collaboration |
| **Hand Pose Detector** | Recognising hand poses (pinch, fist, flat hand) for kneading, folding and sealing dumplings |
 
We started from [Godó Hands](https://github.com/skooter500/hands), which already had hand tracking, the Hand Pose Detector, OpenXR Vendors and XR Tools set up. We planned to use [Quest:SDG](https://github.com/skooter500/questsdg) as a reference for Scene SDK placement.
 
### Godot systems we used
 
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
| **Reusable scenes** | Shared pickables (rolling pin, pot, spoons, steamer), effects and UI used in all three kitchens, with each recipe set up as data |
 
</details>
 
### Key interactions
 
<details>
<summary>Show the key interactions</summary>
 
- **Grab:** picking up and placing ingredients and tools
- **Gesture:** kneading with a fist, pinching and pleating to seal, with hand tracking or the controllers
- **Touch:** rolling, cutting, scooping and grating by touching the tool to the ingredient
- **Point and pinch:** the passport menu, table settings and the Put items back button
- **Snap and rest:** dumplings onto the plate, the siomai into the steamer and the lid on top
 
</details>
 
---
 
## Look, Sound and Feel
 
- **Visual style:** a cosy, cute style with rounded shapes and warm colours. We made our **own models** of the dumplings, ingredients, tools and guide characters, with materials and UI that matched the style of our poster.
- **Sound:** spatial sound effects for every main action (boiling, kneading, rolling, chopping, the stamp) and music for each kitchen. Hints are written in English with the key ingredient words in Polish, Lithuanian and Filipino. *(We planned to record voice-over too, but cut it to focus on the cooking interactions.)*
- **Juice:** tweens, particles, bobbing arrows over the things each step needs, and **haptics** (a small buzz on the controller for every counted touch while kneading, pinching or pleating, and when picking something up) so every interaction feels good.
- **Comfort:** passthrough and no artificial movement to avoid motion sickness, large readable text, objects at real-world scale, and everything within reach. Every asset we didn't make is credited with a link in What We Borrowed.
 
---
 
## Testing
 
We tested each kitchen on the Quest as soon as it was playable, and kept a list of everything that went wrong. Each round of testing changed the game:
 
| What we found on the headset | What we changed |
|---|---|
| Things clipped into the table, the chopping board and each other | Everything on a surface was lifted 0.5–1 cm, and the table and chopping board got deeper collision boxes |
| Round things (flour, pot, bowl) vibrated and crept across the table once gravity was on | Swapped cylinder collision shapes for boxes, and fixed an egg whose collision shape was 25 cm wide |
| Grabbing smacked things around instead of picking them up | The hands' own fingertip bodies were colliding with whatever they held, so we turned their collision off |
| Things fell off the table and couldn't be reached | Invisible walls around the table, and a **Put items back** button |
| Hands dropped out of tracking at table height | A **table settings panel** to change the table's height and distance |
| Siomai fell through the steamer, and the plate didn't always register the dish | Thicker steamer floor and wrappers, and a fixed plate trigger |
| Dumplings burnt almost as soon as they were cooked | Slower, more forgiving cooking: 30 s from raw to cooked and 45 s from cooked to burnt (90 s for siomai) |
| The result card gave the wrong advice ("pinch tighter" for an overcooked dumpling) | The tip now matches the mistake |
| Pale colours (plates, spoons) washed out to white under the bright light | Stronger colours, picked by checking in the kitchen instead of the colour picker |
| A burst dumpling meant you couldn't finish the recipe | A burst skips ahead to the cooking step, capped at one star |

We also had a first-time VR player (Saule's mum, who had never used a headset) try the game. At first she felt a bit lost: the hand gestures were new, and it took her a moment to work out where everything was around the table. Pinching to use the menus and making a full fist to hold things were the hardest parts at first, but she got the hang of them quickly. She said the hints and arrows helped her follow each step, and she found it fun! :)
 
<details>
<summary>Show our original testing plan</summary>
 
- Test each kitchen on the Quest as soon as it is playable, starting with ourselves.
- Test with classmates, friends and family, including people who have never cooked these dishes, and watch where they get stuck.
- Record what we change after each round of testing and include it in the reflection.
 
</details>
 
---
 
## Project Management
 
- **Branches and pull requests:** every feature and fix was built on its own branch (e.g. `feature/final-table`, `fix/stamp-hearts`) and merged into `main` through a pull request, 60 in total.
- **Commits:** over 300 commits on `main`, roughly 130 from Chloe, 95 from Patrycja and 90 from Saule (counting merges).
- **Who owns what:** each of us owned an area (art and sound, interactions and kitchens, game systems), and we only edited scenes we'd made ourselves. When a change needed someone else's file, we asked them or sent them the exact settings, to avoid merge conflicts.
- **Keeping in sync:** regular update emails with what was merged, what was waiting, and a to-do list for each of us.
- **Video:** a public YouTube video showing all features, embedded in this README.
 

## Plan and Milestones

Our proposal is The Idea, What Will the Learner Learn?, How Will They Learn It? and Technology sections above, plus the original plan below.
 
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
 
**Install**
1. Open the project in **Godot 4.7** (standard version, not .NET). Set up Android exporting as described in Godot's docs: install a Java JDK and the Android SDK, then set their paths in **Editor Settings → Export → Android**. Install the Android build template (**Project → Install Android Build Template**). The OpenXR Vendors plugin is already in the project.
2. Turn on developer mode for the Quest (in the Meta Horizon app), plug it in with the USB-C cable, put it on and allow USB debugging.
3. Press the **Remote Deploy** (Android) button at the top right of the Godot editor. The game builds and starts on the headset. After that it's installed as **Dumpling Passport** (with our dumpling icon) under **Library → Unknown Sources**.
 
**Play**
1. Put the headset on. The game starts on your **passport**, shown in passthrough so you can still see your room.
2. Point at a country's **Visit** button and pinch (or pull the trigger) to enter its kitchen. You stand just in front of the table. If it's too high, low, near or far, change it on the **Table settings** panel. The **Hints** switch in the passport turns on challenge mode (no hints or arrows, and a timer).
3. Follow the guide's hints and the bobbing arrows: pick up ingredients and tools, then knead (make a fist), roll, cut, fill, pinch closed (thumb and index finger) and cook your dumpling, one step at a time. If something falls off the table, press **Put items back**.
4. Mistakes have consequences: a dumpling you didn't seal bursts in the water, and anything left too long overcooks.
5. Put the finished dumpling on the plate to get up to **three stars**, a tip, a culture card and a **passport stamp**. Press **Passport** to go back and choose the next country. Collect all three stamps, then visit the **final table** to see all three dumplings side by side!
 
**Controls:** hand tracking (grab to pick things up, make a fist or pinch for the gesture steps) or the Touch controllers (grip to grab; grip counts as a fist and the trigger as a pinch).
 
**Testing without a headset:** press **F5** to run the game, then **1**, **2** or **3** to open Poland, Lithuania or the Philippines, and **Esc** to go back to the passport (the passport's buttons need the VR pointer). Open any kitchen or `scenes/kitchens/final_table.tscn` and press **F6** to run just that scene. `scenes/ui/passport_book.tscn` with **F6** lets you flip through the passport with the mouse. For the game systems, open `scenes/test/systems_sandbox.tscn` and press **F6**; keys are shown on screen (SPACE completes a step, S seals, C puts the dumpling in or out of the pot, L switches to the Lithuanian recipe).
 
## How It Works
 
### Project layout
 
| Folder | What's inside |
|--------|---------------|
| `assets/` | Models, materials, shaders, particle effects, audio and UI theme |
| `art_source/` | Blender source files for every model |
| `data/recipes/` | Recipe data for pierogi, cepelinai and siomai |
| `systems/` | Game logic scripts: recipe, cooking, filling, effects, passport, game flow, audio |
| `interactions/` | The scripts that turn touches into recipe steps (`StepTouchTrigger`, `CookWatcher`, `LayFlat`) |
| `tools/` | Editor helpers, e.g. lifting everything on a table 0.5 cm |
| `scenes/` | The start screen, kitchens, final table, UI, gameplay objects and test sandboxes |
| `content/` | Kitchen text (hints, tips, culture cards), the colour palette, the poster and the full credits list |
 
### Recipes as data
Each dumpling is a **Recipe** resource in `data/recipes/` made of **RecipeSteps**. Each step has an id, a title, a hint, a **highlight** list (the objects a bobbing arrow points at in learn mode), and optionally a culture card. The recipe also holds its country, a par time for scoring, the mistake messages and the tips for one, two and three stars. All three kitchens share the same code: adding a kitchen means writing a new recipe file, not new scripts.
 
The **RecipeManager** runs the current recipe. Interaction code tells it what happened with `complete_step(&"roll_dough")` and `report_mistake(&"burst")`, and it emits **signals** (step completed, mistake made, recipe completed) that the rest of the game listens to. Any script can find it with `RecipeManager.find_in(get_tree())`, so nothing depends on fixed node paths.
 
### Scoring and the passport
The **scorer** turns mistakes and time into a **three-star** score. It starts at 100 and takes off points for each mistake (30 for a burst or opened dumpling, 25 for overcooked, undercooked or potato not squeezed) and up to 20 for taking longer than the recipe's par time: 85 or more is three stars, 60 or more is two. Some mistakes also **cap** the stars: a burst or opened dumpling gets at most one star, an overcooked one at most two, and both together get no stars and no stamp. The result card's tip matches the mistake, so an overcooked dumpling gets cooking advice rather than "pinch tighter". **PassportData** is an autoload that remembers which stamps the player has earned across scenes. The **RecipePresenter** drives the UI: it shows each step's hint, pops up culture cards, fills in the result card and stamps the passport.
 
The **passport book** (`scenes/ui/passport_book.tscn`) is the player's menu: a cover, a stamps page with each country's stars and a **Visit** button, and a culture page whose cards unlock as stamps are earned. It reads PassportData by itself, plays a banner once all three stamps are collected, and has a hints on/off switch for challenge mode. The result card has a **Cook again** button, and a **Passport** button takes the player back from a kitchen.
 
### Cooking
Every dumpling uses our **cooking shader**, which blends between raw, cooked and burnt colours with one value, `cook_amount` (0 → 1 → 2). The **Cookable** script runs a cooking timer and sets `cook_amount` on every cooking material on the dumpling, so pierogi, cepelinai and siomai all cook the same way. Going from raw to cooked takes **30 seconds** and from cooked to burnt **45 seconds** (siomai get **90 seconds**, as steaming is gentler), which leaves a generous "just right" window. Each material is *local to scene*, so every dumpling cooks separately.
 
The **CookingPot** has a water level and turns on its steam, bubbles and boiling sound while it's heated. A **SnapHeatSource** makes the pot boil while it sits in the stove's snap zone, and stop when it's lifted off. The bamboo steamer uses the same script, with a steam sound instead of the boil.
 
### Mistakes
Each kitchen has a "you didn't seal it" version that gets swapped in at the same spot: a **burst pierogi**, **broken cepelinai** (potato not squeezed enough) and an **opened siomai**. A burst doesn't end the game: the recipe skips ahead to the cooking step, so the player can still cook and serve it (for one star at most). The **SnapStepTrigger** on the plate checks how well the dumpling is cooked when it's served: a burnt one is reported as overcooked, and a raw one is handed back so the player can cook it longer.
 
### Filling, scooping and prep
The **filling bowl**, **sour cream** and **flour pile** shrink in tweened steps as the player uses them. The **filling spoon** scoops from a bowl and tips a filling blob onto the dough. Each kitchen has an empty bowl whose contents grow as ingredients go in: in Poland the potato, cheese and onion have to go in before the spoon can scoop, and in the Philippines the pork, shrimp, carrot, onion and egg go into the mixing bowl. (We modelled chopped, peeled and cracked versions of the ingredients and wrote a `SwapOnHit` script for preparing them with a knife or peeler, but ran out of time to make it a recipe step.)
 
### Language labels and guides
Every starting ingredient has an **IngredientLabel**: a floating name that asks the RecipeManager which country's recipe is running and shows the word in Polish, Lithuanian or Filipino with English underneath. The same onion says *cebula*, *svogūnas* or *sibuyas* depending on the kitchen. Each kitchen also has a **dumpling guide** (a 2D cut-out in the poster style) that turns to face the player, bobs, hops on every new step, shakes "no" on a mistake and spins when the dish is done, all by listening to the RecipeManager's signals.
 
### Game flow and comfort
**GameFlow** is an autoload that moves the player between the start screen (the passport book) and the kitchens, and remembers settings across scenes, like the Hints switch and the table position. Every scene in `scenes/kitchens/` is treated as a kitchen: the player is stood just in front of the table (again after a Meta-button recentre), the pointer is added, and Esc goes back to the passport on the desktop.
 
Each kitchen's **GameSystems** scene adds the helpers that keep it comfortable: a **table settings panel** to raise, lower, move the table closer or reset it; **table walls**, low invisible walls round the table that stop things being knocked off but never block the hands; an **item resetter** behind the **Put items back** button; and a **step highlighter** that floats a bobbing arrow over each object the current step needs (hidden in challenge mode). In challenge mode the **timer badge** shows the time since the dish started, turning red once it's over the recipe's par time.
 
**ControllerGesture** lets the Touch controllers do the gesture steps: the grip counts as a **Fist** and the trigger as an **Index Pinch**, the same way the tracked hands report them. **Sfx** plays one-shot sounds from the spot where something happened.
 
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
 
A small **`CookWatcher`** script listens to the dumpling's `Cookable`: when it's cooked it completes the *boil*, *simmer* or *steam* step, and if an unsealed dumpling bursts it reports the *burst* mistake and skips ahead to the cooking step.
 
A few more scripts cover the steps a touch can't:
- **`StepRestTrigger`** completes a step once something has *stayed* in an area for a moment, even if it was already there when the step started: the lid resting on the steamer, the siomai sitting in the steamer, and the toyo and kalamansi held over the plate.
- **`SlottedSpoon`** lets the player fish a cooking pierogi or cepelinai out of the water: hold the spoon's bowl around it and it rides on the spoon, then tip it or hold it over the plate to let go.
- **`LayFlat`** makes the dough settle flat on the board every time the player lets go of it, so it never ends up on its side.
 
Every trigger talks to the game through the RecipeManager (`complete_step`, `report_mistake`), so the interactions don't need to know anything about scoring, UI or sound.
 
### Look and feel
- **Toon shading** on every material, with colours taken from our poster (`content/PALETTE.md`), so all three kitchens match.
- **Shaders** add detail without textures: bamboo slats and grain, stainless steel grater holes, woven linen, wet grated potato shreds and a gingham tablecloth in each country's stamp colour.
- **Particles** for steam, bubbles, flour, sparkles, water drips and confetti, and **tweens** for the stars popping in and the stamp thumping down.
- The kitchens are brightly lit, so pale colours wash out to white. The plate, spoons and potatoes use stronger colours than first planned so the dumplings and tools stand out.
- **UI** is made of 2D scenes with one shared theme (Fredoka and Nunito fonts, cream panels, raspberry buttons), shown in VR on XR Tools' Viewport2Din3D panels.
 
## What We Built Ourselves
 
**Chloe – look and sound**
- **Project setup:** set up the repository and the Godot project from the Godó Hands starter (`.gitignore`, Blender import off, Android build template, audio buses), fixed two XR Tools scripts so they load in Godot 4.7, added `.gitattributes` so `.import` files stop showing as changed, renamed the Quest app to Dumpling Passport and made its icon
- **3D models (Blender):** every dumpling (pierogi, cepelinai and siomai, plus their burst, broken, opened and half-folded versions), the cooking equipment (pot, stove, plate, spoons, glass, rolling pin, bowls, bamboo steamer, grater, cloth, knife, chopping board, peeler, water jug), the ingredients and their prepared versions, and the table and tablecloths, all at real-world scale with sources in `art_source/`
- **Materials and shaders:** toon materials in our palette, and shaders for cooking (raw → cooked → burnt), the onion gradient, bamboo, grater and skimmer holes, linen, grated potato and gingham
- **Particles:** steam, boiling bubbles, flour puff, sparkle, water drip and confetti
- **UI:** one theme from our poster; the passport book (cover, stamps page with stars and Visit buttons, culture cards that unlock with stamps, hints switch, all-stamps banner and final table button); the star score, stamps, result card, hint bubble, culture card, Passport button, timer badge and icons
- **Language labels and guides:** floating ingredient names in Polish, Lithuanian and Filipino with English underneath, and 2D dumpling mascots that face the player and react to the recipe
- **The final table:** the end scene with all three dumplings, their mascots and comparison cards, confetti, a fanfare and celebration music
- **Sound:** sound effects for every main action, music for each kitchen and the final table, the pot's boil and the steamer's steam
- **Content and documentation:** the colour palette, kitchen text and culture cards, the first siomai recipe data, the credits list, README sections, and Patrycja's poster updated when we switched the Lithuanian dish from koldūnai to cepelinai (so it was less like pierogi), with the new mascots
- **Polish after testing:** table and chopping board collision, the pink plate and grey spoons so they don't wash out, the Lithuanian meat filling and spirgai dish, the tablecloths and music in each kitchen, and the stamp hearts' colours
- **Teamwork:** about 130 commits (counting merges) through feature branches and pull requests, art sandboxes for each kitchen, and update emails with what was merged and what each of us needed
 
**Saule – game systems**
- **Recipe step system:** `Recipe` / `RecipeStep` resources and the `RecipeManager` with signals (step started, step completed, mistake made, recipe completed), and recipe data for pierogi ruskie, cepelinai and siomai (building on Chloe's first siomai version), with hints, culture cards, mistake messages and star tips
- **Game flow:** the `GameFlow` autoload and scene switching between the passport, the three kitchens and the final table, the start and calibration screen, the Cook again and Passport buttons, and challenge mode (hints off, with a timer)
- **Scoring and the passport:** `RecipeScorer` (a 100-point score with penalties for mistakes and time, three-star thresholds, and star caps: a burst or opened dumpling gets at most 1 star, an overcooked one at most 2, both get 0 stars and no stamp), the `PassportData` autoload for stamps and best stars, `RecipePresenter` driving the hint bubble, culture cards and result card on the VR panels, and result-card tips that match the mistake
- **Cooking:** `Cookable` (raw, cooked and burnt timing, the burst swap to the broken model, undercooked and overcooked mistakes), `CookingPot` (water level, steam, bubbles, boil sound, snap zones that keep cooking), and the cooking timings tuned on the Quest
- **Serving and finishing rules:** `SnapStepTrigger` on each plate (completes the serve step, reports overcooked, hands raw dumplings back to cook more), `CookWatcher` completing the cook step when cooked or burnt, and a burst dumpling skipping ahead to the cooking step so the game can always be finished
- **Siomai and steamer steps:** siomai snapping into the steamer and cooking there, the steamer lid, and the toyo and kalamansi garnish steps, using the `StepRestTrigger` script (completes a step when something is held or rests in a spot)
- **Slotted spoon and filling:** `SlottedSpoon` lifts cooking pierogi and cepelinai out of the water onto the plate; the scoopable bowl, filling spoon, flour pile and stock shrink in tweened steps; and the Poland filling highlights
- **Step help and comfort:** `StepHighlighter` (an arrow on the object the current step needs), `EffectSpawner` (sparkles and flour puffs), the table settings panel, table walls and the Put items back button
- **Input and hands:** controller support next to hand tracking, the controller buttons mapped to hand gestures, and pinch-to-click pointing
- **Lithuania:** the cepelinai kitchen's recipe flow, meat filling bowl and spirgai
- **Polish after testing:** repeated testing on the Quest, physics and clipping fixes (table and board heights, dough and wrapper lying flat via `LayFlat`), merge-conflict fixes in the kitchen scenes, and the keyboard systems test bench
- **Teamwork:** about 90 commits (counting merges) through feature branches and pull requests, and update emails with test results and to-do lists for each of us
 
**Patrycja – kitchens and interactions**
- **Planning:** wrote the project proposal README, made the original poster, and kept a task checklist for the kitchens and interactions, updated after every team update
- **The three kitchens:** built the Poland, Lithuania and Philippines scenes, placing every ingredient, tool, bowl, plate, pot, stove and chopping board, with snap zones (pot onto the stove, dumplings onto the plate) and step triggers
- **Interactable objects:** the dough ball, cepelinai potato, siomai wrapper, cookable siomai, siomai mixing bowl, steamer and pot pickables, and the Lithuanian pork filling and spirgai dish set up in the kitchen
- **`StepTouchTrigger`:** one reusable script for every hands-on step (knead, roll, cut, fill, seal, shape, pleat), set up in the Inspector without new code. It counts touches or a held touch, only reacts to the right toucher during the right step, scoops, tips filling, seals, adds ingredients to a bowl, swaps models as the dough changes shape, can need a fist or pinch, buzzes the controller, plays flour and water effects, and can keep things hidden until a step is done
- **`CookWatcher` and `LayFlat`:** completing the boil, simmer or steam step and reporting a burst dumpling; the dough and siomai wrapper settling flat when the player lets go
- **Recipe gameplay:** Poland's dough only appears once flour, egg and water are on the chopping board, and the filling bowl starts empty until potato, cheese and onion go in
- **Hand gestures and haptics:** a fist to knead and a pinch to seal, shape and pleat, with a controller buzz on each touch (later mapped to the controller buttons by Saule)
- **Physics and grabbing:** gravity on, boxes instead of cylinders, locked rotation on round items, spawn heights, held objects no longer colliding with the hand, the egg's oversized collision, the wrapper sinking, triggers that follow their pickable, and the controller pointer
- **Polish after testing:** moved everything in from the table edges, removed the duplicate board collisions, floated the dough and wrapper 1 cm and lifted everything 0.5 cm with the `raise_on_table` tool, moved the Poland mascot, and investigated the escaping siomai and the cepelinai serve step
- **Documentation:** the Interactions section, her What We Built list, the Play steps and the Team table
- **Audio:** picked the Polish kitchen music, Chopin's Mazurka in B♭ major, Op. 7 No. 1 (the recording in the game is Christoph Zbinden's)
- **Teamwork:** 94 commits through feature branches and pull requests, team update emails, task splits, and test lists for the Quest sessions
 
## Classes and Assets

| Class / asset | Source |
|---------------|--------|
| `systems/recipe/` – Recipe, RecipeStep, RecipeManager, RecipeScorer, RecipeResult, RecipePresenter | Self-written (Saule) |
| `systems/cooking/` – Cookable, CookingPot | Self-written (Saule) |
| `systems/filling/` – FillingBowl, FillingSpoon, FlourPile, Stock | Self-written (Saule) |
| `systems/flow/` – GameFlow, ControllerGesture, ItemResetter, TableWalls | Self-written (Saule) |
| `systems/glue/` – SnapStepTrigger, SnapHeatSource, StepRestTrigger, SlottedSpoon, IngredientCollector, SwapOnHit | Self-written (Saule) |
| `systems/effects/` – EffectSpawner, StepHighlighter; `systems/audio/sfx.gd`; `systems/passport/passport_data.gd` | Self-written (Saule) |
| `scenes/start/start_screen.gd`, `scenes/ui/calibration_panel.gd`, `scenes/test/systems_sandbox.gd` | Self-written (Saule) |
| `interactions/step_touch_trigger.gd` | Self-written (Patrycja, with additions by Saule) |
| `interactions/cook_watcher.gd` | Self-written (Saule and Patrycja) |
| `interactions/lay_flat.gd`, `tools/raise_on_table.gd` | Self-written (Patrycja) |
| `scenes/ui/` – passport_book.gd, stamp.gd, star_score.gd, ingredient_label.gd, mascot.gd | Self-written (Chloe) |
| `scenes/kitchens/final_table.gd` | Self-written (Chloe) |
| `assets/shaders/` – cooking, onion, bamboo, gingham, linen, grater and skimmer holes, grated potato | Self-written (Chloe) |
| Kitchen scenes (`scenes/kitchens/`) and pickables (`scenes/interactables/`) | Self-made (Patrycja) |
| 3D models (`assets/models/`, sources in `art_source/`), materials, particles, UI theme, icons, mascots | Self-made (Chloe) |
| Recipe data (`data/recipes/`) | Self-written (Saule, siomai first version by Chloe) |
| `hands/` scripts and `assets/wireframe-material.gdshader` | From [Godó Hands](https://github.com/skooter500/hands) |
| `addons/godot-xr-tools` | From [Godot XR Tools](https://github.com/GodotVR/godot-xr-tools), two scripts modified by us for Godot 4.7 |
| `addons/` – OpenXR Vendors, Hand Pose Detector, Debug Draw 3D | From the links in What We Borrowed |
| Fonts, sound effects and music | From the sources in What We Borrowed and `content/credits.md` |

## What We Borrowed (References)
 
- **Starter kit and addons:** [Godó Hands](https://github.com/skooter500/hands) by Bryan Duggan, [Godot XR Tools](https://github.com/GodotVR/godot-xr-tools), [Godot OpenXR Vendors](https://github.com/GodotVR/godot_openxr_vendors), [Hand Pose Detector](https://github.com/Malcolm-Nixon/GodotXRHandPoseDetector) and [Debug Draw 3D](https://github.com/DmitriySalnikov/godot_debug_draw_3d) (all MIT). We fixed two XR Tools scripts so they load in Godot 4.7.
- **Fonts:** [Fredoka](https://fonts.google.com/specimen/Fredoka) and [Nunito](https://fonts.google.com/specimen/Nunito) from Google Fonts (SIL Open Font License).
- **Sound effects and music:** 12 sound effects and the Lithuanian and Philippine music from [Freesound](https://freesound.org) (CC0); the Polish music, Chopin's Mazurka Op. 7 No. 1 played by Christoph Zbinden, from [IMSLP](https://imslp.org) (CC BY 4.0); and the final table's fanfare and song, "Lively Meadow" by [Matthew Pablo](http://www.matthewpablo.com), from [OpenGameArt](https://opengameart.org/node/21325) (CC-BY 3.0).
 
**Full list with every author, licence and link:** [content/credits.md](content/credits.md)
 
 
## Video
 
[![Dumpling Passport video](https://img.youtube.com/vi/vkc8lwByecg/0.jpg)](https://www.youtube.com/watch?v=vkc8lwByecg)
 
## Reflection

### What we learned
- **Designing for hands, not buttons.** Real gestures (a fist to knead, a pinch to seal) make cooking feel like cooking, but every interaction needs generous timing and clear feedback (arrows, sparkles, haptics) or players get stuck.
- **Data-driven design in Godot.** Keeping recipes as resources and connecting everything through signals meant interactions, scoring, UI and sound never needed to know about each other.
- **Working as a team in Git.** Feature branches and pull requests kept main working, and we learned to split work by file ownership, not just by feature.
- **Testing on the real device.** The headset showed problems the editor never did: physics, lighting, reach and hand tracking.

### What we're most proud of
- **One shared recipe system for all three kitchens.** Each dumpling is a recipe file, so the second and third kitchens were mostly new content rather than new code.
- **One reusable script for every cooking step.** `StepTouchTrigger` handles kneading, rolling, cutting, scooping, sealing and more, set up in the Inspector instead of written again for each step.
- **Each of us owning a country and an area.** We each brought our own family's dumpling, its words and its culture card, and owned one part of every kitchen (art and sound, interactions, systems), so we rarely got in each other's way.
- **A consistent look.** One palette, one toon style and one UI theme taken from our poster made the three kitchens feel like one game.
 
### What was hard
- **Merge conflicts in kitchen scenes.** Godot scene files are big text files, and two people changing the same kitchen at once caused conflicts and lost changes (the Lithuanian meat bowl once ended up on the floor after a merge).
- **Physics.** Things clipped into the table, jittered, fell through thin collision shapes or got knocked off by our own hands, and each fix needed another headset test.
- **Tuning on the headset.** Cooking times, colours, text sizes and hand tracking all felt different on the Quest than in the editor, and only one of us had the headset.
 
### What we cut and why
- **Voice-over** in Polish, Lithuanian and Filipino, to focus on the cooking interactions.
- **The ingredient quiz and speech input**, which would have needed new systems late in the project.
- **Placing the station on the real table with the Scene SDK.** The table settings panel was quicker and works in any room.
- **Preparing ingredients with tools** (chopping, peeling, cracking the egg): the models and the swap script exist, but wiring them into every recipe didn't fit in the time.
- **A pot of water under the bamboo steamer.** Real siomai are steamed over boiling water; ours sits straight on the burner, which kept the step simple but isn't how it's really done.
 
### What we'd do differently
- **Smaller pull requests**, merged more often, so conflicts stay small.
- **Test on the headset earlier and more often**, especially physics and colours.
- **Agree who owns each scene file from the start**, and ask before editing someone else's.
 
---
 
## Team
 
| Name     | What they did | Country |
|----------|---------------|---------|
| Patrycja | **Interactions and kitchens:** wrote the project proposal and made the poster; built all three kitchen scenes; XR Tools pickables and snap zones; the `StepTouchTrigger` and `CookWatcher` scripts that turn touches into recipe steps; the one-object recipes (dough ball, potato, wrapper); physics and grabbing fixes | 🇵🇱 Poland – Pierogi |
| Saule    | **Game systems:** recipe step system and signals, cooking and the pot, scoring and star caps, passport data, the presenter that drives the UI, game flow and scene switching from the passport, pinch-to-click pointing, challenge mode and its timer, the table settings, walls and Put items back, controller support, and testing on the Quest | 🇱🇹 Lithuania – Cepelinai |
| Chloe    | **Look and sound:** every 3D model, shaders, particles, the UI and passport book, language labels, dumpling guides, the updated poster, the final table, sound effects and music, and the kitchen text and credits | 🇵🇭 Philippines – Siomai |
 
Each of us brought the dumpling from our own country: its recipe steps, culture card and the ingredient words in our language. We worked through feature branches and pull requests, and split the work by area (interactions, systems, art), so each of us owned a part of every kitchen.
 