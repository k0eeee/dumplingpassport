# Dumpling Passport – Colour Palette!
 
Colours taken from our poster, and the colours actually used in the game's materials:
 
- Hex codes for models, materials, UI and particles so everything matches
- **Use:** In Godot, click any colour box -> type the hex code into the **Hex** field
 
## Brand & UI
| Name | Hex | Use |
|------|-----|-----|
| Plum | `#4A2C3A` | Main text, eyes and faces, dark outlines (never pure black), stove burner |
| Raspberry | `#E0435F` | Titles, buttons, highlights, hearts, final table title |
| Blush | `#FFE6E9` | UI background / panels, light ceramic |
| Soft Pink | `#FFCCD5` | Secondary panels, steam tint, ceramic bowls |
| Rose | `#F4A3B2` | Borders, pressed buttons, bowl rims |
| Cream White | `#FFF6F7` | Cards, light surfaces, tablecloth base |
| White | `#FFFFFF` | Text boxes, stamp backgrounds, sparkles, steam |
 
## Food
| Name | Hex | Use |
|------|-----|-----|
| Pierogi Dough | `#FBE3B4` | Raw pierogi dough (cooking shader: raw) |
| Golden Crimp | `#E5BC74` | Crimped edges, golden/cooked dough (cooking shader: cooked) |
| Toasted Brown | `#C99A55` | Food outlines, darker baked edges |
| Burnt | `#7A4A2E` | Cooking shader: burnt (not in poster; warm brown so it stays cute) |
| Cepelinai Dough | `#F1DDAE` | Cepelinai (potato dough, slightly greyer) |
| Cepelinai Cooking | `#E9E1CC` → `#D9CBA6` → `#8A6A45` | Cepelinai cooking shader: raw → cooked → burnt |
| Siomai Wrapper | `#FBEBC2` | Siomai wrapper (cooks to `#F2D27A`, burns to `#B8935A`) |
| Siomai Topping | `#F08A64` | Siomai top / carrot / roe |
| Pork Filling | `#E9A99B` | Siomai and cepelinai meat filling (cooks to `#C88A6A`) |
| Ruskie Filling | `#EFD593` | Pierogi potato and cheese filling |
| Sunny Yellow | `#F5C04A` | Yolk, cheese, sparkles, star score |
| Cheek Blush | `#F59AAA` | Blushing cheeks on food and guide characters |
 
## Ingredients
| Name | Hex | Use |
|------|-----|-----|
| Potato Skin | `#9F763C` | Potatoes (darker than planned so they don't wash out) |
| Peeled / Mashed Potato | `#F3DE9A` | Peeled potato, mashed potato bowl |
| Grated Potato | `#F4ECD2` / `#D2C3A0` | Grated potato shreds / gaps between them |
| Cheese | `#F7EFE0` | Twaróg (farmer's cheese) |
| Onion Skin | `#C99A55` | Onion skin (same as Toasted Brown) |
| Onion Tip | `#B07A45` | Onion tip (same as Wood Dark) |
| Onion Root | `#F1DDAE` | Onion root (same as Cepelinai Dough) |
| Flour | `#EEE3C4` | Flour pile (flour puff particles use `#F8F1EA`) |
| Egg | `#BB6D3A` | Brown eggshell |
| Egg White / Yolk | `#FFFDF5` / `#F5B83A` | Raw egg |
| Shrimp | `#F4A07A` / `#E8735A` | Shrimp body / tail |
| Carrot | `#F28C38` | Carrot (leaves `#7DBE5A`) |
| Calamansi | `#7DBE5A` / `#E8E27A` | Calamansi skin / flesh |
| Bacon (spirgai) | `#B55333` | Bacon bits |
| Sour Cream | `#F6F0E6` | Grietinė (sour cream) |
| Toyo | `#4A2618` | Soy sauce |
 
## Utensils & kitchen
| Name | Hex | Use |
|------|-----|-----|
| Steel | `#CFC8D3` | Pots, cutters, grater, knife (slightly lavender so it fits the palette) |
| Steel Shadow | `#9A90A0` | Spoons (so they stand out on the tablecloths), stovetop, darker metal parts |
| Slotted Spoon | `#ADA3B2` / `#29262E` | Slotted spoon bowl / its holes |
| Wood | `#D9A56B` | Rolling pin, chopping board |
| Wood Dark | `#B07A45` | Wood grain, handles, table, bamboo steamer bands |
| Bamboo | `#E6CB8B` / `#C9A666` | Bamboo steamer slats and walls (light / dark) |
| Water / Glass | `#6FB3E6` | Water in the pot, drinking glass, water drips |
| Plate | `#F99BA4` / `#F26C7F` | Plate centre / rim (strong pink so the cream dumplings stand out) |
 
- **Metal materials:** Metallic 0.2, Roughness 0.4, toon diffuse and specular.
- Keep metallic low so it doesn't go dark in passthrough.
 
## Tablecloths (gingham: Cream White base + a check colour)
| Kitchen | Check colour |
|---------|--------------|
| 🇵🇱 Poland | `#F6828F` |
| 🇱🇹 Lithuania | `#E7B500` |
| 🇵🇭 Philippines | `#8CC4EE` |
| 🍽️ Final table | `#F2A49A` |
| Default (`tablecloth.tscn`) | `#F4A3B2` |
 
## Countries (stamps, passport pages, kitchen accents)
| Country | Stamp colour | Light accent |
|---------|--------------|--------------|
| 🇵🇱 Poland – Pierogi | `#D93B57` | `#E8506A` |
| 🇱🇹 Lithuania – Cepelinai | `#C98A12` | `#F5C04A` |
| 🇵🇭 Philippines – Siomai | `#3B82C4` | `#6FB3E6` |
 
## Particles
| Effect | Colour |
|--------|--------|
| Steam | White, fading in and out |
| Bubbles | `#E8F6FF` |
| Flour puff | `#F8F1EA` |
| Sparkle | Sunny Yellow `#F5C04A` → White |
| Water drip | `#6FB3E6` |
| Confetti | Raspberry, Sunny Yellow, `#3B82C4`, Rose, Siomai Topping |
 
## Rules of thumb
- Outlines and dark details use **Plum**, never black.
- Keep materials soft: Metallic 0, Roughness ~0.8, toon shading.
- **The kitchens are brightly lit, so pale colours wash out to white.** Go a bit stronger than you think (that's why the plate, spoons and potatoes are darker than first planned), and always judge colours with F6 in a kitchen, not in the colour picker.