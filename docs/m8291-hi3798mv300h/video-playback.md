# Video playback on HDMI

The image starts Full HD and 4K screens with 1080p.
See [screen-and-memory.md](screen-and-memory.md) to change the mode.

Increase the video memory first: `cma=256M` for 1080p films, `cma=448M` for 4K films.
See [screen-and-memory.md](screen-and-memory.md#video-memory). The default is too small for films.

See [test-video-audio.md](test-video-audio.md) for short tests.

The video decoder and the video plane work with GStreamer.
These commands play the video track of an MP4 file.

```bash
sudo apt install gstreamer1.0-tools gstreamer1.0-plugins-good gstreamer1.0-plugins-bad
```

H.264:

```bash
gst-launch-1.0 filesrc location=film.mp4 ! qtdemux ! h264parse ! v4l2slh264dec \
  ! queue max-size-buffers=3 ! kmssink driver-name=histb-vdp skip-vsync=true
```

H.265:

```bash
gst-launch-1.0 filesrc location=film.mp4 ! qtdemux ! h265parse ! v4l2slh265dec \
  ! queue max-size-buffers=3 ! kmssink driver-name=histb-vdp skip-vsync=true
```

Use `skip-vsync=true` and the `queue`. Without them the video is not smooth.
The reason is that `kmssink` waits for the screen two times for each frame.

| 1080p file, 30 fps | Without the options | With the options |
| --- | --- | --- |
| H.264 | 6 to 7 fps | 30 fps |
| H.265 | 15 fps | 30 fps |

Old SD video can use different colours.
Add `plane-properties=s,COLOR_ENCODING=0` to `kmssink` for BT.601 video.

## Video with sound

```bash
sudo apt install gstreamer1.0-alsa
gst-launch-1.0 filesrc location=film.mp4 ! qtdemux name=q \
  q.video_0 ! queue max-size-time=3000000000 max-size-bytes=0 max-size-buffers=0 \
  ! h264parse ! v4l2slh264dec ! queue max-size-buffers=3 \
  ! kmssink driver-name=histb-vdp skip-vsync=true \
  q.audio_0 ! queue max-size-time=3000000000 max-size-bytes=0 max-size-buffers=0 \
  ! aacparse ! faad ! audioconvert ! audioresample ! alsasink device=plughw:0,0
```

Use `plughw:0,1` for the AV jack.

The decoder runs 1080p H.264 at about 100 fps.
A 60 fps film shows 30 fps on a 30 Hz screen. The player skips the other frames.

## 4K films

A 4K film needs these changes:

- a `queue` before the parser, because the card can be slow
- 8 frames in the second `queue`
- `qos=false` and `max-lateness=50000000`, because the default time limit is too short

```bash
gst-launch-1.0 filesrc location=film-4k.mp4 ! qtdemux \
  ! queue max-size-buffers=0 max-size-time=0 max-size-bytes=30000000 \
  ! h264parse ! v4l2slh264dec \
  ! queue max-size-buffers=8 max-size-bytes=0 max-size-time=0 \
  ! kmssink driver-name=histb-vdp skip-vsync=true qos=false max-lateness=50000000
```

With 3 frames in the second `queue`, one film stopped for 0.2 seconds every 3 seconds.

| Film | Decoder speed |
| --- | --- |
| 4K H.264 | 42 to 47 fps |
| 4K H.265, 8-bit | About 50 fps |

The box reached 88 °C with 4K films. Give the box free air.
