---
name: onboarding-video
description: Build a narrated onboarding, product-tour or "what's new" release video (1080p MP4) for any application, from its docs, changelog and screenshots. Combines a title screen, section cards, animated archify diagrams with camera focus, real UI screenshots as a walkthrough, a closing screen, and Kokoro-82M text-to-speech narration, all in a brand palette. Use this whenever the user asks for an onboarding video, feature walkthrough video, product intro, release or version highlights video, demo reel, or a narrated explainer of an app, even if they only say "make a video introducing X" or "video of what's new in 2.0". Requires the companion archify skill for diagram clips.
---

# Onboarding video

Produces one MP4 from a `storyboard.json`: narration first, then every visual is cut to the length of its narration. `scripts/build.py` does the deterministic work; your job is the research, the storyboard, the screenshots and the review.

A formal video has this shape, and users expect it without asking:

1. Title card
2. Section card, then per feature: a diagram step (the concept) followed by screenshots (what it looks like in the app)
3. A second section for what is new in the release, same pattern, kept separate from the existing features
4. A "get started" screenshot and a closing card

## 1. Research before writing anything

- **Pin the version.** Read the changelog and the version file (`package.json`, `wails.json`, `pyproject.toml`, tags). If the version the user named does not match the current release, or matches a sibling app in a monorepo, say which one you are using and why. A wrong version wastes the whole render.
- **Take claims from the docs and changelog only.** Every narrated sentence should be traceable to a line you read. Do not embellish.
- **Inventory screenshots.** List the docs image folder and map one or more images to every feature in the storyboard. Note which features have none.
- **Collect the brand palette** if the user gave one; otherwise use the default.

## 2. Screenshots

Every feature gets a screenshot. If one is missing, capture it, add it to the user docs where that feature is described, and then use it. Read `references/screenshots.md` before running an app to capture; it covers demo data, matching the existing viewport, and the cleanup that running dev tooling requires.

Features with no screen of their own (retry logic, data that survives a sync) stay diagram-only. Say so in the handoff instead of inventing a picture.

## 3. Diagrams

Author one archify diagram JSON per section (usually `architecture`), following the archify skill's own authoring references. Two things matter for video that do not matter for a static diagram:

- **Lay it out wide, about three rows.** The frame is 16:9. A tall auto-layout leaves most of the frame empty and the labels unreadable; give components explicit `pos` in a wide grid instead.
- **Give every connection an `id`.** Steps trace edges by id.

Keep it to roughly 8 to 10 nodes. The diagram is a map the camera moves around, not the full architecture.

## 4. Write the storyboard

Copy `assets/storyboard.example.json` and read `references/storyboard.md` for every field. The rules that matter most:

- **Give every diagram clip a `focus`.** The camera only moves when a step names nodes, so a clip without `focus` holds the previous framing and the video feels static. Use all nodes for an overview step, two to four for a feature, and add a `trace` over the edges being described.
- **One view per section.** archify caps a story at 16 steps and 180 seconds, and morphing shared nodes between views hides them for the rest of the story. Separate views are cut together cleanly instead.
- **Write narration for the ear.** Spell acronyms as letters ("X T M", "U R L"), write versions as words ("one point twelve"), keep sentences short, and put commas where you want a breath. One or two sentences per clip.
- **Respell what the voice gets wrong.** Check by ear, or by the phonemes `kokoro_onnx.tokenizer.Tokenizer().phonemize(text, 'en-us')` gives. Separate letters with hyphens for a run ("A-P-D-U", "P-D-F"), and spell a word as it sounds ("e-seam" for eSIM). Add `subtitle_spelling` so subtitles still show the real names.
- **Open with an agenda.** After the title, a section card that lists the segments, and `chapter` on the first clip of each segment (see `references/storyboard.md`).
- **Pair them.** A diagram clip says the idea in one sentence; the shot clip after it says what the viewer is looking at. Up to three screenshots can share one narration; more than that flashes by.
- Aim for three to five minutes in total.

## 5. Build

```bash
bash <skill>/scripts/setup_tts.sh                      # once; installs Kokoro-82M into ~/.cache/onboarding-video/tts
~/.cache/onboarding-video/tts/venv/bin/python <skill>/scripts/build.py <folder>/storyboard.json
```

Put the storyboard, the diagram JSONs and the output in one folder (`.archify/story-<slug>-<timestamp>/` in the working directory fits archify's convention). The build takes several minutes, so run it in the background. It needs `ffmpeg`, `node`, Chrome or Chromium (pass `--chrome` or set `ARCHIFY_CHROME` if it is not found), and the archify skill (`--archify-dir` if it is not at `~/.claude/skills/archify`).

The script themes a private copy of archify with the palette. Never edit the installed archify skill.

If archify rejects a view, the script prints its diagnostic. The usual causes are an unknown node or edge id in `focus` or `trace`, or a story over the limits.

## 6. Review before handing over

A build that exits 0 can still look wrong. Run:

```bash
bash <skill>/scripts/contact_sheet.sh <video.mp4> <video.timeline.json> <scratch-dir>
```

Read the sheets it writes and check:

- the diagram fills the frame and its labels are legible
- every node is present in every diagram frame
- each screenshot is the right one and its caption matches
- the printed background colour matches the palette background on every clip (a grey value means a colour-range problem; a diagram node under the sample point is a false alarm)

Fix the storyboard or diagram and rebuild. Then report honestly: which frames you looked at, and that you have not listened to the narration, since you cannot.

The build also writes `<video>.chapters.txt` and puts the same chapters in the MP4. For subtitles run `python3 <skill>/scripts/subtitles.py <storyboard.json> <video.timeline.json>`, which writes an `.srt` beside the timeline; cue times are an estimate, so say you did not play it with the subtitles on.

## 7. Deliver

Give the MP4 path. If the user wants it remotely and an artifact publishing tool is available, publish a one-page `index.html` with a `<video>` tag next to the MP4; keep the file under 32 MB (raise `crf` in the storyboard to shrink it).

In the handoff, list any docs you changed, features left without a screenshot, anything you installed to run the app, and that nothing is committed unless asked.
