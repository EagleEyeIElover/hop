# Hop

A tiny 2-bit loading bar for your Mac's menu bar, next to the notch. A little guy sprints along a timeline while you build, push or wait on Claude Code, and confetti drops when you ship.

![Timeline](docs/timeline.png)

![Character select](docs/picker.png)

## What it does

- Separate icons for push, pull, merge, build, test, commit, clone and install
- A slinging timeline, sparks on arrival, then PUSHED! or DONE!
- Hype words (SWARMING, ZERGING...) cycle behind the runner while Claude works
- 11 runners to choose from in the menu
- Resizes to fit the free space in your menu bar
- Showcase mode (left of the camera) for demos, on automatically while screen sharing

## Download and install

Needs macOS 13 or later (built on macOS 26). Designed for MacBooks with a notch.

1. Install Apple's command line tools (skip if you have them):

   ```sh
   xcode-select --install
   ```

2. Download and build:

   ```sh
   git clone https://github.com/EagleEyeIElover/hop.git
   cd hop
   sh install.sh
   ```

   Or use **Code > Download ZIP** on this page, unzip it, and run `sh install.sh` inside the folder.

This builds `~/Applications/Hop.app` and starts it. Click the little head in the menu bar to pick a runner or try a demo.

Hop asks for **Accessibility** access. It only uses it to see where the front app's menus end, so it can fit on the left of the camera.

Hop does not start at login by itself. To do that, add `~/Applications/Hop.app` under System Settings > General > Login Items.

## Animate your terminal commands (zsh)

Add this to `~/.zshrc`, then open a new terminal:

```sh
source ~/.hop/hop.zsh
```

This wraps `git`, `npm`, `pnpm`, `yarn`, `bun`, `cargo`, `swift` and `make`. For anything else:

```sh
hop-run task sleep 5
```

## Animate Claude Code

Merge the `hooks` from [claude-hooks.json](claude-hooks.json) into `~/.claude/settings.json`. If you already have hooks, add these alongside them instead of replacing the file.

## Uninstall

```sh
pkill -x Hop
rm -rf ~/Applications/Hop.app ~/.hop
```

Then remove the `source` line from `~/.zshrc` and the hooks from `~/.claude/settings.json`.

## Notes

The runners are fan-made parody pixel art. Hop is not affiliated with or endorsed by anyone depicted. The MIT license covers the code and grants no rights to anyone's name or likeness.
