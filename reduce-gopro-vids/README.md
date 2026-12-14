# GoPro archive encode (AV1, 10-bit, half resolution)

## Command

```bash
ffmpeg -i G....MP4 \
  -map 0:v:0 -map 0:a:0 -map 0:3 \
  -vf "scale=iw/2:ih/2:flags=lanczos+accurate_rnd:out_range=tv,format=yuv420p10le" \
  -c:v libsvtav1 -preset 2 -crf 30 -g 250 -svtav1-params tune=0 \
  -color_range tv -colorspace bt709 -color_primaries bt709 -color_trc bt709 \
  -c:a libopus -b:a 64k \
  -c:d copy \
  -movflags +faststart \
  output.mp4
```

## Why each option

| Option | Why |
|---|---|
| `-map 0:v:0 -map 0:a:0 -map 0:3` | Take the video, the audio and the GoPro telemetry track (stream 3 in this file). |
| `scale=iw/2:ih/2` | Half resolution - averaging 4 pixels into one also removes sensor noise. |
| `flags=lanczos+accurate_rnd` | A sharp, precise downscale, so the small picture keeps the real detail. |
| `out_range=tv` | GoPro records full-range levels, which web players often show with wrong contrast. This converts to the standard range. |
| `format=yuv420p10le` | 10-bit 4:2:0: slightly smaller file and no banding, and every AV1 player supports it. |
| `-c:v libsvtav1` | AV1 gives the smallest file for a given quality among the available encoders. |
| `-preset 2` | Very slow, thorough search. Slower presets gain almost nothing more. |
| `-crf 30` | The quality level and the main size knob: higher is smaller. It is a starting guess to tune on a sample. |
| `-g 250` | A keyframe every 10 seconds: fewer expensive keyframes, and seeking is still fine. |
| `-svtav1-params tune=0` | Optimise for how it looks to the eye, not for a mathematical score. |
| `-color_range tv` | Label the file as standard range, matching the conversion above. |
| `-colorspace ... -color_trc bt709` | Label the colours as BT.709. Small unlabelled videos are often assumed to be BT.601 and shown with wrong colours. |
| `-c:a libopus -b:a 64k` | Opus sounds good at this bitrate. Use `96k` for extra margin. |
| `-c:d copy` | Copy the telemetry. |
| `-movflags +faststart` | Put the index at the start of the file, so online playback begins immediately. |

## Notes

* **Timecode:** the timecode track is not mapped, but the MP4 muxer rebuilds it from the video stream's timecode tag.
* **Check the telemetry:** `ffprobe output.mp4` should list a `Data: bin_data (gpmd ...)` stream.
* **Opus compatibility:** Opus in MP4 plays in Chrome, Firefox and Edge. Older Safari is less certain. If that matters, use `-c:a aac -b:a 96k`, which is larger and sounds somewhat worse per bit.
* **Running on a phone (Termux):** preset 2 takes hours on an ARM device. Run `termux-wake-lock` first so Android does not kill the job.
