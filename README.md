# onboarding-video

A Claude Code skill that builds a narrated onboarding, product-tour or "what's new" video (1080p MP4) for an application, from its docs, changelog and screenshots.

One `storyboard.json` becomes the video: a title card, an agenda, animated archify diagram clips with camera focus, real screenshots as the walkthrough, a closing card, and [Kokoro-82M](https://github.com/thewh1teagle/kokoro-onnx) text-to-speech narration, all in a brand palette. The build also writes MP4 chapters (and a chapters list), and a script writes SRT subtitles.

## Install

```bash
git clone <this repository> ~/.claude/skills/onboarding-video
bash ~/.claude/skills/onboarding-video/scripts/setup_tts.sh   # once: Kokoro-82M into ~/.cache/onboarding-video/tts
```

It needs `ffmpeg`, `node`, Chrome or Chromium, and the companion `archify` skill (for the diagram clips) at `~/.claude/skills/archify`.

## Use

Ask Claude for an onboarding video, a feature walkthrough or a release-highlights video; `SKILL.md` has the workflow. By hand:

```bash
~/.cache/onboarding-video/tts/venv/bin/python scripts/build.py <folder>/storyboard.json
python3 scripts/subtitles.py <folder>/storyboard.json <folder>/<video>.timeline.json
```

`references/storyboard.md` lists every storyboard field, and `assets/` has an example storyboard and diagram. Card decoration (`corner` or `chevrons`), chapters and subtitle spelling are all storyboard keys.
