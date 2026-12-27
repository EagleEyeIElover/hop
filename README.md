# Hop

A tiny 2-bit loading bar for your Mac's menu bar, next to the notch. A little guy sprints along a timeline while you build, test, install or push, from any terminal, editor or coding agent, and confetti drops when you ship. No Xcode or setup needed.

![Hop running, landing with sparks, then PUSHED!](docs/demo.png)

![Character select](docs/picker.png)

## What it does

- Separate icons for push, pull, merge, build, test, commit, clone and install
- A slinging timeline, sparks on arrival, then PUSHED! or DONE!
- Hype words (SWARMING, ZERGING...) cycle behind the runner while Claude works
- 11 runners to choose from in the menu
- Resizes to fit the free space in your menu bar
- Showcase mode (left of the camera) for demos, on automatically while screen sharing

## Download and install

> [!IMPORTANT]
> **macOS will block Hop if you download it in a browser, and it asks for permission.**
> - Hop isn't notarized by Apple. To allow it, open it once, then go to **System Settings > Privacy & Security**, scroll down and click **Open Anyway**.
> - Hop asks for **Accessibility** access so it can fit beside the camera. Turn it on under **System Settings > Privacy & Security > Accessibility**.
>
> The Terminal command below avoids the block, but Hop still asks for Accessibility.

Needs macOS 13 or later, on Apple silicon or Intel. Designed for MacBooks with a notch. **You don't need Xcode or any developer tools.**

Open Terminal, paste this and press Return:

```sh
curl -fsSL https://raw.githubusercontent.com/EagleEyeIElover/hop/main/get.sh | sh
```

It downloads the ready-built app into `~/Applications` and starts it. Run it again to update.

### Or download by hand

1. Download [Hop.zip](https://github.com/EagleEyeIElover/hop/releases/latest/download/Hop.zip) and unzip it.
2. Move `Hop.app` into the `Applications` folder inside your home folder (create it if it isn't there).
3. Open it. Hop isn't notarized by Apple, so macOS blocks it the first time: go to **System Settings > Privacy & Security**, scroll down and click **Open Anyway**.

To use the zsh add-on after a manual install, copy `hop.zsh` from the download into a folder named `.hop` in your home folder.

Click the little head in the menu bar to pick a runner or try a demo.

Hop asks for **Accessibility** access. It only uses it to see where the front app's menus end, so it can fit on the left of the camera.

Hop does not start at login by itself. To do that, add `~/Applications/Hop.app` under System Settings > General > Login Items.

## Automatic detection

Once Hop is running, it spots builds, tests and installs by watching the processes on your Mac, so it works from any terminal, shell, editor or coding agent with no setup. It knows Xcode, Swift, C/C++ (clang, gcc, make, cmake, ninja), Rust, Go, Java and Kotlin (javac, Gradle, Maven), npm/pnpm/yarn/bun, tsc, Vite, Next.js, webpack, Flutter, .NET, Docker, pytest, Jest, Vitest, pip, Homebrew and `git push/pull/clone`.

Limits:
- It only sees work on this Mac, not cloud CI or SSH sessions.
- It can't see whether a detected job failed, so it shows the done message either way.
- Jobs shorter than about 1.5 seconds are ignored, as are dev servers and watch modes.

Missing a tool? Add it to `classify` in [Watcher.swift](Watcher.swift), add a line to [test.sh](test.sh), and run `sh install.sh && sh test.sh`.

## Failure detection in zsh (optional)

To also show when a command fails, and to animate commits and merges, add this to `~/.zshrc`, then open a new terminal:

```sh
source ~/.hop/hop.zsh
```

This wraps `git`, `npm`, `pnpm`, `yarn`, `bun`, `cargo`, `swift` and `make`. For anything else:

```sh
hop-run task sleep 5
```

## Animate Claude Code

Builds are detected without this. The hooks add the pacing runner while Claude Code is working on a reply, and need `python3`, which comes with the Command Line Tools.

Merge the `hooks` from [claude-hooks.json](claude-hooks.json) into `~/.claude/settings.json`. If you already have hooks, add these alongside them instead of replacing the file.

## Build from source (developers only)

Not needed if you installed Hop with the steps above. To change the code and rebuild it, you need Apple's Command Line Tools (`xcode-select --install`), not the full Xcode app.

```sh
git clone https://github.com/EagleEyeIElover/hop.git
cd hop
sh install.sh
```

## Uninstall

```sh
pkill -x Hop
rm -rf ~/Applications/Hop.app ~/.hop
```

Then remove the `source` line from `~/.zshrc` and the hooks from `~/.claude/settings.json`.

## Notes

The runners are fan-made parody pixel art. Hop is not affiliated with or endorsed by anyone depicted. The MIT license covers the code and grants no rights to anyone's name or likeness.
