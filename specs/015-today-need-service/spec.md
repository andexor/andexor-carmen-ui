<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Andexor Network, Inc.
Author: Ed Jenkins <ed@andexor.net>
-->

# Feature Specification: Worth a call names the service that drives Need

**Feature Branch**: `3-today-need-service`

**Created**: 2026-12-05

**Status**: Accepted. Built with backlog feature 005 Today (PRD 5.1); there is no app yet.

**Input**: Issue #3. This spec adds to `PRD.md` and closes a row of its section 12.1. It uses API spec 087 of `andexor-carmen-api` (andexor/andexor-carmen-api#207), which must be merged first. Where this spec and the PRD differ, this spec governs.

## User Scenarios & Testing

### User Story 1 - Worth a call names the service that drives Need (Priority: P1)

**Acceptance Scenarios**:

1. **Given** a top lead whose answer holds `need_service`,
   **When** Today shows it,
   **Then** the row shows Fit, Need, and the service's name with its Need score.
2. **Given** a top lead whose `need_service` is null,
   **When** Today shows it,
   **Then** the row shows Fit and Need and names no service.

## Requirements

- **FR-001**: Each lead under "Worth a call" shows `need_service.name` and `need_service.need_score`.
- **FR-002**: The UI does not work out the service itself.

## How this breaks

| What goes wrong | What the person sees |
|-----------------|----------------------|
| The read fails | The screen says so with the `request_id` and offers to try again; it never shows a failed read as an empty result |
| The field is missing, because the API is older than this feature | The type check against the generated contract fails the build, so it is not deployed |
| The service scores wait for a rescoring | The row shows what the API answers; it can differ from the company's Need until then |
