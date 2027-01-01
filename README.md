<p align="center"><img src="icon.png" width="128" alt=""></p>

<h1 align="center">Five Nights at Freddy's 4 Halloween Edition</h1>

This is the Halloween Edition of *Five Nights at Freddy's 4* (2015) by Scott Cawthon, with other
mascots and more challenges. It contains flashing lights, loud noises and many jump scares. This
runs the Windows version on Linux with Wine.

- [What you need](#what-you-need)
- [NixOS](#nixos) · [Debian, Ubuntu, Mint](#debian-ubuntu-mint) · [Fedora](#fedora) ·
  [Arch](#arch) · [Other Linux](#other-linux) · [Windows](#windows) · [macOS](#macos)
- [Playing](#playing)
- [How it works](#how-it-works)
- [If something doesn't work](#if-something-doesnt-work)
- [Licenses](#licenses)

## What you need

The game itself, `Five Nights at Freddy's 4 Halloween Edition.7z`. It is not in the git repository;
the zip version of this project has it, unpacked, in the folder `Game`.

| File | SHA-256 |
| --- | --- |
| `Five Nights at Freddy's 4 Halloween Edition.exe` | `cb31f6ce460beff1bb4d1a9ae7f16e346c58a743af9d01a41a10489e3df43354` |

Also about 0.9 GB of disk space.

## NixOS

To just try it, without installing anything on your system (needs flakes turned on):

```sh
nix run github:KaleniG/five-nights-at-freddys-4-halloween-edition -- install ~/Downloads/"Five Nights at Freddy's 4 Halloween Edition.7z"
nix run github:KaleniG/five-nights-at-freddys-4-halloween-edition
```

To install it, add the flake and turn it on:

```nix
# flake.nix
inputs.five-nights-at-freddys-4-halloween-edition = {
  url = "github:KaleniG/five-nights-at-freddys-4-halloween-edition";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

```nix
# NixOS configuration
imports = [ inputs.five-nights-at-freddys-4-halloween-edition.nixosModules.default ];
programs.five-nights-at-freddys-4-halloween-edition.enable = true;
hardware.graphics.enable32Bit = true;  # the game is a 32-bit program
```

or, with Home Manager:

```nix
imports = [ inputs.five-nights-at-freddys-4-halloween-edition.homeManagerModules.default ];
programs.five-nights-at-freddys-4-halloween-edition.enable = true;
```

Rebuild, then install the game itself once:

```sh
five-nights-at-freddys-4-halloween-edition install ~/Downloads/"Five Nights at Freddy's 4 Halloween Edition.7z"
```

After that, *Five Nights at Freddy's 4 Halloween Edition* is in your app menu.

From the zip, without GitHub: `url = "path:/where/you/unpacked/it";`, or `nix run path:. -- install`
and then `nix run path:.` in the unpacked folder.

Options, with their defaults:

```nix
programs.five-nights-at-freddys-4-halloween-edition = {
  gameFolder = null;  # where the game goes; e.g. "$HOME/Games/FiveNightsAtFreddys4HalloweenEdition"
                      # null: ~/.local/share/five-nights-at-freddys-4-halloween-edition
  package = …;        # the launcher itself
};
```

There is also `overlays.default`, which adds `pkgs.five-nights-at-freddys-4-halloween-edition`.

## Debian, Ubuntu, Mint

```sh
sudo dpkg --add-architecture i386 && sudo apt update
sudo apt install wine wine32:i386 7zip xdotool gcc-mingw-w64-i686
```

Then, in the folder with this README:

```sh
./five-nights-at-freddys-4-halloween-edition install    # with the file or a folder behind it, if it is somewhere else
./five-nights-at-freddys-4-halloween-edition menu       # adds it to your app menu
./five-nights-at-freddys-4-halloween-edition            # starts it
```

## Fedora

```sh
sudo dnf install wine 7zip xdotool mingw32-gcc
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Arch

```sh
sudo pacman -S wine 7zip xdotool mingw-w64-gcc
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Other Linux

Install Wine 10 or newer with support for 32-bit programs, and `7z` (or `bsdtar`) for the archive,
`xdotool`, `i686-w64-mingw32-gcc`. Then use the same three commands as for
[Debian](#debian-ubuntu-mint).

## Windows

The script isn't for it. Unpack the file and start `Five Nights at Freddy's 4 Halloween
Edition.exe`. Not tested here.

## macOS

[CrossOver](https://www.codeweavers.com/crossover) may run it, with the same steps as on Windows.
Not tested here.

## Playing

It is played with the mouse; hold Shift to close a door. Escape or Alt + F4 leaves the game.

All commands:

```
five-nights-at-freddys-4-halloween-edition                  start the game
five-nights-at-freddys-4-halloween-edition install [FILE]   set everything up
five-nights-at-freddys-4-halloween-edition menu             add the game to the app menu (not needed on NixOS)
five-nights-at-freddys-4-halloween-edition status           show what is installed where
```

Everything, also your progress, is in `~/.local/share/five-nights-at-freddys-4-halloween-edition`;
to keep it somewhere else, set `FIVENIGHTSATFREDDYS4HALLOWEENEDITION_DIR` to that folder, or
`gameFolder` on [NixOS](#nixos). To remove everything, delete that folder and, if you used `menu`,
also `~/.local/share/applications/five-nights-at-freddys-4-halloween-edition.desktop` and
`~/.local/share/icons/hicolor/256x256/apps/five-nights-at-freddys-4-halloween-edition.png`.

## How it works

The game gets a Wine folder of its own. Only one bit in the installed copy is changed, see the next
paragraph.

**Memory.** Windows gives old programs 2 GB of memory. With Wine, that isn't enough for all the
pictures and sounds of this game, and it would crash in the middle of playing. One bit at the start
of a program says that it can handle 4 GB. The script sets it before the game starts.

**The mouse.** The engine of this game can draw a mouse pointer of its own. Then it holds the real
mouse in the middle of the screen and moves the pointer by as much as the mouse moves away from
there. With a mouse that only knows places, as in a virtual machine, it doesn't move at all.
`mouse/start.c` starts the game with `mouse/mouse.c` loaded into it, which puts the pointer where
the mouse is. This only changes the game in memory.

**Full screen.** The game makes its window as large as the desktop, but GNOME's bar would stay above
it. The script tells the desktop that the window is meant to be full screen.

Tested in December 2026 with Wine 11.21 on NixOS with GNOME. The other systems are not tested.

## If something doesn't work

- **"the game is already open", but it isn't:** something of Wine is still running;
  `WINEPREFIX=~/.local/share/five-nights-at-freddys-4-halloween-edition/wine wineserver -k` ends it.
- **To see what Wine says:** start it from a terminal with `WINEDEBUG=` in front; the messages are then
  in `wine.log` in the game's folder.

## Licenses

- The script, the Nix files and this text: [MIT](LICENSE).
- The game and its pictures, including the one in `icon.png`: © Scott Cawthon. This project has nothing to do
  with them. Please don't upload the game here or ask for it in the issues.

`./make-zip "Five Nights at Freddy's 4 Halloween Edition.7z"` packs this project together with the game into a zip in `dist/`, or in the
folder you name behind it, for your own computers (needs `zip` and `7z`).
