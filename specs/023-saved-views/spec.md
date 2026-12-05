<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Andexor Network, Inc.
Author: Ed Jenkins <ed@andexor.net>
-->

# Feature Specification: Views are saved in the database

**Feature Branch**: `23-saved-views`

**Created**: 2026-12-05

**Status**: Accepted. Built from backlog feature 001 on; there is no app yet.

**Input**: Issue #23, and Ed, 2026-12-05: "The view is remembered" must be done in the database, so that customizations are not lost when a cookie expires or is deleted, and the stored preferences are always applied when a view is shown. Needs API spec 098 of `andexor-carmen-api`. This changes PRD section 1 ("stores only small conveniences in the browser (the last view...)") and PRD 5.2; where they differ, this spec governs.

## User Scenarios & Testing

### User Story 1 - My views follow me (Priority: P1)

1. **Given** a person chose the grid, the Prospects tab, and sorting by Need,
   **When** they clear the browser, or sign in on a phone,
   **Then** Companies shows the grid, Prospects, by Need.

## Requirements

- **FR-001**: Saved for each person, by view:

| View name | What is saved |
|-----------|---------------|
| `companies` | Table or grid, stage tab, every filter, sort |
| `pipeline` | Filters, sort, the column shown on a phone |
| `tasks` | Filters, sort |
| `company-timeline` | The kind filter |
| `model-report` | Counts or Findings, filters |
| `shell` | Single-key shortcuts on or off |

A later feature that adds a choice to a view adds it here and saves it the same way.

- **FR-002**: Not saved: the search text, the page number, and the open record. The page size is fixed (`specs/021-lists-and-empty-sections/spec.md`).
- **FR-003**: A view is first drawn after the preferences are read, so it never shows the defaults and then jumps. They are read again when the screen regains focus.
- **FR-004**: Each change is saved at once with `PATCH /me/preferences/{view}`, holding only what changed. There is no Save button.
- **FR-005**: "Reset view" returns a view to the defaults, by sending null for its settings.
- **FR-006**: A link that names filters shows them for that visit. They are saved only when the person then changes a setting, and only that setting.
- **FR-007**: A stored value that no longer exists (a removed code or owner) is replaced on screen by the default, and the screen says which. The stored value is left until the person chooses another.
- **FR-008**: Browser storage holds only text that is not yet sent: form drafts and entries held while offline. No view setting is kept only there or in a cookie.

## How this breaks

| What goes wrong | What happens |
|-----------------|--------------|
| The preferences cannot be read | The view shows the defaults and says "Your saved view could not be loaded", with "Try again". Nothing is written unless the person changes a setting, and then only that one |
| A save fails | The screen keeps the choice, says it is not saved, and offers "Try again" |
| Two devices change different settings | Both are kept; the API merges them |
| Two quick changes of one setting | They are sent in order, so the last one stays |

## Success Criteria

- **SC-001**: A Playwright journey saves a view, clears the browser's storage and cookies for Carmen, signs in, and finds the view as it was.
- **SC-002**: Feature 001 adds a test that fails when browser storage is used outside the module for unsent text.
