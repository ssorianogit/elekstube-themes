# EleksTube custom themes

Notes and a conversion script for adding custom digit themes to the EleksMaker EleksTube IPS Classic, a six-digit Nixie-style clock (ESP32-PICO-D4, 4 MB flash), running the community firmware [aly-fly/EleksTubeHAX](https://github.com/aly-fly/EleksTubeHAX).

The firmware is not in this repo. It holds the flow I used and one finished theme.

## Contents

```
scripts/convert-theme.sh      ten PNGs in, ten firmware-ready BMPs out
themes/Gear5Luffy/bmp/        the finished theme, 135x240 24-bit BMP, 0.bmp .. 9.bmp
themes/Gear5Luffy/preview.webp
```

![The ten digits of the Gear5Luffy theme](themes/Gear5Luffy/preview.webp)

## Adding a theme

### 1. Generate ten digit images

Use one base prompt and vary only the digit or the pose. Vertical 9:16 works well (the masters here were 768x1376). Save them as `0.png` to `9.png` in one folder.

Keeping ten images in the same style is the hard part. See "How the Gear5Luffy theme was made" below.

### 2. Convert to the format the firmware parses

The firmware reads BMP version 3, 24-bit, uncompressed, 135x240 and nothing else. With ImageMagick 7:

```bash
scripts/convert-theme.sh path/to/pngs path/to/out
```

It resizes with a centre crop, writes `0.bmp` to `9.bmp` and prints the format of each file. Expected for every file: `135x240, TrueColor, 8-bit, compression=None` (8-bit is per channel, so 24-bit in total).

### 3. Put the files in the firmware's filesystem

Themes are numbered in tens. Theme 1 is `10.bmp` to `19.bmp`, theme 8 is `80.bmp` to `89.bmp`. Take the next free decade in the firmware's `data/` folder, copy the ten files with that prefix, and add the theme name to `data/clockfaces.txt`, one name per line:

```bash
SLOT=9   # next free theme number
for i in 0 1 2 3 4 5 6 7 8 9; do cp out/$i.bmp EleksTubeHAX/data/${SLOT}${i}.bmp; done
echo "MyTheme" >> EleksTubeHAX/data/clockfaces.txt
cat -A EleksTubeHAX/data/clockfaces.txt   # each name on its own line, ending in a newline
```

### 4. Flash only the filesystem

The firmware does not need rebuilding to add a theme. Build and upload the LittleFS image from the firmware folder:

```bash
pio run -e EleksTube_Gen2 -t buildfs
pio run -e EleksTube_Gen2 -t uploadfs --upload-port <serial-port>
```

This took about 3 minutes and leaves the stored Wi-Fi settings alone. Switch themes with the mode button on the clock; the new theme is the last one in `clockfaces.txt`.

## Before flashing the firmware itself

Dump the original firmware first. The vendor image is tied to the MAC of the chip it came from, so it cannot be reused on another clock:

```bash
esptool --port <serial-port> --baud 115200 read-flash 0x0 0x400000 factory-backup.bin
```

To go back to the original:

```bash
esptool --port <serial-port> --baud 115200 erase-flash
esptool --port <serial-port> --baud 115200 write-flash 0x0 factory-backup.bin
```

Wi-Fi credentials are set at compile time in the firmware's `include/_USER_DEFINES.h` and end up in clear text inside the binary. Never commit that file, and never publish a dump of a clock you configured.

## Troubleshooting

- `Invalid head of packet (0xFF/0xE0)` while flashing: lower `upload_speed` to `115200` in `platformio.ini`. If it persists, use another USB cable (some only charge) and connect to the computer without a hub.
- The clock shows `NO WIFI`: rebuild the firmware with the right SSID and password. This firmware has no runtime Wi-Fi setup portal.
- A theme does not show up: `clockfaces.txt` needs one entry per decade, each line ending in a newline. Fix it and run `uploadfs` again.
- Colours look swapped (pink where red should be): the firmware expects RGB byte order. Re-convert with `-channel RGB`.

## How the Gear5Luffy theme was made

The ten digit images were generated with ChatGPT (DALL-E). It was trial and error: I did not keep a prompt log, and getting ten different images in one consistent style was slow. A few of them still differ in style from the rest. Claude helped find existing projects to start from, dump the original firmware, convert the images to BMP and flash the clock.

## Other theme sources

Licenses as reported by the GitHub API on 2026-12-29. Check the format and size of anything you take, since firmwares differ.

| Repo | License |
|---|---|
| [upiir/ips_clock_100x_themes](https://github.com/upiir/ips_clock_100x_themes) | MIT |
| [upiir/EleksTube_ips_custom_theme](https://github.com/upiir/EleksTube_ips_custom_theme) | MIT |
| [upiir/rgb_glow_tube_clock](https://github.com/upiir/rgb_glow_tube_clock) | MIT |
| [Aircoookie/NixieThemes](https://github.com/Aircoookie/NixieThemes) | none declared |
| [Spider19996/Tube-Clock-Faces](https://github.com/Spider19996/Tube-Clock-Faces) | not recognised |

## Licence and fan art

The script and the text are MIT licensed (see `LICENSE`). The Gear5Luffy artwork is fan art of characters from One Piece, which belong to Eiichiro Oda, Shueisha and Toei Animation. I made it for my own clock, not for sale, and the MIT license does not cover it.
