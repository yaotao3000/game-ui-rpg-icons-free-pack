# Bring the skin into another project

## File geometry

`manifest.json` and `metadata/engine-slices.json` describe source dimensions, texture slice borders and minimum display size. Stored border order is **left, top, right, bottom**. Use the 2× border values for the 2× PNG. Content padding is a separate logical value. Keep fixed glyphs at their original aspect ratio.

Choose the 1× artwork at a 1× logical scale. For 2× use twice the source pixel margins and keep the original logical corner width in your UI. Avoid shrinking a panel below the stated minimum. At a 1× width of 29 px, the two 14 px caps on a primary button leave one pixel for the center. Reserve more room for its label.

Atlas frame rectangles are unrotated, untrimmed and measured from the top-left. The JSON specifies a transparent gutter of three pixels at 1× and six at 2×. Keep the intended filter and disable mipmaps for small screen-space UI unless your atlas has enough edge extrusion for your mip chain.

## Godot 4.6

Copy `art/<theme>/png/1x` with its full `art/<theme>/` hierarchy and copy `themes/<theme>.tres` to the same paths in your project. Assign the Theme to a root Control. The default Button has the primary style. Choose `KitSecondary`, `KitIcon`, or another included variation on a Button where appropriate. The full edition adds `KitDanger`, `KitConfirm`, `KitCancel`, and `KitRound`.

Place a button on a panel, change its label and connect its signal to your own game code. Try Tab then Enter to check focus and activation. Stretch labels and button sizes with Containers.

```gdscript
extends Control

func _ready() -> void:
    theme = preload("res://themes/dark-slate-gold.tres")
    var button := Button.new()
    button.text = "Open workshop"
    button.custom_minimum_size = Vector2(180, 40)
    button.pressed.connect(func() -> void: button.text = "Workshop opened")
    add_child(button)
    button.grab_focus()
```

## Engine-neutral recipes

- **Unity UI**. Import PNG as Sprite (2D and UI), with Full Rect. Copy the source-pixel borders to Sprite Editor, then choose Image Type Sliced. For a 2× sprite use 200 PPU with the Canvas set to 100 reference pixels per unit and verify the actual corner size. Drive normal, highlighted, pressed and disabled Sprite Swap independently. [Unity nine-slice guide](https://docs.unity3d.com/Manual/9SliceSprites.html)
- **GameMaker**. Import the PNG as a sprite and enable Nine Slice in the Sprite Editor. Enter the four guides from the manifest, then draw the sprite with `draw_sprite_stretched`. Switch the asset on hover, press and disable. [GameMaker Nine Slice](https://manual.gamemaker.io/lts/en/The_Asset_Editors/Sprite_Properties/Nine_Slices.htm)
- **RPG Maker MZ**. Import PNG graphics for project-specific pictures or build a custom UI using the engine's scene and window APIs. Native `Window.png` has a separate fixed layout specified by MZ. Use the supplied artwork to compose that layout if you want a native windowskin. [RPG Maker asset standards](https://rpgmakerofficial.com/product/MZ_help-en/01_11_01.html)
- **Construct 3**. Choose a 9-patch object for a component in `nine_slice`. Set its four source margins from the matching scale. Import a regular Sprite for fixed glyphs. Assign hover and press transitions through events. [Construct 9-patch documentation](https://www.construct.net/en/make-games/manuals/construct-3/plugin-reference/9-patch)
- **Web**. Set CSS `border-image-slice` in top/right/bottom/left order. Use `fill` to paint the center and set logical `border-image-width` independently. Keep HTML button labels and native focus. The included browser preview does this with the matching JSON data.

Godot 4.6 and the offline browser are the runnable examples. The remaining engines use these PNG import recipes and portable data. This kit includes no Unity, GameMaker, Construct or RPG Maker project files.
