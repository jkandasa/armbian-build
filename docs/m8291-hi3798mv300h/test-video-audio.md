# Test video and sound

Run these tests on the box, as `root`. Connect the screen before you start the box.
Press `Ctrl+C` to stop a test.

The video tests need more video memory than the default.
See [screen-and-memory.md](screen-and-memory.md#video-memory).

## Packages

```bash
sudo apt update
sudo apt install gstreamer1.0-tools gstreamer1.0-plugins-good \
  gstreamer1.0-plugins-bad gstreamer1.0-alsa
```

| Package | Use |
| --- | --- |
| `gstreamer1.0-tools` | `gst-launch-1.0` |
| `gstreamer1.0-plugins-good` | MP4 and MP3 files, hardware encoder and scaler |
| `gstreamer1.0-plugins-bad` | Hardware decoder, HDMI picture, AAC sound |
| `gstreamer1.0-alsa` | Sound output |
| `alsa-utils` | `speaker-test`, `aplay`, `amixer`. The image has this package. |

## Sound

| Output | Device |
| --- | --- |
| HDMI | `plughw:0,0` |
| AV jack | `plughw:0,1` |

Play a tone. The tone is quiet (`-S 20`).

```bash
speaker-test -D plughw:0,0 -c 2 -r 48000 -t sine -f 440 -l 1 -S 20
speaker-test -D plughw:0,1 -c 2 -r 48000 -t sine -f 440 -l 1 -S 20
```

Expected result: the tone comes from the left side, then from the right side.

`amixer scontrols` lists the volume controls. `alsamixer` changes them.

Play an MP3 file on HDMI:

```bash
gst-launch-1.0 filesrc location=music.mp3 ! mpegaudioparse ! mpg123audiodec \
  ! audioconvert ! audioresample ! alsasink device=plughw:0,0
```

An image without kernel patch `867` refuses this command on HDMI.
The error is `Unable to set hw params for playback: Invalid argument`.
For that image, add `audio/x-raw,format=S16LE !` before `alsasink`.

## Picture

```bash
gst-launch-1.0 videotestsrc \
  ! video/x-raw,format=NV12,width=1920,height=1080,framerate=30/1 \
  ! kmssink driver-name=histb-vdp skip-vsync=true
```

Expected result: colour bars fill the screen.

## Hardware encoder and decoder

Make a film of 10 seconds with the hardware encoder:

```bash
gst-launch-1.0 videotestsrc num-buffers=300 pattern=ball \
  ! video/x-raw,format=NV12,width=1280,height=720,framerate=30/1,colorimetry=bt709 \
  ! v4l2h264enc extra-controls=controls,video_bitrate=3000000 \
  ! 'video/x-h264,level=(string)4' ! h264parse ! mp4mux \
  ! filesink location=/tmp/test.mp4
```

Play the film with the hardware decoder, and show the frame rate:

```bash
gst-launch-1.0 -v filesrc location=/tmp/test.mp4 ! qtdemux ! h264parse \
  ! v4l2slh264dec ! queue max-size-buffers=3 \
  ! fpsdisplaysink text-overlay=false \
    video-sink="kmssink driver-name=histb-vdp skip-vsync=true" | grep -o 'rendered.*'
```

Expected result: a ball moves smoothly. The `average` value is about 30.

## Film with sound

See [video-playback.md](video-playback.md#video-with-sound).

## If a test fails

| Problem | Check |
| --- | --- |
| No picture | `cat /sys/class/drm/card*-HDMI*/status` must show `connected` |
| No sound | `aplay -l` must show the two devices. Then check the volume of the screen. |
| White noise when no sound plays | The kernel does not have patch `868`. Play a sound once after each start. |
| `kmssink` cannot start | Stop other programs that use the screen |
| Other errors | `dmesg \| tail -30` |
