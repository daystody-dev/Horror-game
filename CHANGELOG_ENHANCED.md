# FOX VHS — Enhanced build

## Added in this build
- Procedural 512×512 color textures and matching normal maps for ground, stone, moss, bark, wood, textiles, fur, monster skin and water.
- Player fox-inspired mesh character, animated tail/head/limbs, separate first-person hand and flashlight.
- Textured NPC and monster models with idle / alert / wave animations.
- Overhead NPC labels and multi-line dialogue UI with typewriter effect.
- Larger 180×180 world, collision mountain ring, dirt paths, four points of interest, plants, trees, lanterns and checkpoints.
- Chest opening/reward/vanishing animation and weighted loot.
- Player health, stamina, fear, panic effects, flashlight charge, reserve cells and reload.
- Temporary monster stun, faster chase AI, event hunts, wet ground slowdown and drying puddles.
- Six permanent upgrades, four ambient event types, day/night, weather, blood moon, VHS overlay and generated audio.
- Optional OS text-to-speech (TTS) voice; only an installed Russian voice is accepted.
- Text bubble above NPC follows the currently displayed dialogue line; the first click does not skip the first line.
- A small visible flashlight model in the first-person hand is synchronized with flashlight state.
- A small original hidden smiling flower easter egg.

## Fixes during final static review
- Fixed player wave animation being overwritten by the walk cycle.
- Added shared fallback SystemFont theme for HUD, pause, dialogue and settings. The game will use Mabook if installed; it falls back to Book Antiqua / Palatino / Georgia / Noto Serif / DejaVu Serif.
- Dialogue Escape closes dialogue before opening the pause menu.
- TTS toggle is disabled when no usable system voice is available; text dialogue still works.
- Removed duplicate entries in the key-label dictionary.\n- Added a separate recoverable fragment-drop scene so partial death loss cannot soft-lock the three-fragment objective.\n- Increased the monster chase speed to make pursuit meaningfully faster than default running speed.

## Verification limits
All project references, scene resource declarations, file links, texture/audio assets and ZIP CRC are statically checked. The Godot executable is not present in the build environment, so GDScript parsing, scene loading and live performance are not runtime-verified.
