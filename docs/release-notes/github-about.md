# GitHub "About" for 1.5.0

Description (max 350 characters), naming all six tools:

> Free PowerToys-style tools for macOS: Zones (window zones for big and ultrawide monitors), Keyboard Manager with Windows → Mac shortcuts, Mouse Utilities, Always On Top, PowerRename (bulk rename) and Workspaces (open app sets into their zones). Native Swift menu bar app, open source.

Topics: 20 is GitHub's limit. Swap `productivity` (too broad to bring anyone here) for `workspaces`.

Apply on the Mac (gh logged in as the repo owner):

```bash
gh repo edit stelmach-systems/tessellarium \
  --description "Free PowerToys-style tools for macOS: Zones (window zones for big and ultrawide monitors), Keyboard Manager with Windows → Mac shortcuts, Mouse Utilities, Always On Top, PowerRename (bulk rename) and Workspaces (open app sets into their zones). Native Swift menu bar app, open source." \
  --remove-topic productivity --add-topic workspaces
gh release edit v1.5.0 --repo stelmach-systems/tessellarium --notes-file docs/release-notes/1.5.0.md
```
