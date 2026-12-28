# Motor6D Animation Pipeline

## Studio export

1. Open `AnimationEncoderPlugin.lua` in Roblox Studio as a plugin.
2. Select one `KeyframeSequence`.
3. Click **Export Motor6D**.
4. Commit the printed/copied JSON as `animations/<name>.json`.
5. Update `animations/animation_manifest.json` with the filename.

The encoder validates selection, rounds CFrame values to four decimals, sorts frames by time/joint, removes consecutive duplicates, and drops joints with fewer than two frames.

## Runtime setup

In `scr.txt`, set:

```lua
ANIMATION_BASE_URL = "https://raw.githubusercontent.com/<owner>/<repo>/<branch>/animations/"
ANIMATION_MANIFEST_URL = "https://raw.githubusercontent.com/<owner>/<repo>/<branch>/animations/animation_manifest.json"
```

The runtime fetches the manifest and requested animation JSON, validates `length`, `joints`, CFrame length, and non-decreasing timestamps, then converts compact arrays to CFrames. Invalid, missing, or failed fetches use the embedded ACTION1 fallback and do not crash playback.

The current manifest maps `ACTION1` to `action1.json`.

## Payload schema

```json
{
  "version": 1,
  "length": 4.2833,
  "loop": false,
  "joints": {
    "RightUpperArm": [
      {"t": 0, "cf": [0,0,0,1,0,0,0,1,0,0,0,1], "s": "Linear", "d": "In"}
    ]
  }
}
```

`cf` is `[x,y,z,r00,r01,r02,r10,r11,r12,r20,r21,r22]`.
