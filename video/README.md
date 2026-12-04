# Backstage films

Three short explainer films, each rendered in English and Spanish into
`docs/assets/videos/`. They are HyperFrames projects (HTML + GSAP rendered to MP4).

| Folder | Film | Role | Length |
| --- | --- | --- | --- |
| `a-meeting/` | The meeting moment | The one to send to someone | 46 s |
| `c-pipeline/` | The pipeline | How it works, for developers | 52 s |
| `b-theater/` | The theater | Teaser | 40 s |

Shared material:

- `STORYLINES.md`: the three storylines.
- `LOOK.md`: palette, type, motion, copy rules and the end card shared by all films.
- `shared/snippets.html`: masks glyph, Backstage menu mock and end card to paste into a film.
- Each film has `SPEC.md` (shot list) and, for B and C, `REVIEW.md`.

## Languages

Every on-screen string is a root variable in the film's `index.html`. English is the
default; `langs/en.json` and `langs/es.json` hold the values and `langs/batch.json`
renders both. The app UI shown in the films stays in English in both cuts.

## Render

```bash
cd video/a-meeting
npx hyperframes check
npx hyperframes render --batch langs/batch.json -o "../../docs/assets/videos/a-meeting-{lang}.mp4" --crf 26
```

Same for `b-theater` and `c-pipeline`. Posters are single frames:

```bash
ffmpeg -ss 19 -i docs/assets/videos/a-meeting-en.mp4 -frames:v 1 -q:v 4 -vf scale=1280:-1 docs/assets/videos/a-meeting-en.jpg
```

## Audio

Music and sound effects come from the HeyGen audio catalog. The source files are
**not committed** (their licence terms have not been confirmed for redistribution);
each film's `.media/manifest.jsonl` records the provider and track ids. Before
re-rendering on a fresh clone, restore them into `assets/audio/` with
`npx hyperframes media-use resolve` (see the ledger for the original intents), or
render silent by removing the `<audio>` tags.
