<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Andexor Network, Inc.
Author: Ed Jenkins <ed@andexor.net>
-->

# Feature Specification: The company screen, and rules for every screen

**Feature Branch**: `27-company-screen`

**Created**: 2026-12-06

**Status**: Accepted. Built from backlog features 001 and 002 on; there is no app yet.

**Input**: Issue #27, and Ed, 2026-12-06, on the mock-up (https://claude.ai/artifact/FwLAnaNqkCuDfjKapCUxUA). This changes PRD 3.2 and 5.3, `specs/021-lists-and-empty-sections/spec.md` (how counts read), `specs/023-saved-views/spec.md` (what is saved), and `specs/024-filters-and-grid/spec.md` (headings and group colors). Where they differ, this spec governs. The layout of the fields inside Overview is `specs/026-overview-layout/spec.md`. The history, trend, and model comparison of Scoring are not specified yet.

## User Scenarios & Testing

### User Story 1 - One page for a company (Priority: P1)

1. **Given** a company,
   **Then** one scrolling page shows a header, then Overview, Contacts, Timeline, Research, Scoring, Deals, Agreements, Tasks, and Notes, with a panel for the primary contact, the next task, Need by service, and uptime.
2. **Given** the page,
   **Then** the left navigation holds "On this page", one link for each section, with its count.

### User Story 2 - Nothing to guess (Priority: P1)

1. **Given** any field,
   **Then** it has a visible label.
2. **Given** a recommendation,
   **Then** it reads as information, never as a button.

### User Story 3 - Tasks as a TODO list (Priority: P1)

1. **Given** the next task panel,
   **When** a person chooses "Add Task",
   **Then** the same form opens as from the Tasks section.
2. **Given** a task,
   **When** a person selects its text,
   **Then** its box toggles, and a task that is now completed leaves the list, which shows only open tasks, and is seen again after "Show All".

## Requirements

### Company screen

- **FR-001**: The header, left to right, has the company logo and four lines: business name, city, state, and ZIP code, website, and a select labelled "Stage". Then a labelled column of Domain, Created, and Updated, one under the other. Then Need and Fit (each label above its value), and the recommendation with the "Rescore" button below it.
- **FR-002**: The logo is the icon of the company's website when it has one, and the company's initials when it has not. The API finds the icon, keeps it in its own R2 bucket for logos (apart from the bucket of documents, and apart for preview and production), and serves it from the app's own host, so that a browser never calls a company's site (`andexor-carmen-api` issue 238). The screen shows it from `GET /api/v1/companies/{company_id}/logo` and falls back to the initials when that answers 404 or fails. Without help a new company waits up to an hour for its logo, so the UI calls `POST /api/v1/companies/{company_id}/logo` once after it creates a company that has a domain or a website, and once after a person changes the website; the call is quiet (no toast), and a failure is logged and left to the hourly job. A button "Refresh Logo" below the logo (not beside it) calls the same `POST` and then shows the new logo (Ed, 2026-12-07; the endpoints are being built).
- **FR-003**: Notes is the last section. A company has any number of notes, each with its date, its author, and its text. "Add" opens a form (a dialog titled "Add Note") and every note has "Edit", which opens the same form. A person never deletes a note; it goes with its company. A note is not a timeline entry and the timeline does not show it. Needs the API (`andexor-carmen-api` issue 240).
- **FR-004**: The sections are on one page, not tabs, also on phones. Contacts is a section of its own, not part of Overview. Overview has no profile summary, progress bar, or "fill the next blank": nothing on the page is a game.
- **FR-005**: The next task panel has "Add" (its accessible name is "Add Task"). It opens the task form of the Tasks section. With no open task that has a due date, it shows the oldest open question (spec 028). The primary contact panel has "Call" and "Email" buttons.
- **FR-006**: Tasks is one list with no sub-headings and no counts, ordered by due date, soonest first (Ed, 2026-12-07). It shows only the open tasks by default. "Show All" under the list also shows the completed ones, dimmer, each saying when it was completed, and while everything is shown the button reads "Show Open Tasks". With no open task the section says "None". The section has no rows separated by lines. The list is read from `GET /api/v1/tasks`, which answers only open tasks once the API change of issue 233 is merged; `status=ALL` answers every task, and a code such as `DONE` works as before.
- **FR-007**: "Need by service" lists only the services where a need was found: a service with at least one need question answered No, with those questions and their answers, worded as the rubric words them. With no scores, or no need found, it says "None". It has no meter, bar, or percentage, and no "not looked at". This replaces the per-service Need bars of PRD 5.3. Service names are never written in the UI: they come from `GET /api/v1/services` (the `name` column of the `service` table, spelled and cased as stored), also for headings, filter options, and the Scoring sections (`andexor-carmen-api`, `specs/101-service-scores`).
- **FR-008**: Research and scoring covers every offered service, so that a scored company has no service that was not evaluated (needs the API).
- **FR-009**: A change to a value is saved when the field loses focus, and also 2 seconds after the last keystroke when the person has not left the field, with no toast and no other message. A failure to save is the one case that says something, with the request id. Escape puts the saved value back.
- **FR-010**: Contacts are cards in a grid, one per contact, each with the labels Title, Email, Phone, LinkedIn, and Primary in one column and the values aligned in the next ("None" for a blank one). The section heading has no count. Every contact can be edited (name, title, email, phone, LinkedIn profile, primary) in the same form that adds one. A company and a contact each have a LinkedIn profile address.
- **FR-011**: The Timeline section has no count, and its columns are date, type, text, in that order.
- **FR-012**: The Scoring section: the legend of the chart is at the bottom right. The horizontal scale of the chart follows "Compare with": its first day is the start of the chosen period and its last day is today. The reports are a table, oldest first, with the columns date, recommendation, Need, Fit, model, cost, and what we saw. The table shows the 4 newest reports ("Show all" shows every one).
- **FR-013**: When the recommendation of a report differs from the report before it, the table shows one question between the two: "What happened between 11/30/2025 and 03/14/2026 that moved the recommendation from MAYBE to REACH OUT?", with an "Answer" button. The questions feature is `specs/028-questions/spec.md`.

