# storyboard.json

All paths are relative to the storyboard's folder.

## Top level

| Field | Default | Meaning |
|---|---|---|
| `title` | `Onboarding` | Story title passed to archify. |
| `output` | `onboarding.mp4` | Output file. A `<name>.timeline.json` is written beside it. |
| `images` | `.` | Folder holding the screenshots named by `shot` clips, usually the docs image folder. |
| `voice` | `af_heart` | Kokoro voice. `af_*` and `am_*` are US English female and male; `bf_*` and `bm_*` are British. |
| `lang` | `en-us` | Kokoro language code. Use `en-gb` with British voices. |
| `speed` | `1.0` | Speech speed. Trim the script before raising this; above 1.15 sounds rushed. |
| `crf` | `24` | Final x264 quality. Higher is smaller. 24 gives about 6 MB per minute. |
| `palette` | neutral blue | Six colours, see below. |
| `subtitle_spelling` | none | Used only by `scripts/subtitles.py`: maps the spellings the narration needs for the voice to what subtitles should show, e.g. `{"A-P-D-U": "APDU", "e-seam": "eSIM"}`. |
| `decoration` | `corner` | What title, section and closing cards carry besides text: `corner` is a quarter circle at the bottom right, `chevrons` is one wide, tall chevron on the right, in the palette's optional `card` colour (default `accent`), which the card's heading takes too. The corner is in `tint`. |
| `views` | `{}` | Diagram views: `{"<id>": {"type": "architecture", "input": "features.json"}}`. `type` is any archify diagram type. |
| `clips` | required | The video, in order. |

## palette

Five brand colours from darkest to lightest, plus the background. Hex only.

| Key | Used for |
|---|---|
| `ink` | Headings, node text, strong strokes |
| `muted` | Body text, arrows, most node strokes |
| `accent` | Section labels, rules, emphasised arrows, the moving trace |
| `soft` | Dim text, lane strokes, bullets |
| `tint` | Fills, borders, the decorative corner |
| `background` | Page background, normally `#ffffff` |

If the user gives five colours, map them in order from darkest to lightest. `soft` and `tint` are too light for text; never put a caption in them.

## Clips

Every clip needs `type` and `say` (the narration). A clip lasts as long as its narration plus one second of padding.

### card

```json
{"type": "card", "kind": "title", "heading": "XTM", "sub": "Xray Test Manager",
 "lines": ["Onboarding", "What the app does, and what is new in 1.12.0"], "say": "Welcome to ..."}
```

Any clip may carry `chapter`, a short name: that clip starts a chapter, which runs to the next one. They are written into the MP4 as chapters (a player lists them as bookmarks) and beside it as `<output>.chapters.txt`, one `m:ss Name` line each, ready to paste into a video description. Without any, there are no chapters.

`kind` is `title`, `section` or `closing`. `label` (small text above the heading, such as "Part 1"), `sub` and `lines` are optional. A closing card draws `lines` as bullets.

### diagram

```json
{"type": "diagram", "view": "features", "title": "Edits wait for Commit",
 "body": "Changes are saved locally. Nothing reaches the server until you commit.",
 "focus": ["browse", "journal", "jira"], "trace": {"edges": ["x-edit", "x-commit"]},
 "badge": "New in 1.12.0", "say": "Almost every edit is saved as a pending change."}
```

- `view`: an id from `views`.
- `title` (120 characters at most) and `body` (240 at most) are drawn above the diagram.
- `focus`: node ids the camera frames. Give it on every clip.
- `trace`: `edges` are connection ids animated in order; add `"action": "parallel"` to run them together.
- `badge`: optional chip beside the title, 24 characters at most.

All diagram clips of one view are rendered as one archify story, in storyboard order, then cut apart, so the limits are per view: 16 clips and 180 seconds. A clip's narration must run at least 1.5 seconds, because archify needs 2.5 seconds per step.

### shot

```json
{"type": "shot", "label": "Part 1 · Commit", "title": "Pending changes",
 "imgs": [{"img": "pending.png", "caption": "Every edit with its old and new value"}],
 "say": "The pending changes dialog lists every edit."}
```

`imgs` share the narration time evenly, so order them to match the order the narration mentions them. Each image is fitted into a 1280 by 800 frame; 16:10 captures fill it exactly.
