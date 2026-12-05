<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Andexor Network, Inc.
Author: Ed Jenkins <ed@andexor.net>
-->

# Feature Specification: The model report, in two forms

**Feature Branch**: `17-model-report`

**Created**: 2026-12-05

**Status**: Accepted. Built as backlog feature 014; there is no app yet.

**Input**: Issue #17, and Ed, 2026-12-05: show a report with counts only and a report with more detail, to review both and see which is more effective, for every role (`READER`, `MEMBER`, `ADMIN`). It uses API specs 094 and 095 of `andexor-carmen-api` (andexor/andexor-carmen-api#217 and #218), which must be merged first. Where this spec and the PRD differ, this spec governs.

## User Scenarios & Testing

### User Story 1 - Compare the two forms (Priority: P1)

**Acceptance Scenarios**:

1. **Given** a person of any of the three roles,
   **When** they open "Model report" from the navigation,
   **Then** they see the view "Counts", and can change to the view "Findings".
2. **Given** filters chosen in one view,
   **When** the person changes the view,
   **Then** the same filters apply, so that both show the same findings.

### User Story 2 - Read why (Priority: P2)

1. **Given** a row of "Counts",
   **When** the person selects it,
   **Then** "Findings" opens, filtered to that model, question, and kind of finding.

## Requirements

- **FR-001**: The screen "Model report" has its own place in the navigation and is open to every role. It is not part of Settings, which is for `ADMIN`. The statistics per model of PRD 5.11 stay where they are.
- **FR-002**: The view "Counts" reads `GET /api/v1/reports/models`. It has the sections "Strong evidence", "Weak evidence", "Not sure", and "Evidence not rated", each grouped by question and then answer, with for each model the number of findings and of companies. Weak evidence separates what is in the scores from what was left out (`counted`). Every section is shown, also an empty one, with "0 of 0" and "None". A null answer shows as "No answer shown".
- **FR-003**: The view "Findings" reads `GET /api/v1/reports/models/findings`, newest first, a page at a time. Each finding shows the model, the question as asked, the kind, whether it is in the scores, the answer, the probability and evidence numbers, the day, the run's rating, and the explanation. A field with no value says "None". The list shows its counts, such as "1-10 of 132" (spec 021).
- **FR-004**: Each kind of finding shows what it means where it appears (API spec 072, note 2), with an icon and a word, never color alone.
- **FR-005**: Both views filter by model, question, kind, and a first and last day. A relative date is turned into a date on the screen before it is sent. The filters and the view are in the address, so a view can be returned to.
- **FR-006**: "Findings" says above the list: "Names and addresses are removed automatically. The text can still point to a company. Do not share it outside Carmen." No finding links to a company or a run.
- **FR-007**: The explanation is shown as plain text, with no links made from it.
- **FR-008**: Each view has its own states for loading, no findings ("None"), and a failed read with a way to try again. A failure of one does not empty the other.

## How this breaks

| What goes wrong | What the person sees |
|-----------------|----------------------|
| A read fails | The error with its request id, and "Try again" |
| The API does not have the endpoint yet | The same; nothing else on the app is affected |
| A run finishes while pages are read | A finding can appear twice across pages; the list drops an exact repeat |
| The first day is after the last | The form says so and sends nothing |

Both views only read, so two people, or two tabs, cannot disturb each other.

## Success Criteria

- **SC-001**: A `READER` can open both views.
- **SC-002**: After using both, Ed says which to keep; that choice is a new specification.
