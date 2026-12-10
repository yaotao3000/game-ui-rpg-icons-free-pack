# Game UI & RPG Icons Free Pack

A two-part MIT starter for game menus and 2D RPGs. It includes the Dark Slate Gold UI theme with an interactive Godot 4.6 project, plus 40 RPG icon designs in three colors and two PNG sizes.

![Godot 4.6 demo showing a health meter, inventory slots and an item inspector](docs/godot-dark-slate-gold.jpg)

[Download the latest ZIP](https://github.com/yaotao3000/game-ui-rpg-icons-free-pack/releases/latest) or use the individual files below.

| Folder | Contents |
| --- | --- |
| [`ui-starter/`](ui-starter/) | One theme with 67 component and state assets, 15 menu glyphs, 164 PNGs at 1× and 2×, 82 SVGs, PNG atlases and JSON, one native Godot Theme, and an offline browser preview |
| [`rpg-icons/`](rpg-icons/) | 40 designs as editable SVGs, 240 transparent PNGs at 64×64 and 128×128, three palettes, atlases and JSON, a Godot gallery and an offline browser gallery |

![A contact sheet assembled from the 40 included icon designs](docs/free-40-icons.jpg)

## Try it in a minute

- **Godot 4.6.** Unzip and import `ui-starter/project.godot`, then press F5. Select a slot, use the field tonic and watch health refill. To bring the skin into your project, copy `ui-starter/art/` and `ui-starter/themes/` to your project root and assign `dark-slate-gold.tres` to a root `Control`. Open `rpg-icons/project.godot` for the icon gallery.
- **Unity.** Import a PNG from `ui-starter/art/dark-slate-gold/png/1x/nine_slice/` as a Sprite (2D and UI) with Full Rect. Set the Sprite Editor borders using `ui-starter/metadata/engine-slices.json` and choose Image Type **Sliced**. Use regular sprites for fixed icons.
- **GameMaker.** Import the PNG as a sprite. Enable Nine Slice in the Sprite Editor, enter its side guides from `engine-slices.json`, and stretch it with `draw_sprite_stretched`. Swap the four button images with your state logic.
- **Web.** Open `ui-starter/preview/index.html` or `rpg-icons/preview.html` locally. For your own HTML, use CSS `border-image` on the panel and regular `img` elements for icons. CSS uses top/right/bottom/left order. Keep the display border width independent of the PNG's source slice size.

[Import notes and practical scaling recipes](ui-starter/IMPORT.md). The Godot and browser demos run directly from the download. Unity and GameMaker steps are import recipes.

## Complete editions on itch.io

| Edition | Adds | Price |
| --- | --- | --- |
| [Complete Pro Suite](https://yaotao3000.itch.io/small-hours-indie-rpg-starter-suite-ui-icons-sfx-fonts) | 5,600+ files across all four packs. [Free 4-in-1 RPG Starter Pack](https://yaotao3000.itch.io/small-hours-indie-rpg-starter-suite-ui-icons-sfx-fonts) includes one free ZIP. | $9.90 (save 40%) |
| [Complete RPG Game UI Kit](https://yaotao3000.itch.io/crafting-recipe-ui-icons) | Six visual themes and 2,148 pre-cut PNGs | $3.90 |
| [500 Vector RPG Icons](https://yaotao3000.itch.io/inventory-filter-icons) | 500 designs in ten categories, 3,000 PNG exports and editable SVGs | $4.90 |
| [Dispatch UI](https://yaotao3000.itch.io/dispatch-ui) | 30 UI styles for game menus and HUDs | $4.90 |
| [Exploration Map Markers](https://yaotao3000.itch.io/exploration-map-markers) | 48 map marker designs in three palettes | $2.90 |
| [35 Godot RPG Systems](https://itch.io/s/230500/35-godot-rpg-systems-gdscript-png-1490) | Eight packs of Godot 4.6 gameplay and UI systems | $14.90 through Dec 19 at 16:00 UTC |

## License and authorship

The source, artwork and documentation included in this repository are available under the [MIT License](LICENSE). This is the MIT distribution of the selected free sample files. Other downloads at itch.io carry their own terms. AI assisted the original vector drawing scripts, demos and writing. The Godot screenshot comes from the running starter, and the contact sheet is built from the 40 included icons.
