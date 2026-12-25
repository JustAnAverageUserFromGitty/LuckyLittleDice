# The spider

`spider.glb` is our own work: modelled part by part (carapace, abdomen, eight eyes, jaws, palps, five parts per leg) by
`tools/build_spider.py` in Blender. No downloaded model, texture or photograph is in it. Its coat is calculated in
`game/scripts/rooms/f042_coat.gdshader`.

Rebuild: `blender -b --factory-startup --disable-autoexec --python tools/build_spider.py -- <project>/game/assets/spider/spider.glb`
