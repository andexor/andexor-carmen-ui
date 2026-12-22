# andexor-carmen-ui: the Carmen web app

The front end of Andexor Carmen. `andexor-carmen-api`, checked out beside this repo, governs the Carmen family: it holds the master Product Requirements Document (PRD), the common data model, and the Spec Kit constitution.

Read, in this order, before doing anything here:

1. `../andexor-carmen-api/CLAUDE.md`: the conventions of the Carmen repos.
2. `../andexor-carmen-api/PRD.md`, Part I ("Master 1" to "Master 14"): what Carmen is, for both apps.
3. `../andexor-carmen-api/db/README.md`: the common data model. Use its names unchanged.
4. `PRD.md` in this repo: what this app must do. It refines Part I and may not contradict it.
5. `specs/` here: what changed since the PRD was frozen. Where a spec and a PRD differ, the spec governs. The same holds for `../andexor-carmen-api/specs/`.
6. `.specify/memory/constitution.md`: written in `andexor-carmen-api` and copied here. Never edit it here.

The PRD is frozen after its first commit. A new requirement, and any change to what the PRD says, goes through Spec Kit: specification, plan, tasks, implement. The feature backlog is section 12 of `PRD.md`; specify features in that order. Spec folders `001` and up carry the backlog's numbers.

A change that needs the API, the data model, the master PRD, or the constitution starts with an issue and a pull request in `andexor-carmen-api`. The API contract is the OpenAPI 3.1 document the API generates (`/api/openapi.json`).

## Standing conventions for the Carmen repos

The conventions in `andexor-glimpse-main/CLAUDE.md` apply here unchanged: naming, lowercase identifiers, UPPERCASE System Reference Table (SRT) codes, uppercase CSS hex colors, names spelled out on first use, Workers Routes (never Custom Domains), observability at full sampling, robots rules, the stack, and Spec Kit. Carmen-specific points:

1. **Hostnames.** `carmen.andexor.net` for production and `carmen-preview.andexor.net` for preview. On each, `/api/*` goes to the API Worker and `/*` to `andexor-carmen-ui` (`andexor-carmen-ui-preview` in preview). One Cloudflare Access application per hostname covers both. Nothing is served from `workers.dev`.
2. **Few required fields.** Master 7 lists the only fields a form may require, as refined by the API's specs (PRD section 4.1).
3. **Automation applies, a person can change it** (constitution VII). Research and scoring need no approval. What a person entered, changed, cleared, or deleted is never replaced by automation.
4. **Preview is gated** behind Cloudflare Access.
5. **Positive wording.** Rubric questions, answers, and facts are worded so that yes or true is the good outcome. The UI never inverts an answer.

## Working in this repo

- Show everything, and say how much (Ed, 2026-12-05, `specs/021-lists-and-empty-sections/spec.md`): every list says how much, "Runs: 4" when it fits on one page and "Runs: 11-20 of 132" when it is paged (`specs/025-company-screen/spec.md`), 10 rows a page under 768 px and 100 above, with no page size selector; no section is hidden or collapsed because it is empty, and it says "None". Never leave a person to guess whether something is missing. Design the answer to the next question into the screen.
- Every screen (Ed, 2026-12-06, `specs/025-company-screen/spec.md`): every field has a visible label, and a checkbox's text toggles it; phone numbers read XXX-XXX-XXXX; a recommendation is the design system's Badge, never styled as a button; body text is 18 px, legends 14 px, every font size even, `font` never in its short form, headings in Play; every section heading is one `h2` element and class for the whole app; a button's text is a verb or a verb and a noun and nothing else; buttons, headings, and field labels are in Title Case with every word capitalized ("Add Task", "Need By Service"); spacing comes from one stack rule and a test fails for neighbours under 8 px apart; a value saves quietly on blur, and after 2 seconds with no typing, with no toast; the brand carries the Andexor logo; there are no keyboard shortcuts. Each has one shared helper or component, and a test that fails when it is bypassed (from feature 001 on).
- A search with one result opens it (Ed, 2026-12-05, `specs/022-search/spec.md`): every search and lookup in the app. A result list appears only for none or more than one.
- A person's choices are stored in the database (Ed, 2026-12-05, `specs/023-saved-views/spec.md`): every view setting goes to `/me/preferences`, never only to a cookie or browser storage, and is applied each time the view is shown, filters and search text included. Browser storage holds unsent text only.
- Node.js and npm; Next.js static export; Prettier with 4 spaces; Vitest and Playwright.
- Cloudflare: Wrangler for what a `wrangler.jsonc` project does, the `cf` CLI for everything else.
- Verify Cloudflare and GitHub state with read-only calls before the first write.
- `wrangler.jsonc` holds production at the top level and the preview Worker under `env.preview`, with `routes` and every binding repeated there. It stays plain JSON with no comments.
- Everything the pipeline runs is pinned: npm tools at exact versions in `package.json` with `package-lock.json` (new releases only after a week), GitHub Actions by commit with the tag in a comment. Never `npm install -g` or `npx --yes` in a script or workflow.
- The job in `.github/workflows/ci.yml` is named `Preview and smoke test` because the default-branch ruleset requires a check with that name; do not rename it.
- Run `./test-unit.sh` before a push. The pipeline runs the same script.
- Every shell script has `set -Eeuo pipefail` and the `ERR` trap, and uses `curl -sS`. A script a person runs to test something is named `test-<what>.sh`.
- No script holds a secret. It reads the git-ignored `.env`, which holds `ACCESS_CLIENT_ID`, `ACCESS_CLIENT_SECRET`, and `CLOUDFLARE_BILLING_TOKEN`. `.env` MUST NOT define `CLOUDFLARE_API_TOKEN` or `CLOUDFLARE_ACCOUNT_ID`.
- A manual step on Cloudflare or GitHub goes in `MANUAL-TASKS.md`.
- Every commit says "Closes #XX" at the end of the git commit message, where XX is the issue number. Make sure there is a space between the end of the message and "Closes".
- Every PR says "Closes #XX", where XX is the issue number.
- When work is split into parts, split the issue too: create a new issue for each part, and let each PR match one issue.
6. **Filters** are in the left navigation, apply at once, and show as removable chips with "Clear all"; every option has its count. No tabs or loose buttons as filters (`specs/024-filters-and-grid/spec.md`).

## Rules that come from the API

- **Dates.** The API refuses a relative date. The UI turns it into a date on the screen, where the person sees it; weeks run from Sunday to Saturday.
- **Writes can be refused.** An edit sends only what changed, and handles 409 by reading again. Undo never overwrites a newer value.
- **The preview works as production does.** Never make behavior depend on the environment. Only the pipeline skips paid models and real email: it names the stub, creates agreements with `pipeline_test`, and calls no real model.
- **Nothing is deleted on the preview by a test.** A test calls no delete endpoint. Its names carry the run's tag, and its websites are under `.example`.
- **A real model or real email costs something.** A change that touches how runs or proposals are started is tried on the preview with real ones; say what it cost.
- **Roles are enforced by the API**; the UI only follows `GET /me`. A service token is `ADMIN` on the preview only, and refused by production.
- **A write from another site is refused** (foreign `Origin`). The deployed UI is same-origin.
- **Outside text is untrusted**: never rendered as HTML, and only safe address schemes become links.
