# GitHub "About" for 1.3.0

Description (max 350 characters):

> Free PowerToys-style tools for macOS: window zones for big and ultrawide monitors, Keyboard Manager with Windows → Mac shortcuts, Mouse Utilities and Always On Top (pin any window or float a live preview). Native Swift menu bar app, open source.

Topics: 20 is GitHub's limit. Swap `tiling` (Tessellarium isn't a tiling window manager) for `always-on-top`.

Apply on the Mac (gh logged in as the repo owner):

```bash
gh repo edit stelmach-systems/tessellarium \
  --description "Free PowerToys-style tools for macOS: window zones for big and ultrawide monitors, Keyboard Manager with Windows → Mac shortcuts, Mouse Utilities and Always On Top (pin any window or float a live preview). Native Swift menu bar app, open source." \
  --remove-topic tiling --add-topic always-on-top
gh release edit v1.3.0 --repo stelmach-systems/tessellarium --notes-file docs/release-notes/1.3.0.md
```
