# GitHub "About" for 1.2.0

Description (max 350 characters):

> Free PowerToys-style tools for macOS: custom window zones for big and ultrawide monitors, Keyboard Manager with Windows → Mac shortcuts, and Mouse Utilities (find my mouse, click highlighter, crosshairs). Native Swift menu bar app, open source.

Topics: keep the current 19 and add `mouse-utilities` (20 is GitHub's limit).

Apply on the Mac (gh logged in as the repo owner):

```bash
gh repo edit stelmach-systems/tessellarium \
  --description "Free PowerToys-style tools for macOS: custom window zones for big and ultrawide monitors, Keyboard Manager with Windows → Mac shortcuts, and Mouse Utilities (find my mouse, click highlighter, crosshairs). Native Swift menu bar app, open source." \
  --add-topic mouse-utilities
gh release edit v1.2.0 --repo stelmach-systems/tessellarium --notes-file docs/release-notes/1.2.0.md
```
