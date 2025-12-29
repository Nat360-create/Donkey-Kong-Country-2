# Donkey-Kong-Country-2

This repository is a legal fan-remake scaffold inspired by Donkey Kong Country 2. It contains a minimal Godot 4 project scaffold with a playable player scene and simple movement.

Getting started (Godot 4):

1. Open this folder in Godot 4 (recommended).
2. Set the main scene to `res://game/main.tscn` in the Project Settings or open `game/main.tscn` and press Play.
3. Add input mappings in Project Settings → Input Map:
   - `ui_left` (A / Left)
   - `ui_right` (D / Right)
   - `ui_accept` (Space) — jump
   - `switch_char` (Shift) — switch between Dixie and Diddy
   - `assist_jump` (Up) — command the non-selected character to jump onto the selected one

Files added:
- `game/main.tscn` — main scene with a `Camera2D` and player instance.
- `game/player.tscn` — `CharacterBody2D` player scene with collision.
- `game/player.gd` — simple movement and jumping logic.

Next steps I can take:
- Add tilemap-based levels and a simple level file.
- Add placeholder art and audio.
- Implement enemy and camera behaviors.

Auto-generate placeholder audio (no external tools):

1. A small Python script is available at `tools/generate_sfx.py` that will generate WAV files into `game/assets/audio/`.
2. Run it with:

```bash
python3 tools/generate_sfx.py
```

It will create `jump.wav`, `stomp.wav`, `collect.wav`, and `music_loop.wav` for use while you add final audio assets.

Web export (HTML5):
- Godot can export to HTML5 using the HTML5 export template.
- Install Godot's export templates (Project → Install Export Templates) and then create an HTML5 export preset.
- The project code is compatible with HTML5 export; build/export from the Godot editor to generate web-exported files.

Controls summary in-browser:
- `Space`: jump / hold for Dixie glide
- `Shift`: switch active character between Dixie and Diddy
- `Up Arrow`: make the other (not-selected) character jump toward the selected (assist jump)

# Donkey-Kong-Country-2
An SNES game about: Donkey Kong, Dixie Kong, and Diddy Kong. 
