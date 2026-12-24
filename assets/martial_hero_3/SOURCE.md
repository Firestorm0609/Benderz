# Martial Hero 3 (source pack)

- Author: LuizMelo
- Source page: https://luizmelo.itch.io/martial-hero-3
- License: Creative Commons Zero (CC0 1.0). See `License.txt`. Free for commercial use, no credit needed.
- Copied from: https://github.com/Firestorm0609/Benderz (`Martial Hero 3.zip`), 2026-12-23.
- Files: `Sprite/*.png` are the original sheets, 126 x 126 per frame. Benderz keeps rows 0-99 of each frame and scales 2x (252 x 200 cells). `Preview.png` is the pack's preview image.
- BLOCK and WIN are not from the pack. `tools/benderz_extra.py` draws them at pack scale from cleaned pack frames, using only the pack colours: BLOCK from Idle frame 0, WIN from Attack 1 frame 3.
- The earth fighter is not in the pack either. Its base frames are the cleaned pack frames recoloured to earth tones (`EARTH_COL`), and its four earth moves are drawn on cleaned pack frames with 12 new stone, dust and moss colours (`ECOL`), both in `tools/benderz_extra.py`.
- The fire fighter is not in the pack either. Its base frames are the cleaned pack frames recoloured to fire tones (`FIRE_COL`), and its four fire moves are drawn on cleaned pack frames with 12 new flame, fireball, ember and smoke colours (`FCOL`), both in `tools/benderz_extra.py`.
- The water fighter is not in the pack either. Its base frames are the cleaned pack frames recoloured to water tones (`WATER_COL`), and its four water moves are drawn on cleaned pack frames with 12 new water, foam, droplet and mist colours (`WCOL`), both in `tools/benderz_extra.py`.
- The air fighter is not in the pack either. Its base frames are the cleaned pack frames recoloured to air tones (`AIR_COL`), and its four air moves are drawn on cleaned pack frames with 12 new wind, dust and fleck colours (`ACOL`), both in `tools/benderz_extra.py`.
- The files in this folder stay as published (the hero holds a sword). The build removes the sword: the blade colours `#B8B1CF`, `#CFC7E9`, `#9A9AB5` and `#7D7D93`, the dark handle and pommel colours `#201D2F` and `#12101A`, the white swing arcs `#FAFAFF`, and the fallen-sword ground shadow in Death frames 3-10. A few skin pixels close the gap where the handle outline used to separate the hand from the arm. See `tools/benderz_defs.py` (`ERASE_RGB`, `ERASE_BOXES`, `ERASE_FILL`).
