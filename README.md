# Moved

This plugin now lives in [ChrisHonniball/claude-plugins](https://github.com/ChrisHonniball/claude-plugins), the single marketplace for all of Chris's Claude plugins, at `plugins/testing-checklist/`. This repo is archived and kept only for its history.

---

# Testing checklist plugin for Claude

A Claude plugin that turns "let's test this" into an interactive, nested pass/fail checklist for anything from a one-line fix to a full PR, in any project.

This repo is also a plugin marketplace, so it can be added to Claude Code with one command, or synced to a Team or Enterprise organization from GitHub.

## What it does

- **"let's test this"** (or "test the PR", "give me test steps", and so on) builds a checklist from the code or change in the conversation. Main steps hold "Ensure…" checks, and the list scales to the size of the change: 1 to 3 steps for a small fix, 4 to 8 for a feature or PR.
- **Each check has Pass, Fail, Skip and Later buttons.** The selected button turns green, red, gray or purple. Fail, Skip and Later each open a note box that grows as you type.
- **Steps fold themselves** once every check in them is passed or skipped. Click a title to open a step again.
- **"Send results to Claude"** posts the results back into the chat. Claude goes through each failure with a likely cause and a fix.
- **"let's keep testing"** reposts the latest list with progress carried over. Fixed failures come back marked "Needs retest" with a "Fixed:" line, unfixed failures keep their notes, Later items carry over as reminders, and new checks get a "New" tag.
- **In a terminal** (Claude Code, where there's no interactive widget), it gives you the same checklist as markdown to fill in and paste back.

## What's in this repo

```
.claude-plugin/
  marketplace.json                 Lists the plugins in this repo (the marketplace "chrishonniball")
plugins/
  testing-checklist/
    .claude-plugin/plugin.json     Plugin manifest: name, version, description
    skills/test-checklist/SKILL.md The skill: instructions plus the checklist widget template
    README.md
dist/
  testing-checklist.plugin         The whole plugin, ready to upload to claude.ai
  test-checklist.zip               Just the skill, for Customize > Skills
scripts/
  build-zip.sh                     Rebuilds both files in dist/
```

## Install it

### For a whole Team or Enterprise organization

An Owner adds it from **Organization settings > Plugins & skills**. Cowork and Skills both need to be turned on for the organization. There are two ways:

- **Sync this GitHub repository as the organization's marketplace (recommended).** Members get updates whenever you push changes to the repo, with no re-uploading.
- **Upload `dist/testing-checklist.plugin`.** This is quicker to set up, but every update has to be uploaded again by hand.

From there, the Owner chooses who can see the plugin and can install it for everyone.

### For yourself, on claude.ai or the desktop app

1. Download [`dist/testing-checklist.plugin`](dist/testing-checklist.plugin).
2. Go to **Customize > Plugins**, select **Add > Upload plugin**, and upload the file.
3. Turn it on, then say "let's test this" in a chat about some code.

Plugins you add here are saved to your account, so they also work in Cowork and Claude Code. On a Team or Enterprise plan, open the plugin and select **Share** to give it to specific people, or submit it to your organization's library.

### In Claude Code

```
/plugin marketplace add ChrisHonniball/claude-plugin-testing-checklist
/plugin install testing-checklist@chrishonniball
```

Plugins installed this way stay on that machine and aren't added to your claude.ai account. If the repo is private, the machine's git needs access to it.

### Just the skill

If you'd rather not install a plugin, upload [`dist/test-checklist.zip`](dist/test-checklist.zip) under **Customize > Skills** instead.

### Moving from a personal copy

If you already have the `test-checklist` skill on your personal account, turn it off or delete it once the plugin is working. Two copies would both match "let's test this", and Claude might pick the old one.

## Making changes

1. Edit `plugins/testing-checklist/skills/test-checklist/SKILL.md`.
2. Bump `version` in `plugins/testing-checklist/.claude-plugin/plugin.json`: patch (1.0.1) for fixes, minor (1.1.0) for new features. Installs use the version to tell that an update is available.
3. Rebuild the packages:
   ```bash
   ./scripts/build-zip.sh
   ```
   If Claude Code is installed, the script also runs `claude plugin validate` first.
4. Commit and push. A GitHub-synced organization marketplace picks the change up from the repo. Manual uploads need the new `.plugin` file uploaded again.

### Rules for editing the widget template

The checklist is drawn by the HTML and JavaScript template inside `SKILL.md`. When you change it:

- **No comments inside the template.** The chat's inline widget renderer rejects code comments. Put explanations in the surrounding Markdown instead.
- **Set button colors from JavaScript with `!important`.** The chat's own button styles override class-based colors, which is why selected buttons once stayed gray. The `paint()` function handles this. A new button state needs an entry in `COL`, `PH`, `TAG` and `BTN`, and its own color.
- **Keep the results format stable.** The "Here are my test results:" message and its `[PASS]`/`[FAIL]`/`[SKIP]`/`[LATER]`/`[NEEDS RETEST]`/`[NOT TESTED]` tags are what Claude reads in keep-testing mode. Changing them means updating sections 4 and 5 of `SKILL.md` to match.

## Changelog

### 1.0.0

First release as a plugin. It includes:

- the nested pass/fail checklist, with notes per check and results sent back to the chat
- "let's keep testing," with "Needs retest" and "New" tags
- Skip and Later states, "How:" hints, and colored selected buttons
- note boxes that grow as you type
- steps that fold themselves once every check is passed or skipped
