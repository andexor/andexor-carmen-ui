<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Andexor Network, Inc.
Author: Ed Jenkins <ed@andexor.net>
-->

# Feature Specification: Filters in the left navigation, and the Fit and Need grid

**Feature Branch**: `25-filters-and-grid`

**Created**: 2026-12-05

**Status**: Accepted. Built from backlog features 001 and 004 on; there is no app yet.

**Input**: Issue #25, and Ed, 2026-12-05, on the mock-up (https://claude.ai/artifact/FwLAnaNqkCuDfjKapCUxUA). Needs andexor/andexor-carmen-api#231 (filters, counts, Skip reason) and andexor/andexor-carmen-api#232 (pending scores). This changes PRD 5.2 (stage tabs, the grid) and PRD 3.2 (what the left navigation holds); where they differ, this spec governs. The mock-up shows the arrangement with made-up companies.

## User Scenarios & Testing

### User Story 1 - Filters as on microcenter.com (Priority: P1)

1. **Given** the Companies screen, before any search,
   **Then** the left navigation already holds the applied filters and every filter group.
2. **When** a person ticks an option,
   **Then** the results, the counts, and a chip for it appear at once, with no submit button.
3. **When** a person removes a chip, or chooses "Clear all",
   **Then** that filter, or every filter and the search text, is removed at once.

### User Story 2 - The grid says who to call (Priority: P1)

1. **Given** a person who has chosen no view,
   **Then** the grid view opens.
2. **Given** the grid view,
   **Then** beside it the same companies are listed under REACH OUT, MAYBE, and SKIP, each with "Need: XX, Fit: YY".
3. **When** a person selects a dot, a name on the grid, or a name in the list,
   **Then** the company opens.
4. **Given** a company under SKIP,
   **Then** the one question that counts most for it is written below its name, with its answer.

### User Story 3 - The table sorts the way I left it (Priority: P1)

1. **Given** the table view,
   **When** a person selects a column heading,
   **Then** the table sorts by it, a second selection reverses it, and a triangle in that heading shows which column and which direction.
2. **Given** a chosen sort,
   **When** the screen is opened again, on any device,
   **Then** the table is sorted the same way.

## Requirements

### Filters (every list screen that has filters)

- **FR-001**: Filters are in the left navigation, below the screen links. At their top are the applied filters as chips, each removable, and "Clear". With none applied it reads "None".
- **FR-002**: A change applies at once. Several options of one group widen the result; the groups together narrow it. The search text is a chip too.
- **FR-003**: Every option shows how many companies it would match. The count is a bare number, without parentheses, also in other headings. An option with none stays visible, dimmed, with 0.
- **FR-004**: On Companies the groups are Recommendation, Stage, City and state, ZIP code, Source, Service needed (the options and their names come from `GET /api/v1/services`, never from the UI), Geographic scale (Local, Regional, National, International, Unknown; spec 027 FR-013), Owner ("Mine"), and Archived. Stage tabs are removed. City and state, and ZIP code, show the five options with the most companies and every ticked one, then "Show all n".
- **FR-025**: The search box has no visible label, but has an accessible one ("Search").
- **FR-005**: Ticking a filter never opens a record by itself, also when one result is left. A submitted search does (`specs/022-search/spec.md`).
- **FR-006**: The filters are saved with the view (`specs/023-saved-views/spec.md`).
- **FR-007**: Below 1200 px the filters are in a panel that a button "Filters n" opens, n being the number applied. The chips stay visible above the results.
- **FR-008**: A choice between views is one joined toggle, each part with an icon left of its text: Grid, then Table. Grid is the default.
- **FR-009**: The screen uses the dark surfaces of PRD 3.1.
- **FR-018**: One reusable `h2` with one class draws every section heading of the filters, the grid's list, and the company screen (`specs/025-company-screen/spec.md`): a silver tab with its bottom right corner curved, 14 px dark text in Play, and an optional count at its end; in the main column it hangs from a silver rule. In the left filters it has the full width of the navigation and no rule. The text is real text, never part of an image.
- **FR-019**: The left navigation is as wide as the brand needs, and never narrower than 224 px. Filter text does not widen it.
- **FR-020**: Companies has no eyebrow above its title, and the filter headings are not eyebrows. This changes PRD 3.1 for these.

### Table

- **FR-021**: The columns are Recommendation, Stage, Name, City and state, ZIP code, Need, Fit, Next task, and Last activity. Every heading sorts the whole result, not only the page shown.
- **FR-022**: The heading in use shows a triangle: up for ascending, down for descending. Assistive technology is told the same (`aria-sort`). A first selection sorts text and dates of tasks ascending, and scores, recommendation, and last activity descending. Empty values come last in either direction.
- **FR-023**: Each change of sort is saved at once with the view (`specs/023-saved-views/spec.md`).
- **FR-024**: Table headings are in `blue-50`.

### Grid

- **FR-010**: Dots and their names both open the company. Companies on one spot show their number; choosing it keeps the tooltip open, in the same style as the hover tooltip, with each name opening its company. There is never a second tooltip.
- **FR-011**: Hover or keyboard focus on a dot shows, with its left edge at the left edge of the company's name and below it, "Need: XX, Fit: YY" and marks the company in the list, and the other way round.
- **FR-012**: There is no key. The list has the headings REACH OUT, MAYBE, and SKIP, each with its dot color and count, "None" when empty. Within a heading: Need from high to low, then Fit, then name.
- **FR-013**: A company without both Fit and Need is neither shown nor mentioned in the grid view, and the grid view's counts are of the companies shown. The table view lists it.
- **FR-014**: A company that is MAYBE only because confidence is low says "low confidence" in the list.
- **FR-015**: Under SKIP and under REACH OUT, a quick reason comes from the API, which computes it from the rubric. For SKIP it is the one answer that decided it. For REACH OUT (Ed, 2026-12-07) it is the strongest need found, worded as the rubric words it, and the fit answer that supports it ("Why: Do they appear in local search results? No. Do they have a marketing budget? Yes"). A SKIP reason is in a warm red and a REACH OUT reason in green. When there is none, no line is shown.
- **FR-016**: The grid reads again when the screen regains focus, and every 60 seconds while it is visible, so that scores that were pending appear without a reload.
- **FR-017**: The grid loads every page, or says that it is partial.
- **FR-026**: Companies that share a place on the grid are listed in one order everywhere: Need (highest first), then Fit (highest first), then name (A to Z). The tooltip of a place with several companies and the list in the right panel use the same order (Ed, 2026-12-06).

## Not in this feature

- A search of the area around a city or a ZIP code (geofencing). Ed wants it later.

## How this breaks

| What goes wrong | What happens |
|-----------------|--------------|
| A slow answer to an earlier filter arrives late | It is dropped; only the latest is shown |
| A read fails | The last results stay, marked as out of date, with the request id; never "no companies" |
| A saved filter names an option that no longer exists | It is dropped, and the screen says so |
| A company has no city or ZIP code | It matches no option of that group, and sorts last |
| A new sort cannot be saved | The table is sorted all the same, and the screen says the choice was not saved |
| A refresh fails | The grid stays as it was and says when it was last read |
| A company's name is long, or two dots are close | Names never cover a dot; the list always has the full name |

## Success Criteria

- **SC-001**: A Playwright journey ticks two filters, removes one by its chip, clears all, and opens a company from the grid and from the list, by pointer and by keyboard.
