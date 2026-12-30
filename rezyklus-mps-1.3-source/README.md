# ReZyklus 1.3

Operating system for the Zyklus MPS, a Z80-based MIDI performance sequencer. This is the
complete source. It is based on the original Zyklus Ltd code from 1987–88 and builds on
macOS, Linux and Windows with [sjasmplus](https://github.com/z00m128/sjasmplus).

The INFO key on the MPS shows `ReZyklus v1.3`.

## Quick start (macOS)

```sh
# 1. Command-line tools (once)
xcode-select --install

# 2. sjasmplus (once) - tested with v1.24.1
git clone --recursive https://github.com/z00m128/sjasmplus.git
cd sjasmplus && make clean && make && sudo make install && cd ..

# 3. Build, from the folder with this README
make
```

If sjasmplus isn't on your `PATH`: `make SJASMPLUS=/path/to/sjasmplus`.
Python 3 is used to write the Intel HEX files. To build only the `.bin` files without
make or Python, create a `build` folder and run `sjasmplus --outprefix=build/ build.asm`.

## EPROMs and memory map

`make` writes each image to `build/` as `.bin` and as Intel HEX (`.hex`).

| Image | Size | EPROM | CPU address | Modules |
|---|---|---|---|---|
| `common` | 8 KB  | 2764 (Z6)  | 0000–1FFF | ini int pmain tc pmisc gmain gmisc |
| `bank1`  | 16 KB | 27128 (Z7) | 2000–5FFF | act rrec run nb pmisc1 perf srprc |
| `bank2`  | 16 KB | 27128 (Z8) | 2000–5FFF | srfunc spfunc b2misc messag pmisc2 |

| RAM | CPU address | Module |
|---|---|---|
| Work RAM | 6000–7CFF | vram |
| Work RAM | 7D00–7F7F | gmram |
| Battery-backed RAM | 8000–FFF7 | nvram (sequence data from 9614h) |

Each image starts at chip offset 0. For example, byte 0 of `bank1.bin` appears at CPU
address 2000h when bank 1 is selected. Unused space is `FFh`. The build stops with an
error if any region overflows its EPROM.

`build/mps.lst` is a full listing, and `build/mps.sym` lists every symbol.

## Layout

```
build.asm        top level: memory layout and module order
Makefile
inc/             genequ.inc, bit.inc, gmval.inc (equates), bnk.mac (bank macros)
pasm/            "P" modules (PRK): interrupts, clock, recording, playback, performances
gasm/            "G" modules (GM): menus, display messages, editing
tools/bin2hex.py .bin -> Intel HEX
```

## Working on the code

- **Calls between banks** go through `bcall`/`bjp` in common code. Use the `call_bank`,
  `jp_bank` and `dspev_bank` macros in `inc/bnk.mac`. The assembler can't check that you
  used them where needed: a plain `call` into the other bank assembles fine and crashes.
- **All modules share one namespace**, so every ordinary label must be unique. Labels
  starting with `.` are local to the ordinary label above them.
- **Hex numbers** must start with a digit: `0FFh`, not `FFh`.
- **The version number** is `vernum` in `pasm/ini.asm`. It has room for exactly 3
  characters, because the NMI entry follows at 0066h. The name before it is `vmes@` in
  `pasm/pmisc2.asm`.
