# Omarchy AI Launcher

An Omarchy bar plugin that keeps the project-first workflow:

1. Pick a project folder.
2. Choose `Desktop app` or `CLI agent`.
3. Choose one of the installed AI tools.
4. Launch it in that project folder.

The lists are discovered at launch time. Desktop apps come from the user's and
system `.desktop` files. CLI agents come from Omarchy's `omarchy-agent-*.desktop`
entries and are shown only when their command is installed.

## Local install

This repo is already structured as an Omarchy plugin. To install the local copy:

```bash
omarchy plugin validate /home/ydoucare/Projects/omarchy-plugins/omarchy-plugin-ai-launcher
mkdir -p ~/.config/omarchy/plugins/ydoucare.ai-launcher
cp -a /home/ydoucare/Projects/omarchy-plugins/omarchy-plugin-ai-launcher/. ~/.config/omarchy/plugins/ydoucare.ai-launcher/
omarchy plugin validate ~/.config/omarchy/plugins/ydoucare.ai-launcher
omarchy bar put ydoucare.ai-launcher --section right
omarchy-shell shell reloadPlugins
```

The bar widget runs the copy inside its own plugin directory, so the published
plugin does not depend on a hard-coded home directory. The existing
`Super+Ctrl+Shift+A` shortcut is also kept working through the same launcher
logic at `~/.local/bin/omarchy-ai-launcher`.

## Removal

To remove the installed plugin:

```bash
omarchy plugin disable ydoucare.ai-launcher
omarchy plugin remove ydoucare.ai-launcher
```

## Commands used

For a CLI selection named `<agent>` the launcher changes to the selected folder
and runs:

```bash
/usr/bin/omarchy-agent --agent <agent> --app-id=org.omarchy.<agent>
```

For a desktop selection it changes to the folder and runs:

```bash
gio launch <desktop-entry> <project-folder>
```

The system Omarchy dispatcher is used explicitly because a user-local wrapper
may have different flags.

## Publish/upload

Omarchy third-party plugins are distributed as public Git repositories with
`manifest.json` at the repository root. From this repository, publish it once:

```bash
cd /home/ydoucare/Projects/omarchy-plugins/omarchy-plugin-ai-launcher
git add .
git commit -m "Prepare AI Launcher for publication"
gh repo create omarchy-ai-launcher --public --source=. --remote=origin --push
```

After publishing, install it from any Omarchy machine with:

```bash
omarchy plugin add https://github.com/quantum0909/omarchy-ai-launcher.git --enable
```

Future source updates only require `git add`, `git commit`, and `git push`.

## Research and safety

The Omarchy plugin and agent-dispatcher documentation used for this project was
retrieved with Scrapling's AI-targeted extractor from the official Omarchy
repository. The captured notes and source links are in
[`docs/agent-sources.md`](docs/agent-sources.md).

The launcher does not fetch or execute downloaded agent code. It reads local
desktop metadata, passes the selected project path as an argument, and uses
Omarchy's normal agent dispatcher.
