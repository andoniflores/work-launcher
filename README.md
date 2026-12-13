# work-launcher

A lightweight project launcher for `zsh` + VS Code + Antigravity (`agy`).

Map short project names to directories per machine, then run `work <name>` to:
1. `cd` into the project in your current shell
2. Automatically configure `.vscode/tasks.json` (if missing) so VS Code opens a terminal running `agy` on folder open—and add `.vscode/tasks.json` to `.git/info/exclude` so `git status` stays clean
3. Open the project in VS Code (`code`)

Project mappings are stored locally on each machine in `~/.config/work/projects` so different computers can have different folder layouts.

## Quick Install

```bash
git clone <your-repo-url> ~/projects/work-launcher
cd ~/projects/work-launcher
./install.sh
exec zsh
```

* Use `./install.sh --link` if you want symlinks back to the cloned repo (handy if you pull updates with `git pull`).
* Use `./install.sh --uninstall` to remove the binary, zsh hook, and wrapper (preserves `~/.config/work/projects`).

### Prerequisites
* `bash`, `zsh`, and `git`
* VS Code CLI (`code`) on your `PATH`
* Antigravity CLI (`agy`) on your `PATH` (for the auto-start task)
* In VS Code, click **Allow** when prompted for automatic tasks the first time a project folder opens (or enable `task.allowAutomaticTasks` in VS Code user settings).

## Usage

```bash
# Save a project mapping (omit path to use the current directory)
work add tranki ~/andoniflores/projects/tranki
work add api

# Switch to a project (cd + auto-agy task + open VS Code)
work tranki

# Skip creating .vscode/tasks.json for a specific launch
work api --no-agy

# List, inspect, or remove mappings
work ls
work path tranki
work rm api
```

Tab completion in `zsh` completes both saved project names and subcommands (`add`, `rm`, `ls`, `path`, `help`).
