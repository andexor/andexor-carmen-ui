<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Andexor Network, Inc.
Author: Ed Jenkins <ed@andexor.net>
-->

# Feature Specification: The import screen lists past imports

**Feature Branch**: `11-list-imports`

**Created**: 2026-12-05

**Status**: Accepted. Built with backlog feature 010 Import (PRD 5.10); there is no app yet.

**Input**: Issue #11. This spec adds to `PRD.md` and closes a row of its section 12.1. It uses API spec 091 of `andexor-carmen-api` (andexor/andexor-carmen-api#211), which must be merged first. Where this spec and the PRD differ, this spec governs.

## User Scenarios & Testing

### User Story 1 - The import screen lists past imports (Priority: P1)

**Acceptance Scenarios**:

1. **Given** past imports,
   **When** the import screen opens,
   **Then** they are listed, newest first, with file name, counts, and who started each.
2. **Given** the answer to the start of an import is lost,
   **When** the person looks at the list,
   **Then** the import can be found and opened, and the file is not sent again by itself.

## Requirements

- **FR-001**: The screen lists `GET /imports`, paged, and opens one with `GET /imports/{import_id}` for its duplicates, errors, and undo.
- **FR-002**: Each item shows its `status` without being opened: a yellow indicator for `RUNNING`, red for `FAILED`, and green for `DONE`. Each indicator also has its own icon and the label of the code from `GET /srt`, so color is never the only signal.
- **FR-003**: While an item is `RUNNING`, the list is read again, backing off, and not while the screen is hidden.
- **FR-004**: This replaces the sentence of PRD 5.10 that there is no list to find a lost import in.
- **FR-005**: Each item, listed or opened, shows its counts as sentences, each on its own line, for example:

  33 rows successfully imported.<br/>
  7 rows failed.<br/>
  40 rows total.

  They are `created_count`, `error_count`, and `row_count`, and a count of 1 says "row". Duplicates add the line "2 rows were duplicates." before the total, and rows that no count holds add "5 rows not processed yet." while the import is `RUNNING`, or "5 rows were not processed." when it has `FAILED`, so the lines always add up to the total. Those two lines appear only when their count is above 0.

## How this breaks

| What goes wrong | What the person sees |
|-----------------|----------------------|
| The read fails | The screen says so with the `request_id` and offers to try again; it never shows a failed read as an empty result |
| The field is missing, because the API is older than this feature | The type check against the generated contract fails the build, so it is not deployed |
| A status the screen does not know | It shows the code's label with a neutral indicator |
| Two imports of the same file | Both are listed with their times; the person decides, and the UI never picks one |
