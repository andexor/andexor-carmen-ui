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
   **Then** one scrolling page shows a header, a note box, then Overview, Contacts, Timeline, Research, Scoring, Deals, Agreements, and Tasks, with a panel for the primary contact, the next task, Need by service, and uptime.
2. **Given** the page,
   **Then** the left navigation holds "On this page", one link for each section, with its count.

### User Story 2 - Nothing to guess (Priority: P1)

1. **Given** any field,
   **Then** it has a visible label.
2. **Given** a recommendation,
   **Then** it reads as information, never as a button.

### User Story 3 - Tasks as a TODO list (Priority: P1)

1. **Given** the next task panel,
   **When** a person chooses "Add a task",
   **Then** the same form opens as from the Tasks section.
2. **Given** a task,
   **When** a person selects its text,
   **Then** its box toggles, and it moves between TODO and Completed.

## Requirements

### Company screen

- **FR-001**: The header holds the name, website, city and ZIP code, a select labelled "Stage", Need, Fit, the recommendation, and "Research and score again".
- **FR-002**: The note box is always visible and labelled "Notes".
- **FR-003**: The sections are on one page, not tabs, also on phones. Contacts is a section of its own, not part of Overview.
- **FR-004**: The next task panel has "Add a task". It opens the task form of the Tasks section.
- **FR-005**: Tasks has the sub-sections TODO and Completed, each with its count, and "None" when empty.
- **FR-006**: "Need by service" lists only the services where a need was found: a service with at least one need question answered No, with those questions and their answers, worded as the rubric words them. With no scores, or no need found, it says "None". It has no meter, bar, or percentage, and no "not looked at". This replaces the per-service Need bars of PRD 5.3.
- **FR-007**: Research and scoring covers every offered service, so that a scored company has no service that was not evaluated (needs the API).

### Every screen

- **FR-008**: The recommendation is the Badge component of the Andexor Network Design System wherever it appears: REACH OUT in the tone `success`, MAYBE in `warning`, SKIP in `danger`, with the design system's background and text pairs. The dots, quadrants, and list headings of the grid use the same three color groups.
- **FR-009**: Every field has a visible label. A placeholder is not a label. A checkbox or radio button has its text as its label, so that selecting the text toggles it.
- **FR-010**: A phone number is shown as XXX-XXX-XXXX, never with parentheses or spaces. A number that is not a 10 digit North American number (with or without a leading 1) is shown as it was entered.
- **FR-011**: A list that fits on one page reads "Runs: 4", or "Runs: 0" with "None". A paged list reads "Runs: 11-20 of 132". Headings and navigation that carry a count show the bare number.
- **FR-012**: Body text is at least 17 px, and no text is smaller than 14 px.
- **FR-013**: The silver heading of `specs/024-filters-and-grid/spec.md` FR-018 is only as wide as its text and count need.
- **FR-014**: The brand is the Andexor logo (`logo-gold.svg`, as on `andexor-net-website`) with "Andexor Carmen". Its alternative text is "Andexor Network logo".

### Saved views

- **FR-015**: Every view setting and every filter, the search text among them, is saved for the person in the database as it changes, and applied in every new session on any device. This replaces the exclusion of the search text in `specs/023-saved-views/spec.md` FR-002. The page number and the open record are still not saved.
- **FR-016**: A restored search never opens a record by itself.

### No keyboard shortcuts

- **FR-017**: The app has no keyboard shortcuts: no `n`, `/`, or `g` sequences, and no setting for them. This removes them from PRD 3.2 and 5.12 and from the `shell` view of `specs/023-saved-views/spec.md`. Tab, Enter, Space, and Escape still work on every control, as accessibility needs.

## How this breaks

| What goes wrong | What happens |
|-----------------|--------------|
| A saved search hides a company a person expects | Its chip is at the top of the filters, and "Clear all" removes it |
| A saved view cannot be read or written | As in `specs/023-saved-views/spec.md` |
| The task form is sent twice | The form is disabled while it sends; one task is made |
| A task cannot be saved | The form keeps the text and says why, with the request id |
| A task is ticked on two devices at once | The edit sends only the state; a 409 reads again |
| A phone number is not North American, or has an extension | It is shown as entered, never reshaped into a wrong number |

## Success Criteria

- **SC-001**: Feature 001 adds tests that fail for a form control without a label, for a phone number or a count formatted outside the one shared helper, and for a recommendation drawn without the Badge component.
- **SC-002**: Feature 001 adds a test that fails when a key listener on the document or window acts on a letter or a symbol.
- **SC-003**: A Playwright journey adds a task from the panel, ticks it by its text, and finds it under Completed.
- **SC-004**: A Playwright journey sets filters and a search, signs in again in a new browser context, and finds them applied.
