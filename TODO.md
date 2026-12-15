# TODO / Roadmap

## Planned: `work update` subcommand

Allow users to update an existing `work-launcher` installation from anywhere by running `work update` instead of manually locating the repo, pulling, and re-running `./install.sh`.

### Implementation Plan
1. **Persist install metadata in `install.sh`**
   - Save `repo_dir=<abs-path-to-repo>` and `install_mode=link|copy` in `~/.config/work/config` during `./install.sh`.
   - Keep existing `default_harness` and `~/.config/work/projects` untouched.
2. **Add `work update` in `bin/work`**
   - Reserve `update` in `is_reserved_name`.
   - Resolve `repo_dir` from `~/.config/work/config` (with a fallback via `readlink -f` on `~/.local/bin/work` for older `--link` installs; if not found, print a clear message telling the user to run `./install.sh` once from their cloned repo).
   - Verify `repo_dir` is a clean git working tree (abort with a clear message if uncommitted changes exist so user edits aren't clobbered).
   - Run `git -C "$repo_dir" pull --ff-only`.
   - If installed in `copy` mode (or `~/.local/bin/work` is not a symlink), re-run `"$repo_dir/install.sh" --no-prompt` to refresh `~/.local/bin/work` and `~/.config/work/work.zsh` without re-prompting for default harness.
   - If installed in `link` mode, symlinks already point to the updated repo files.
3. **Update `shell/work.zsh`**
   - Route `update` directly to `bash "$HOME/.local/bin/work" "$@"` (not `--resolve`).
   - After `work update` succeeds, automatically re-source `~/.config/work/work.zsh` in the current shell so the updated `work` function and completions take effect immediately (no manual `exec zsh` needed).
   - Add `update` to `_work` zsh tab completion.
4. **Update `README.md`**
   - Add an **Updating** section documenting `work update` as well as manual update instructions for older installations.
5. **Test**
   - Cover both `--link` and copy installs, dirty-repo protection, missing `repo_dir` fallback, and zsh re-sourcing in an isolated temp `HOME`.

## Workflow Notes
- Always do feature work on a feature branch (not `main`) and open a PR with `gh`.
