<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Andexor Network, Inc.
Author: Ed Jenkins <ed@andexor.net>
-->

# Feature Specification: A deal card shows its days in stage

**Feature Branch**: `9-deal-stage-entered`

**Created**: 2026-12-05

**Status**: Accepted. Built with backlog feature 007 Pipeline and deals (PRD 5.7); there is no app yet.

**Input**: Issue #9. This spec adds to `PRD.md` and closes a row of its section 12.1. It uses API spec 090 of `andexor-carmen-api` (andexor/andexor-carmen-api#210), which must be merged first. Where this spec and the PRD differ, this spec governs.

## User Scenarios & Testing

### User Story 1 - A deal card shows its days in stage (Priority: P1)

**Acceptance Scenarios**:

1. **Given** a deal whose `stage_entered_at` was 3 days ago,
   **When** the board shows it,
   **Then** the card says 3 days in stage.
2. **Given** a deal moved to another stage,
   **When** the move is confirmed,
   **Then** the card counts from the new `stage_entered_at`.

## Requirements

- **FR-001**: The card shows whole calendar days between `stage_entered_at` and today, both in the viewer's time zone; the same day is 0.
- **FR-002**: The arithmetic is pure code with unit and property tests.

## How this breaks

| What goes wrong | What the person sees |
|-----------------|----------------------|
| The read fails | The screen says so with the `request_id` and offers to try again; it never shows a failed read as an empty result |
| The field is missing, because the API is older than this feature | The type check against the generated contract fails the build, so it is not deployed |
| The viewer's clock is behind the API's | The count is never shown below 0 |
| A value that cannot be read as a time | The card shows no count and the error is logged |
