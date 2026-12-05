<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Andexor Network, Inc.
Author: Ed Jenkins <ed@andexor.net>
-->

# Feature Specification: The company list shows the next task and the last activity

**Feature Branch**: `5-company-next-task`

**Created**: 2026-12-05

**Status**: Accepted. Built with backlog feature 002 Quick add and Companies (PRD 5.2); there is no app yet.

**Input**: Issue #5. This spec adds to `PRD.md` and closes a row of its section 12.1. It uses API spec 088 of `andexor-carmen-api` (andexor/andexor-carmen-api#208), which must be merged first. Where this spec and the PRD differ, this spec governs.

## User Scenarios & Testing

### User Story 1 - The company list shows the next task and the last activity (Priority: P1)

**Acceptance Scenarios**:

1. **Given** a company with a next task and a last activity,
   **When** the list shows it,
   **Then** the task's title and due date and the time of the activity are shown.
2. **Given** a company with neither,
   **When** the list shows it,
   **Then** the two places say there is none.

## Requirements

- **FR-001**: The table and the cards show `next_task` (title and due date, overdue marked) and `last_activity_at`.
- **FR-002**: The list is read once: no call is made per row.
- **FR-003**: The list cannot be sorted by either, and offers no such sort.
- **FR-004**: `last_activity_at` is the time of the latest entry of any kind on the company's timeline, also one Carmen wrote. An entry dated ahead does not count until its time.

## How this breaks

| What goes wrong | What the person sees |
|-----------------|----------------------|
| The read fails | The screen says so with the `request_id` and offers to try again; it never shows a failed read as an empty result |
| The field is missing, because the API is older than this feature | The type check against the generated contract fails the build, so it is not deployed |
| The task is completed elsewhere | The list reads again when it regains focus |
