# ecarbon — working notes

Vector PDF plan set in → traceable bill of quantities + A1–A3 embodied carbon
out. Built for the Edmonton Unlimited *Built World Tech* challenge, sponsor
Landmark Homes.

**Read [docs/HANDOFF.md](docs/HANDOFF.md) before changing anything.** It
carries the context that is not recoverable from the code.

State: **747 tests (202 need the full catalogue), ruff clean**, deployed at https://ecarbon.vercel.app
(press *Continue as a guest*; each visitor gets a private workspace, and the API is open without a token).

---

## Finals workstreams (until Fri 27 Nov): start here

Two people build the finals submission in parallel, each with their own agent.
**Run `git branch --show-current` first:**

- **`finals/reading`**: you are **Stream A** (the tool reads any plan set,
  anywhere: global conventions, imperial, vision fallback). Read
  [docs/finals/SHARED.md](docs/finals/SHARED.md), then
  [docs/finals/READING.md](docs/finals/READING.md).
- **`finals/product`**: you are **Stream B** (anyone can use and trust it:
  guided fallback, regional factors, units toggle, accuracy, submission).
  Read [docs/finals/SHARED.md](docs/finals/SHARED.md), then
  [docs/finals/PRODUCT.md](docs/finals/PRODUCT.md).
- **Any other branch:** ask which stream before changing code.

Then:
- Only edit files your stream owns (the table in SHARED.md). Cross-stream asks
  go under "Requests" in SHARED.md.
- `git merge origin/main` before each task.
- Land work as small PRs into `main`.
- Tick your checklist items in the PR that lands them, so the other agent sees
  progress after a pull.
- Never open the holdout corpus sets if you are Stream A.

---

## Hard constraints

**The CMHC catalogue must never be committed. This repo is public.**
CMHC prohibit "distributing, licensing, selling, or otherwise making
available any Designs", so a commit here is ungated public distribution. The
data lives at `$EC_DATA` (default `~/ec-data/cmhc`). Before every commit:

```bash
git status --short | grep -iE "CMHC|landmark|\.pdf|\.ifc|\.h2k|\.dwg|\.ctb|reference/|deploy/data|_prebuilt|web/dist"
```

A hit means stop. The same goes for every plan set in the global corpus
(`corpus/sources.yaml` lists URLs only; the files live in `~/ec-data/global/`).
Shipping plan sets inside the *deployed image* is a
separate thing and is fine — the image builds from `deploy/data/`, which is
gitignored.

**`ecarbon/models.py` is a frozen contract.** Its JSON shape is what the API,
the report and saved takeoffs share. Don't edit it; work around it and say so.

**`tests/test_alberta_gate.py` pins the scored region.** Every extraction
module is shared, so a change for one province silently moves another. If a
gate number moves it is a regression until proven otherwise, and the proof
goes in the commit message.

**Never rewrite history or force-push.** Two people push to this repo. The
old `mvp` branch is kept as the tag `archive/mvp`.

## Before you believe a UI change worked, look at it

Eight bugs here were found by screenshotting rather than reasoning; three
would have shipped broken, including two `ReferenceError`s that blanked the
entire app (both a `const` read above its declaration). Build, serve,
screenshot, and **open the PNG**:

```bash
cd web && npx vite build --logLevel error
cd .. && EC_DATA="$PWD/deploy/data" ECARBON_WARM=0 \
  .venv/bin/python -m uvicorn ecarbon.api.main:app --port 8000 &
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless \
  --disable-gpu --no-sandbox --hide-scrollbars --screenshot=/tmp/shot.png \
  --window-size=1500,1400 --virtual-time-budget=35000 \
  "http://localhost:8000/?plan=AB_Fourplex_01"
```

Deep links exist so dialogs can be reviewed at all: `?plan=`, `?trace=`,
`?upload=1`, `?view=carbon`, `?turn=<deg>`.

## Commands

```bash
.venv/bin/python -m pytest                 # 747 tests, ~10 min
.venv/bin/python -m ruff check ecarbon scripts tests deploy
.venv/bin/python scripts/run_pipeline.py   # all 53 sets
.venv/bin/python scripts/audit_discards.py # what each stage throws away

deploy/vercel/build.sh /tmp/ecarbon-vercel  # code + built UI + staged plan sets
cd /tmp/ecarbon-vercel && vercel deploy --prod --yes
```

Hosted on Vercel's free Hobby plan (FastAPI as one Python function, 2 GB,
300 s). Takeoffs are prebuilt into the deployment; massing, traces and sheet
renders build on first request and live in function memory, so a cold
instance is slower on its first click. Request bodies cap at 4.5 MB, so most
plan-set uploads will not fit; the three bundled sets always work. The old
Fly.io setup (`fly.toml`, `Dockerfile`, `deploy/warm.sh`) is kept for any
Docker host but is no longer deployed.

## What this project is for

It refuses to guess, and that is the point rather than a side effect.

- **measured** = off the linework, **inferred** = computed from something the
  drawing states, **assumed** = a standard stood in. Three different claims,
  never blurred.
- Cladding and roofing carry no carbon, because the drawings say
  "placeholder". The range is priced and the decision handed back.
- The total is given twice, with and without the inferred partitions.
- A trace says how strong it is; sheet-only highlights nothing rather than
  pointing at a guess.

A change that makes the tool quieter about its own uncertainty is probably
the wrong change.
