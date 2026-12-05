<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Andexor Network, Inc.
Author: Ed Jenkins <ed@andexor.net>
-->

# Feature Specification: Every list says how long it is, and nothing empty is hidden

**Feature Branch**: `19-lists-and-empty-sections`

**Created**: 2026-12-05

**Status**: Accepted. Built from backlog feature 001 on; there is no app yet.

**Input**: Issue #19, and Ed, 2026-12-05: the UI sets the page size, with no selector; counts such as "1-10 of 132" are always shown; empty sections are not hidden, and say "None". A CRM must not leave a person to find out what is missing and why. It uses API spec 096 of `andexor-carmen-api` (andexor/andexor-carmen-api#220), which must be merged first. Where this spec and the PRD differ, this spec governs.

## User Scenarios & Testing

### User Story 1 - Know how much there is (Priority: P1)

**Acceptance Scenarios**:

1. **Given** 132 companies on a phone,
   **When** the list opens,
   **Then** it shows 10 and "1-10 of 132", and "Next" shows "11-20 of 132".
2. **Given** the same list on a tablet or desktop,
   **Then** it shows 100 and "1-100 of 132".

### User Story 2 - See what is empty (Priority: P1)

1. **Given** a day with no renewals,
   **When** Today opens,
   **Then** the section "Renewals" is there, with "0 of 0" and "None".

## Requirements

- **FR-001**: A page holds at most 10 rows on a small screen (under 768 px wide) and 100 on a wider one. The UI sets `limit`; no screen offers a choice of page size. The API stays flexible.
- **FR-002**: Every list, section of a list, and column of the pipeline board shows its range and total, "1-10 of 132", or "0 of 0". It has "First", "Previous", "Next", and "Last", which are disabled, not hidden, when they cannot be used.
- **FR-003**: The total is the API's `total` (`totals` on Today, `row_count` in the import preview). A list that the API answers whole is cut into the same pages by the UI. A list of choices in a form holds every choice.
- **FR-004**: No section is hidden or collapsed because it is empty or does not apply yet. It shows its heading, "0 of 0", "None", and its action when it has one. A field or a count with no value is shown, as "None" or 0. This holds for every screen.
- **FR-005**: Today (PRD 5.1) always shows all its sections, in the PRD's order, each with its count and each empty one with "None". "Add" stays offered. Each section pages by itself, reading `GET /today` with its `limit` and `cursor`.
- **FR-006**: This replaces "each hidden when empty", "a full list says there may be more", and "An empty Today says so plainly" of PRD 5.1; "Sections that do not apply yet are collapsed to a single line" of PRD 5.3; and "load every page or say they are partial" of PRD 4.3 where a total is meant.
- **FR-007**: Feature 001 builds one list component that does FR-001, FR-002, and FR-004, and every screen uses it. A test fails for a list that shows no count, and the end-to-end tests check an empty section on Today.
- **FR-008**: When the width crosses 768 px, the list shows the page of the new size that holds the first row that was shown.

## How this breaks

| What goes wrong | What the person sees |
|-----------------|----------------------|
| A read fails | The section stays, with the error, its request id, and "Try again". It never shows "None" for a failed read |
| Rows are added or removed while a person pages | The total follows the newest read; a row can be repeated or skipped, and rows are matched by id before a bulk action |
| The page is now past the end | The list goes to the last page |
| The API has no total yet | The type check against the contract fails the build |

## Success Criteria

- **SC-001**: On a phone and on a desktop, no list lacks its count and no section of Today is missing.
