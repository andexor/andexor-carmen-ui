<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Andexor Network, Inc.
Author: Ed Jenkins <ed@andexor.net>
-->

# PRD: Andexor Carmen UI

Status: 1.0, frozen 2026-12-05
Date: 2026-12-05

This is the Product Requirements Document (PRD) of `andexor-carmen-ui`. It seeds the first requirements into Spec Kit and is frozen after its first commit: a later requirement, and any change to what it says, is a Spec Kit specification in `specs/`, and where a specification and this document differ, the specification governs.

It refines Part I of `PRD.md` in `andexor-carmen-api` ("Master 1" to "Master 14", the master PRD) and may not contradict it. It is written against the API as built: where a specification in `andexor-carmen-api/specs/` differs from a PRD there, the specification governs, and the ones that change what the UI does are cited here as "API spec NNN".

## 1. Goal

Give Ed one fast, good-looking place to capture leads, decide who is worth reaching out to, and keep every prospect and customer relationship moving, at a desk or on a phone between meetings. Anyone who has seen andexor.net should recognize Carmen as its sibling at first sight.

## 2. Context

- Name: `andexor-carmen-ui`. Description: Andexor Carmen web app. Initial version: `1.0.0`.
- Framework: latest Next.js as a static export (`output: "export"`), React, TypeScript in strict mode, rendered client side. Node.js and npm. No server-side rendering and no API routes.
- Hosting: Cloudflare Workers Static Assets serving `out/`, with single-page-application fallback so deep links such as `/companies/<id>` load the app.

| | Production | Preview |
| --- | --- | --- |
| Hostname | `carmen.andexor.net` | `carmen-preview.andexor.net` |
| UI Worker, route `/*` | `andexor-carmen-ui` | `andexor-carmen-ui-preview` |
| API Worker, route `/api/*` | `andexor-carmen-api` | `andexor-carmen-api-preview` |

- Routes are Workers Routes, not Custom Domains. `workers_dev` and `preview_urls` are false.
- Data: all of it from the API at `/api/v1` on the same origin. The UI holds no secrets and stores only small conveniences in the browser (the last view, unsent drafts).
- Contract: the OpenAPI 3.1 document that the API generates (`/api/openapi.json`, API spec 031 and 032). The UI's types are generated from it and never written by hand.
- Sign-in: Cloudflare Access handles it before the app loads. There is no login screen. Every API call sends `X-Requested-With: XMLHttpRequest`. A 401, a redirect, or an opaque answer means signed out, not offline: the page reloads once so Access can sign the user in again, and a second failure shows an error. Drafts survive the reload (discovery D2).
- Roles: the API enforces `ADMIN`, `MEMBER`, and `READER` (constitution VI). The UI reads `GET /me` and does not offer what the role may not do. A 403 is still handled and explained.
- Vocabulary: field names, codes, and labels come from the data model and `GET /srt` (constitution I). The UI never hard-codes a label for a code.

## 3. Design

### 3.1 The family resemblance

Carmen copies the website's tokens and components, then adapts them for an app. Copy from `andexor-net-website/src/styles/` (the always-dark tokens, not `design/tokens/`), and record the source commit.

Must match the website exactly:

- **Always dark.** Blue-ink surfaces (`blue-950`, `blue-900`, `blue-800`), no theme toggle, no light theme.
- **Color.** Andexor Blue and Old Gold. Gold is rare: the one primary action on a screen, focus rings, key numbers, the `>>` eyebrow. Status colors from the design system (success, warning, danger, info).
- **Type.** Play (400 and 700 only) for headings and big numbers; Roboto for everything else; Source Code Pro for eyebrows, labels, codes, and tabular numbers.
- **Eyebrows.** UPPERCASE mono, prefixed `>>`, above each screen title and section (">> TODAY", ">> FIT AND NEED").
- **Icons.** Font Awesome through the site's kit. No emoji anywhere.
- **Shape.** Radii, hairline borders, and the blue-tinted shadow ramp from the tokens. Cards use `radius-xl`; buttons `radius-md`. No colored left-border accents on cards.
- **Interaction.** Hover is a color change only; links never gain an underline. Focus is the 3 px gold ring. Press is a 1 px downward shift. Transitions 0.15 s to 0.18 s. No bounce, no parallax, no decorative loops.
- **Logo.** The gold-on-transparent mark with the wordmark "Andexor Carmen" in Play.
- **Copy.** Sentence case, the Oxford comma, "and" never "&", no italics, straight quotes, numerals for numbers. Plain words: "Reach out", "Maybe", "Skip".

