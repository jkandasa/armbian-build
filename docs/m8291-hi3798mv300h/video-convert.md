# Video conversion in hardware

The box can decode, scale and encode video in hardware.
A 1080p film converts at about 35 fps and uses about 15 % of the CPU.

| Part | GStreamer element | Limits |
| --- | --- | --- |
| Encoder | `v4l2h264enc`, `v4l2h265enc` | 1920x1080 at 30 fps, one encoding at a time |
| Scaler | `v4l2convert` | 32x32 to 1920x1088 |

A second encoding at the same time stops with an error.

```bash
sudo apt install gstreamer1.0-tools gstreamer1.0-plugins-good gstreamer1.0-plugins-bad
```

H.264 to H.265, same size:

```bash
gst-launch-1.0 -e filesrc location=in.mp4 ! qtdemux ! h264parse ! v4l2slh264dec \
  ! queue max-size-buffers=3 \
  ! v4l2h265enc extra-controls=controls,video_bitrate=4000000 \
  ! 'video/x-h265,level=(string)4' ! h265parse ! mp4mux ! filesink location=out.mp4
```

H.264 to H.264, 720p:

```bash
gst-launch-1.0 -e filesrc location=in.mp4 ! qtdemux ! h264parse ! v4l2slh264dec \
  ! queue max-size-buffers=3 ! v4l2convert \
  ! 'video/x-raw,format=NV12,width=1280,height=720,colorimetry=bt709' \
  ! v4l2h264enc extra-controls=controls,video_bitrate=3000000 \
  ! 'video/x-h264,level=(string)4' ! h264parse ! mp4mux ! filesink location=out.mp4
```

These commands convert the video track only.
For H.265 input use `h265parse ! v4l2slh265dec`. Conversion from H.265 is not tested.

The driver selects a higher level when the picture needs one.
Keep `colorimetry=bt709` for HD input. The scaler does not change colours.

The kernel log can show `left no trace, re-arming the block`.
The scaler prints this message at the start of a conversion. It is harmless.