### Every screen

- **FR-014**: The recommendation is the Badge component of the Andexor Network Design System wherever it appears: REACH OUT in the tone `success`, MAYBE in `warning`, SKIP in `danger`, with the design system's background and text pairs. The dots, quadrants, and list headings of the grid use the same three color groups.
- **FR-015**: Every field has a visible label. A placeholder is not a label. A search box may hide its label visually, but never from assistive technology. A checkbox or radio button has its text as its label, so that selecting the text toggles it. A set of choices where several may apply (for example meeting mode) is a set of checkboxes, never a single choice.
- **FR-016**: A phone number is shown as XXX-XXX-XXXX, never with parentheses or spaces. A number that is not a 10 digit North American number (with or without a leading 1) is shown as it was entered.
- **FR-017**: A list that fits on one page reads "Runs: 4", or "Runs: 0" with "None". A paged list reads "Runs: 11-20 of 132". Headings and navigation that carry a count show the bare number.
- **FR-018**: Body text is 18 px. Legends are 14 px. No text is smaller than 14 px, and every font size is an even number of pixels.
- **FR-019**: Every section heading is the same element, `h2` with one class, in the left filters, the cards at the right, and the sections of the page, so that a change to it is one change. It is not a `legend`. In the main column it is only as wide as its text and count need; in the left filters it has the full width of its container, with no rule above it; in the cards at the right it has no rule above it. A card at the right has a 2 px border in `--blue-50`.
- **FR-020**: The brand is the Andexor logo (`logo-gold.svg`, as on `andexor-net-website`) with "Andexor Carmen". Its alternative text is "Andexor Network logo".

