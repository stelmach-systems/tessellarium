# GitHub "About" for 1.4.0

Description (max 350 characters):

> Free PowerToys-style tools for macOS: window zones for big and ultrawide monitors, Keyboard Manager with Windows → Mac shortcuts, Mouse Utilities, Always On Top and PowerRename (bulk rename files with regex and a live preview). Native Swift menu bar app, open source.

Topics: 20 is GitHub's limit. Swap `open-source` (the description and license already say it) for `bulk-rename`.

Apply on the Mac (gh logged in as the repo owner):

```bash
gh repo edit stelmach-systems/tessellarium \
  --description "Free PowerToys-style tools for macOS: window zones for big and ultrawide monitors, Keyboard Manager with Windows → Mac shortcuts, Mouse Utilities, Always On Top and PowerRename (bulk rename files with regex and a live preview). Native Swift menu bar app, open source." \
  --remove-topic open-source --add-topic bulk-rename
gh release edit v1.4.0 --repo stelmach-systems/tessellarium --notes-file docs/release-notes/1.4.0.md
```
