# Test checklist skill for Claude

A Claude skill that turns "let's test this" into an interactive, nested pass/fail checklist for anything from a one-line fix to a full PR, in any project.

## What it does

- **"let's test this"** (or "test the PR", "give me test steps", and so on) builds a checklist from the code or change in the conversation. Main steps hold "Ensure…" checks, and the list scales to the size of the change: 1 to 3 steps for a small fix, 4 to 8 for a feature or PR.
- **Each check has Pass, Fail, Skip and Later buttons.** The selected button turns green, red, gray or purple. Fail, Skip and Later each open a note box that grows as you type.
- **Sections fold themselves** once every check in them is passed or skipped. Click a title to open it again.
- **"Send results to Claude"** posts the results back into the chat. Claude goes through each failure with a likely cause and a fix.
- **"let's keep testing"** reposts the latest list with progress carried over. Fixed failures come back marked "Needs retest" with a "Fixed:" line, unfixed failures keep their notes, Later items carry over as reminders, and new checks get a "New" tag.
- **In a terminal** (Claude Code, where there's no interactive widget), it gives you the same checklist as markdown to fill in and paste back.

## What's in this repo

```
test-checklist/
  SKILL.md            The skill itself: instructions plus the widget template
dist/
  test-checklist.zip  Ready-to-upload package for claude.ai and the desktop app
scripts/
  build-zip.sh        Rebuilds the zip from test-checklist/
```

## Install it

### claude.ai and the desktop app (personal or team account)

1. Download [`dist/test-checklist.zip`](dist/test-checklist.zip).
2. In Claude, go to **Customize > Skills**, click **+**, and upload the zip.
3. Make sure the skill is switched on, then say "let's test this" in a chat about some code.

Skills require code execution to be enabled on the account.

**Sharing it with a team:** on Team and Enterprise plans, you can share an uploaded skill with specific colleagues, or publish it so it's available to the whole organization. If your organization reviews skills before they're published, you'll pick how it's offered (available to install, installed by default, or required).

**Moving from a personal account to a team account:** once the team copy is installed and working, turn off or delete your personal copy. Two skills with the same name and description would both match "let's test this", and Claude might use the old one.

### Claude Code

Skills turned on in your Claude account also load in Claude Code when you sign in with the same account, so there's usually nothing to install.

To install it by hand instead, copy the folder into one of these places:

- **For just you, in every project:** `~/.claude/skills/test-checklist/`
- **For everyone working in one repo:** `<your-repo>/.claude/skills/test-checklist/` (commit it so teammates get it too)

## Making changes

1. Edit `test-checklist/SKILL.md`.
2. Rebuild the zip:
   ```bash
   ./scripts/build-zip.sh
   ```
3. Commit both the changed `SKILL.md` and the new zip.
4. Upload the new zip in **Customize > Skills**. If Claude reports that a skill with that name already exists, replace it, or delete the old one first.

### Rules for editing the widget template

The checklist is drawn by the HTML and JavaScript template inside `SKILL.md`. When you change it:

- **No comments inside the template.** The chat's inline widget renderer rejects code comments. Put explanations in the surrounding Markdown instead.
- **Set button colors from JavaScript with `!important`.** The chat's own button styles override class-based colors, which is why selected buttons once stayed gray. The `paint()` function handles this. A new button state needs an entry in `COL`, `PH`, `TAG` and `BTN`, and its own color.
- **Keep the results format stable.** The "Here are my test results:" message and its `[PASS]`/`[FAIL]`/`[SKIP]`/`[LATER]`/`[NEEDS RETEST]`/`[NOT TESTED]` tags are what Claude reads in keep-testing mode. Changing them means updating sections 4 and 5 of `SKILL.md` to match.

## Changelog

- **Auto-fold:** a step folds once every check in it is passed or skipped. Steps that are already complete start folded.
- **Expanding notes:** every note box is a text area that grows as you type.
- **Skip and Later states,** "How:" hints for checks that need explaining, and colored selected-button states.
- **Keep testing:** carries progress across rounds, with "Needs retest" and "New" tags.
- **First version:** nested pass/fail checklist with notes per check and results sent back to chat.