- **FR-021**: A button's text is a verb, or a verb and a noun, with no other words, in Title Case, every word with a capital (no small words left out): "Add Task", "Add Note", "Rescore", "Show All", "Use Result". Headings, tile and card headings, and field labels are in Title Case too ("Reach Them", "Need By Service").
- **FR-022**: In CSS, `font` is never written in its short form: `font-family`, `font-size`, `font-weight`, and `line-height` are separate properties. Headings, sub-headings, and legends use the Play font family. A text field filled in by the browser keeps the dark background of the other fields.
- **FR-026**: On a desktop screen (768 px and wider) the sections of the wide column are 64 px apart, each section heading has 32 px above and below, the cards of the side column have 32 px above them, and the two columns are 48 px apart. A phone has no such spacing until Ed asks for it (Ed, 2026-12-06).
- **FR-027**: No section heading has a count. Counts stay in the page navigation.
- **FR-028**: Overview and every section after it are in the wide column beside the side panels, at the same width as Overview (Ed, 2026-12-07, after a trial of full-width sections). The reports table has the columns Date, Recommendation (the Badge), Need, Fit, Model, and What We Saw, which wraps. It has no cost column (cost is kept per run, spec 027) and no question buttons (questions have their own section, spec 028). It never scrolls sideways at any width: when its container is 780 px wide or less (a phone, or a narrow window) each report is a card with a label before every value, instead of a table row. Need and Fit in the header stay together on one line. The chart fills the width of its container.
- **FR-029**: The model comparison is titled "Compare Models". Under it, help text reads "Select up to 4 Models to compare", then the list of models with space before and after it, then the button "Compare Models". Each sub-section of Scoring (Fit, and each service) has 40 px before it. Question rows have no separator lines.
- **FR-030**: Spacing comes from one stack rule, not from margins on single elements: each child of a section, card, tile, or the page is separated from the one before it by a fixed step (20 px; 40 px before a sub-heading), on every width. A phone has smaller steps than a desktop but never none. A Playwright test measures the gap between every pair of neighbours on the company screen at 390 px and at 1500 px and fails for one under 8 px (Ed, 2026-12-06: controls kept ending up against what is above them).
- **FR-031**: Where a button sits in a section named for what it adds (Tasks, Questions, Notes) and in the Next Task panel, its text is "Add", and its accessible name carries the noun ("Add Task"). Field labels have 12 px of space before them and never get brighter on hover. Rows have no top or bottom padding (the stack rule of FR-030 spaces them), and the rows of Timeline, Research, Tasks, and Notes have no separator lines.

### Saved views

- **FR-023**: Every view setting and every filter, the search text among them, is saved for the person in the database as it changes, and applied in every new session on any device. This replaces the exclusion of the search text in `specs/023-saved-views/spec.md` FR-002. The page number and the open record are still not saved.
- **FR-024**: A restored search never opens a record by itself.

### No keyboard shortcuts

- **FR-025**: The app has no keyboard shortcuts: no `n`, `/`, or `g` sequences, and no setting for them. This removes them from PRD 3.2 and 5.12 and from the `shell` view of `specs/023-saved-views/spec.md`. Tab, Enter, Space, and Escape still work on every control, as accessibility needs.

## How this breaks

| What goes wrong | What happens |
|-----------------|--------------|
| A saved search hides a company a person expects | Its chip is at the top of the filters, and "Clear" removes it |
| A saved view cannot be read or written | As in `specs/023-saved-views/spec.md` |
| The task form is sent twice | The form is disabled while it sends; one task is made |
| A task cannot be saved | The form keeps the text and says why, with the request id |
| A task is ticked on two devices at once | The edit sends only the state; a 409 reads again |
| A phone number is not North American, or has an extension | It is shown as entered, never reshaped into a wrong number |

## Success Criteria

- **SC-001**: Feature 001 adds tests that fail for a form control without a label, for a phone number or a count formatted outside the one shared helper, and for a recommendation drawn without the Badge component.
- **SC-002**: Feature 001 adds a test that fails when a key listener on the document or window acts on a letter or a symbol.
- **SC-003**: A Playwright journey adds a task from the panel, ticks it by its text, and finds that it has left the list, and finds it again after "Show All", whose button then reads "Show Open Tasks".
- **SC-004**: A Playwright journey sets filters and a search, signs in again in a new browser context, and finds them applied.