Liberties taken, because this is an app and not a marketing site:

- **Density.** The website's 96 px section rhythm becomes 24 px to 32 px. Tables and lists use 14 px text and 40 px rows (48 px on touch).
- **App shell.** A left navigation rail on wide screens and a bottom tab bar on phones replace the website's header and footer.
- **The engineering grid** (the faint 48 px grid behind the website's hero) appears once, behind the Today header.
- **Data visuals.** A Fit and Need grid, score bars, run charts, and small trend marks, drawn with the brand colors only.
- **Feedback.** Skeleton placeholders while loading, toasts for saved and undone, and a slide-over panel for quick edits.

### 3.2 Layout

| Width | Navigation | Company screen |
| --- | --- | --- |
| 360 px to 767 px | Bottom tab bar: Today, Companies, Pipeline, Add, More | One column; sections are tabs |
| 768 px to 1199 px | Collapsed left rail (icons) | One column with a sticky summary header |
| 1200 px and wider | Left rail with labels | Two columns: main content and a right-hand summary panel |

- Content uses one container with the same left edge on every screen (`scrollbar-gutter: stable`).
- Every touch target is at least 44 px. Nothing depends on hover.
- The Add button is always reachable: in the tab bar on phones, at the top of the rail elsewhere, and with the keyboard shortcut `n`.

### 3.3 Components

Port from the website: Button, IconButton, Input, Textarea, Switch, Badge, Tag, Card, Avatar, Stat, Logo. Add for Carmen, built from the same tokens: Select, Combobox, DateField, MoneyField, Table, Tabs, SlideOver, Dialog, Toast, Skeleton, EmptyState, ScoreBar, FitNeedGrid, StageBadge, Timeline, FileDrop, SegmentedControl. Each new component follows the website's conventions (one folder, a `.prompt.md`, tests).

## 4. Forms, dates, and saving

### 4.1 Few required fields, all fields shown (API spec 086)

- Only the fields Master 7 and the API require are required, and each form puts them first, marked "*".
- Every field a person can set is on the form and on the record screen, grouped under headings, nothing collapsed. Fields the system fills (ids, timestamps, scores, checksums) are shown where useful and never as inputs. An agreement shows the fields that fit its engagement model.
- Everything optional can be left empty and filled in later.
- Records are edited in place: click or tap a value, change it, and it saves. There is no edit mode and no Save button on a record screen.
- Pick lists come from `GET /srt`, and owners from `GET /users` (active users only; an inactive owner is still named). Defaults are preselected, except where the API has none (the renewal policy).
- A form never loses typing: drafts survive a reload.
- Whenever a search or a lookup finds more than one match, the UI shows a list to choose from (constitution X).

| Form | Required, first | Also shown |
| --- | --- | --- |
| Quick add | Company name or website, in one field | Every other company field, a contact, and a note |
| Contact | Name or email | Every other contact field |
| Note or activity | Nothing | Text, kind (Note preselected), date and time, contact, deal |
| Task | Title, and a company (outright, filled in from the screen, or by its deal or agreement; API spec 066) | Due date, status, owner, deal, agreement |
| Deal | Nothing (the company is known) | Every other deal field and its services |
| Agreement | Type | Every other field that fits the model, services, and a file |
| Rubric criterion | Prompt | Every other criterion field |

Saving a lead still takes one field and one tap (Master 11): the other fields sit below and are never in the way of saving.

Quick add accepts either a name or a website in one field. If the website already belongs to a company (409), it offers to open that company. Quick add is up to three writes (company, contact, note): the company is created first, and when a later write fails, the typed text stays as a draft on that company, the screen says what was saved, and a retry never creates the company again.

A task keeps the company it was created with.

### 4.2 Dates (API spec 068)

The API reads only dates stated outright and refuses a relative one with 400. The UI turns "today", "tomorrow", "friday", "next week", or "3 months from today" into a date on the screen, shows the resulting date before it is saved, and sends it in ISO 8601 form. Weeks run from Sunday to Saturday. The reading happens in pure code with unit and property tests; a phrase it cannot read is refused on the screen, never guessed.

### 4.3 Saving without losing data

- A save sends only the fields the person changed, never the whole form. The API reads the record and writes only what differs (API spec 063), so a screen that is out of date does not overwrite the fields the person left alone. A form test fails when an untouched field is sent. Fields that are checked together (an agreement's renewal policy, end date, and term; a criterion's answer type and configuration) are edited in one panel and sent in one call, and the screen states the rule before sending.
- When two people change the same field, the later save wins. The UI reads the record again when a screen regains focus.
- A change is optimistic: the screen changes at once, then confirms. A failed save restores the old value and says so, with the `request_id`.
- A 409 has a different meaning on each endpoint (a duplicate website, an entry that cannot be changed, a blocked delete, a refused renewal or proposals start, a record that kept changing). Each is explained for its endpoint, and typed text is kept.
- Undo, in the toast of a save, is offered only where writing the old value back restores the old state, and only while the field still holds the value that save wrote (read first). An answer that automation held is undone with `automatic`. There is no undo for a fact's value, an agreement's status or end date, or a delete; a delete asks first.
- Setting a one-time agreement to Completed starts its proposals job: paid models and an email. The UI asks first.
- No create has an idempotency key. Anything that creates, deletes, spends money, or sends email is disabled from the first press until the answer arrives. When the answer is lost, the UI reads the list and asks the person; it never sends again by itself.

## 5. Screens

### 5.1 Today (home)

The first screen. Its lists come from `GET /today`. Overdue, today, and every relative date typed on any screen are reckoned in the time zone that answer names; a date without a time is never converted between zones. Each list holds at most the requested limit (50, at most 200) with no total, so a full list says there may be more. Sections, each hidden when empty:

1. **Follow-ups.** Tasks overdue and due today. Tick to complete; swipe or click to snooze to tomorrow or next week.
2. **Worth a call.** Leads recommended Reach out, then Maybe, each with Fit, Need, and the service driving Need (needs the API, section 12.1). Actions: open, start a deal, disqualify.
3. **Waiting for a score.** Leads with neither score. Actions: research and score, score by hand, disqualify.
4. **Deals with no next step.** Open deals that have no open task.
5. **Renewals.** Active agreements inside their notice window.
6. **Runs in progress.** AI runs still working, with a link to each.

An empty Today says so plainly and offers Add.

### 5.2 Companies

- A table on wide screens, cards on phones: name, stage, Fit, Need, recommendation, next task, last activity (the last two need the API). Owners are named from `GET /users`.
- Stage tabs: All, Leads, Prospects, Customers, Former, Disqualified. Filters: source, recommendation, archived, "mine" by owner, and service needed (needs the API). Search finds companies by name, website, or a contact's name or email; archived ones are searched separately. Sort by name, created, Fit, or Need. The view is remembered.
- A Fit and Need grid view of the same list: each company a dot, Fit across, Need up, the Reach out quadrant marked from the thresholds in the settings. Selecting a dot opens the company; dots at the same spot give a list.
- Multi-select for: disqualify, archive, set owner (from `GET /users`). Each company is its own call, and the result names the ones that failed.
- Lists page with the API's cursor. Rows can repeat or be skipped while others write, so rows are matched by id and read again before a bulk action. The grid and any total load every page or say they are partial.

### 5.3 Company

One screen for the whole life of the record. Header: name, website link, stage badge (changeable), Fit and Need with the recommendation, primary contact with tap-to-call and tap-to-email, and the next open task. A note box is always visible.

| Section | Shows | For which stages |
| --- | --- | --- |
| Overview | Summary, key details, contacts, per-service Need bars, uptime, next steps | All |
| Timeline | Notes, calls, meetings, emails, and automatic entries, newest first, filterable; add one in one step. Automatic entries cannot be edited | All |
| Research | Facts (5.4), research runs with their dossiers | All |
| Scoring | The rubric to answer (5.5); AI runs and comparison (5.6) | All |
| Deals | Open and closed deals; add a deal | Prospect and later (offered earlier as "Start a deal") |
| Agreements | The agreement tree, documents, renewals, service proposals | Customer and later (offered earlier as "Add an agreement") |
| Tasks | Open and completed tasks | All |

Sections that do not apply yet are collapsed to a single line with their one action. A company can be deleted only when it has no agreements or documents; otherwise archiving is offered.

Uptime (API spec 026) shows the share of successful checks and whether the site is still being measured. "Measure again" is offered only for an unarchived lead or prospect with a public website, and confirms that the earlier checks are deleted.

### 5.4 Facts

- Facts grouped by key, the current one first, each with its source, date, and note. A person's fact is current before any other (API spec 073).
- Add, change, and delete a fact. Deleting the current fact is remembered: the key is listed as cleared, and automation does not fill it again.
- "Hand back to automation" on a key removes the person's facts and the cleared mark, after a confirmation that names what will be removed.
- Where research differs from a person's fact, both values are shown and marked.

### 5.5 Scoring

- Fit criteria first, then one group per offered service. Services not offered are listed last under "Not offered" and marked as not counting.
- Each criterion is answered with one tap or one entry: a Yes / No / Unknown segmented control; a 0 to 5 row; a number field; a pick list. Unknown is the default.
- Questions are worded so that yes is good. A need is a low answer; the API does that arithmetic (API spec 022), and the UI never inverts anything.
- Scores update as answers change. Each group shows its score and how many criteria are answered.
- Each answer shows where it came from (a person, a fact, or a run with its model) and how old it is. For one from a fact, it says whether the fact came from research or was stored. The answer list does not carry all of this: the model, rationale, basis, and differences are read from the runs. When that read fails, the screen says the details are unavailable, never that there is no difference. The rationale is one tap away.
- Clearing an answer is remembered, and automation leaves it empty. "Automatic" hands the question back.
- Where automation answered otherwise than what a person entered or cleared, or what a fact states, both are shown with the reason (`kept_reason`, `kept_value`).
- "Weak evidence" always comes with what it means. A Need of 0 that rests on too little evidence says so, so that it is not read as "no need".

### 5.6 AI runs, applying, and comparison

Research and scoring need no approval (constitution VII, API spec 073). The screen says before a start what it will do.

- **Start.** "Research and score" opens a small panel: a research model and one or more scoring models, defaults from the settings. With one of each, the result changes the company by itself. With more, it is a comparison and changes nothing. A switch, "Try without changing the company", sends `apply` false. Each model shows its list price.
- **Stub.** A stub run is never mixed with a real model.
- **Progress.** Queued, running, succeeded, or failed, updated by polling that backs off and stops when the screen is hidden. The user can leave; Today lists runs in progress. A failure shows its safe message.
- **Finished.** A scoring run succeeds before it is applied, and a cut-off apply waits for the scheduler. A run with `auto_apply` is finished when it has `applied_at` or `apply_skipped`; until then it shows Applying. Without `auto_apply`, the screen says it was a comparison or a try.
- **Result.** The dossier, the facts with their source links and what became of each, the scores, and each answer with its rationale and probability. A run that was not applied says why (`apply_skipped`).
- **Change a decision later.** "Use these answers" applies any succeeded scoring run, old or new. It keeps what a person entered or cleared, and the screen says so. Facts of a run that are still proposed can be accepted or rejected.
- **The story of a run.** In words and bar charts, from the run's numbers: how many questions were asked and answered; how many rest on strong evidence, weak evidence, or a fact; and how many were left out and why. Strong answers are named with their questions. Every finding is shown, also those left out of the scores, with its note, reason, numbers, and the question as asked.
- **Compare.** One row per criterion, one column for "In effect" with its source, plus each selected run. Disagreements are marked. Column headers show the model, Fit, Need, duration, and tokens. Each run can be rated 1 to 5 with a note.
- **Model report** (under Settings): per model, runs, failures, average rating, duration, tokens, and agreement with the answers a person entered.

### 5.7 Pipeline

A board of open deals in stage columns (Qualifying, Meeting, Proposal, Negotiation), with Won and Lost as drop targets. Each card: company, deal name, services, value, next task (joined from the open tasks), days in stage (needs the API). Move by drag on wide screens and by a "Move to" menu everywhere (the accessible path). Moving to Lost asks for a reason, optional. Column totals, added up by the UI over every page and per currency, show one-time and monthly value separately. On phones the board is one column at a time with a stage switcher.

### 5.8 Agreements

- A list across all customers: company, type, title, model, status, amount, end date, renewal policy. Filters: type, status, model, renewing within 30, 60, or 90 days.
- An agreement's panel: its fields, parent or children, services, and documents. The form shows only the fields that fit the engagement model.
- Renewal (API spec 024): `ONE_TIME`, `AUTO_RENEW` (no end date), or `APPROVAL` (an end date and a term in months). Nothing is preselected. An active agreement needs a policy and an end basis (signed contract, or an internal decision with its reason), and the form says so before the API refuses.
- "Approve renewal" names the end date it renews and shows the new one. A 409 means it was already approved or has changed.
- Only a draft can be deleted.
- Documents: drag a file or choose one; on a phone, take a photo or pick a file. The size limit is checked before the upload. Download by default. A file opens in the browser only when it is a PDF, PNG, or JPEG, with the type set by the UI, because the stored type is whatever the uploader sent. Delete asks first.
- Service proposals (API spec 025 and 073), `ADMIN` only: the company's proposals, and "Send proposals" on an agreement. The confirmation says what will happen. With no run chosen: paid models and an email. With a run selected in a comparison, sent for real: no model is paid, an email is sent, and the run is applied to the company. As an A/B test of that run: an email, and the company is unchanged. A 409 shows when the running or sent job started.

### 5.9 Tasks

All open tasks grouped Overdue, Today, This week, Later, No date. Add, complete, reschedule, and open the linked company.

### 5.10 Import

Three steps: upload a CSV; confirm the suggested column mapping (and choose whether unmapped columns become facts); review the counts of created, duplicate, and failed rows, with row numbers and reasons. Progress is polled. When the answer to the start of an import is lost, there is no list to find it in (needs the API), so the screen says so and does not send the file again. A finished import can be undone; the confirmation says that only untouched leads are removed.

### 5.11 Settings

For `ADMIN`:

- Services: name, category, offered switch, order.
- Rubric: criteria per section and service, with an answer preview, and the fact key and `yes_at` of a measured criterion. The form asks for positive wording.
- Rescoring: the automatic switch, the count of failures, and "Recompute now", which says how many companies it will rescore.
- AI models: add, change, enable or disable, set what each can do and its list price, and choose the defaults; and the model report.
- Score thresholds; digest days, hour, time zone, and recipient; the default renewal notice days; uptime and proposal settings.
- Notifications: what was sent, with its status.

### 5.12 Search and shortcuts

A search box in the shell finds companies and contacts. On wide screens, `/` focuses search, `n` opens quick add, `g t` goes to Today, `g c` to Companies, `g p` to Pipeline. Single-key shortcuts do nothing while a field has focus and can be turned off.

## 6. Behavior

- **Loading.** Skeletons in the shape of the content. No full-screen spinners.
- **Errors.** One plain sentence chosen by the API's error code, plus the `request_id`. Never a stack trace or raw response. Every call, parse, and storage access is handled and logged to the console with its step; the log never holds contact details.
- **Empty states.** Each list explains what belongs there and offers the one action that fills it.
- **Dates shown.** In the viewer's time zone, relative when recent ("2 days ago"), exact on hover or tap.
- **Money.** Formatted from cents with the currency; monthly amounts say "per month".
- **Offline or slow.** A note or task typed while the network is down is kept and sent when it returns; the screen says it is waiting. Only one tab sends the held entries (a browser lock). When the answer to a send was lost, the UI looks for the record before sending again, and asks the person when it cannot tell.
- **Outside text.** Facts, dossiers, rationales, imported values, and links from them are untrusted: shown as text, never as HTML, and only `http`, `https`, `mailto`, and `tel` addresses become links.
- **Two tabs, two people.** A screen reads again when it regains focus. No browser draft overwrites a newer stored value without asking.

## 7. Quality

- **Accessibility.** WCAG 2.2 AA, tested with axe in Playwright on every screen. Every action has a keyboard path. Color is never the only signal.
- **Responsive.** Playwright runs at 360, 768, 1280, and 1920 px.
- **Performance.** First load under 2 seconds on a mid-range phone on 4G; screen changes under 300 ms excluding the API.
- **Tests.** Vitest and Testing Library for components; Playwright for the journeys in section 8; the strict type check first. The website's repository checks are copied: straight quotes, SPDX headers, Prettier formatting, uppercase hex colors, no underline on hover.
- **Security headers.** A Content Security Policy that names every origin the app loads from, and `X-Robots-Tag: noindex, nofollow`, with a robots meta tag, a disallow-all `robots.txt`, and no sitemap.
- **Licenses.** `@lizenz/checker`, failing on strong copyleft.
- **No analytics, no cookie banner.** Carmen is a private tool behind sign-in and sets no tracking cookies.

## 8. Journeys the smoke and end-to-end tests cover

1. Add a lead from a website on a 360 px screen in one field and one tap; it appears under Waiting for a score.
2. Answer three criteria by hand; Fit and Need appear and the recommendation changes.
3. Research and score with the stub; the company changes by itself; change one answer; start a run with `apply` false and see that nothing changes (there is only one stub model, so the preview cannot compare two).
4. Start a deal; move it to Proposal; add a task; complete it from Today.
5. Add an MSA and a SOW under it with a monthly retainer; upload a document; download it.
6. Log a note from the company header without leaving the screen.

Against the preview, every test obeys the rules the API's smoke test obeys:

- Nothing is deleted, and no delete endpoint is called (API spec 030). Names and websites carry the tag of the run; websites are under `.example`.
- No paid model and no real email: runs name the stub, and agreements are created with `pipeline_test` (API spec 074).

The smoke test enables the stub model when it is off and restores what it found. The API's pipeline uses the same preview and the same stub, and the two repos do not take turns (D8), so a test must not fail only because the other ran.

Journeys that delete or undo, and a new uptime measurement of a company that has checks, run against a local API only.

## 9. CI/CD

```
Pull request   -> type check, lint, unit tests, build -> deploy to the preview Worker -> smoke test -> required check
Merge to main  -> the same -> deploy to production
```

- The required check is named `Preview and smoke test`. There is one shared preview; this repo's runs take turns, and a newer waiting run never cancels an older one.
- The preview UI talks only to the preview API, on its own origin. The preview behaves as production does; only the pipeline skips paid models and real email.
- Smoke test: Playwright runs journeys 1, 2, and 3 against the preview with the Access service token, which acts as `ADMIN` on the preview only. The token is refused on production by design, so the pipeline makes no HTTP check there.
- `wrangler.jsonc` holds production at the top level and the preview Worker under `env.preview`, with `routes` repeated there. It stays plain JSON.
- Everything the pipeline runs is pinned: npm tools at exact versions with `package-lock.json` (a release is taken after a week), never `npm install -g` or `npx --yes` in a script or workflow, GitHub Actions by commit, Node.js by version. Dependabot covers npm and GitHub Actions.
- GitHub secrets, in both the Actions and Dependabot stores: `CLOUDFLARE_API_TOKEN`, `CLOUDFLARE_ACCOUNT_ID`, `ACCESS_CLIENT_ID`, `ACCESS_CLIENT_SECRET`, `FONTAWESOME_PACKAGE_TOKEN`.
- Workers Builds stays disconnected. Observability is on at full sampling.
- The UI's address of the API is `/api/v1` on both hostnames, and a local address in development.
- The pipeline is recorded in `CICD.md`.
- Feature 001 starts from these files of `andexor-net-website`, adapted and with exact versions: `package.json` (scripts, the `sharp` override, `allowScripts`), `stubs/sharp/`, `tsconfig.json`, `tsconfig.build.json`, `next.config.ts` (static export and `outputFileTracingRoot`), `eslint.config.mjs`, `vitest.config.ts`, `playwright.config.ts`, `server.ts`, `wrangler.jsonc`, the packages in `setup.sh` (Font Awesome and its kit), `.github/scripts/retry.sh`, and the step in `ci.yml` that writes `.npmrc` from `FONTAWESOME_PACKAGE_TOKEN`.

## 10. Discovery tasks

| # | Question | Decides |
| --- | --- | --- |
| D1 | Deep links with a static export on Workers Static Assets (single-page-application fallback versus query-string ids) | The routing approach |
| D2 | Cloudflare Access with a service token in Playwright against `carmen-preview.andexor.net`, and what a call gets when the session has expired | The smoke test's sign-in, and sign-in handling |
| D3 | Same-origin calls from the preview UI to the preview API through the two Workers Routes behind one Access application | Preview configuration |
| D4 | The Font Awesome kit in a second repo, locally and in the pipeline | Icon setup |
| D5 | Photo capture and file pick on a phone inside the FileDrop component | Document upload on mobile |
| D6 | Local development against a local API: a development proxy, or an allowed origin in the API | The development setup, and whether the API needs a change |
| D7 | Done 2026-12-04: no API change is needed. The API reads the record and writes only what differs (API spec 063) | Saving and undo, section 4.3 |
| D8 | Done 2026-12-04: the two repos share the preview and do not take turns. It stays this way | The smoke test, section 8 |

## 11. Out of scope

- Everything out of scope in Master 1.
- A light theme or theme toggle.
- An installable or offline app beyond holding unsent notes and tasks.
- Per-user dashboards, permissions screens, and user management.
- Charts and reports beyond the Fit and Need grid, pipeline totals, the story of a run, and the model reports.
- Editing email templates or AI prompts (they are files in the API repo).

## 12. Spec Kit feature backlog

Specify these in order with `/speckit-specify`. Each is a vertical slice that leaves the pipeline green. The API features of the same subjects are built; what is still missing is in 12.1.

| # | Feature | Covers |
| --- | --- | --- |
| 001 | Shell and pipeline | Tokens and components ported from the website, app shell, navigation, sign-in and role handling, API types, CI/CD, discovery D1 to D4 and D6 |
| 002 | Quick add and Companies | 4.1, 5.2 (table and cards), search |
| 003 | Company screen: overview, timeline, tasks | 4.2, 4.3, 5.3, 5.9, note box |
| 004 | Scoring by hand | 5.5, score display, Fit and Need grid |
| 005 | Today | 5.1 |
| 006 | Facts | 5.4, uptime |
| 007 | Pipeline and deals | 5.7 |
| 008 | Agreements and documents | 5.8 without proposals, discovery D5 |
| 009 | AI runs and comparison | 5.6 without the story of a run |
| 010 | Import | 5.10 |
| 011 | Settings | 5.11, model report |
| 012 | Shortcuts and polish | 5.12, offline holding, empty states |
| 013 | The story of a run and service proposals | 5.6 (the story), 5.8 (proposals) |
| 014 | Anonymous model report | Strong findings, weak evidence, and not sure, by question and answer, with no company recognizable. Needs a new endpoint, so an API specification first (API spec 072, note 4) |

### 12.1 What the API does not give yet

A feature that needs one of these starts with a specification in `andexor-carmen-api`, or leaves that part out.

| Missing | Needed by |
| --- | --- |
| The service driving Need in the Today leads | 005 |
| Next task and last activity in the company list, and a filter by service needed | 002 |
| When a deal entered its stage | 007 |
| A list of imports | 010 |
| Which contact matched a company search, so search can show the contact | 012 |
| An anonymous model report | 014 |
