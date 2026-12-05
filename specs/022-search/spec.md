<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Andexor Network, Inc.
Author: Ed Jenkins <ed@andexor.net>
-->

# Feature Specification: Search by phone, and one result opens at once

**Feature Branch**: `21-search`

**Created**: 2026-12-05

**Status**: Accepted. Built from backlog feature 002 on; there is no app yet.

**Input**: Issue #21, and Ed, 2026-12-05: Companies must be searchable by phone number; whenever a search for anything returns only one item, go directly to it instead of showing a list. Needs API spec 097 of `andexor-carmen-api` (andexor/andexor-carmen-api#222) and the totals of API spec 096. This changes PRD 5.2 and 5.12; where they differ, this spec governs.

## User Scenarios & Testing

### User Story 1 - Find a company by phone (Priority: P1)

1. **Given** a contact with the phone `(555) 201-7788`,
   **When** a person searches `555.201.7788`,
   **Then** that company opens, with the contact marked.

### User Story 2 - One result opens (Priority: P1)

1. **Given** a search with exactly one result,
   **When** the person presses Enter or the search button,
   **Then** the record opens, and says it was the only match for the text.
2. **Given** two or more results,
   **Then** a list shows them with its count.

## Requirements

- **FR-001**: The search box of the shell and of Companies finds a company by its name, website, or phone, or a contact's name, email, or phone, however the number is typed. The box names these. A result says what matched.
- **FR-002**: Every search in the app opens the record at once when its total is exactly 1. This happens when the search is submitted (Enter, the search button, or the dialer of a phone keyboard). While a person is still typing, results update and the screen does not change.
- **FR-003**: A search covers the archived companies too. The record opens only when both together hold exactly one. Otherwise the two lists are shown, each with its count, "None" when empty.
- **FR-004**: When filters are set and the search finds nothing, the screen says how many matches there are without the filters, and offers to remove them.
- **FR-005**: In a form field that looks a record up (the company of a task, say), a single match is selected, shown, and can be changed. Nothing is saved until the person saves.
- **FR-006**: "Back" from a record opened this way returns to the screen before the search, and does not search and open it again.
- **FR-007**: Only the answer to the latest search is used. A failed or partial read opens nothing and never reads as "no results": the screen says which part failed.

## How this breaks

| What goes wrong | What happens |
|-----------------|--------------|
| A slow answer to an earlier search arrives late | It is dropped (FR-007) |
| One of the two reads (active, archived) fails | Nothing opens; the list that was read is shown, and the other says it failed |
| The record is deleted between the search and the opening | The company screen says it is gone, and "Back" works |
| Unsaved typing on the current screen | It is kept as a draft, as the PRD requires, before another record opens |

## Success Criteria

- **SC-001**: A Playwright journey searches a phone number and lands on the company without choosing from a list.
