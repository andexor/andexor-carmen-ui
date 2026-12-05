<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Andexor Network, Inc.
Author: Ed Jenkins <ed@andexor.net>
-->

# Feature Specification: Filter companies by service needed

**Feature Branch**: `7-need-service-filter`

**Created**: 2026-12-05

**Status**: Accepted. Built with backlog feature 002 Quick add and Companies (PRD 5.2); there is no app yet.

**Input**: Issue #7. This spec adds to `PRD.md` and closes a row of its section 12.1. It uses API spec 089 of `andexor-carmen-api` (andexor/andexor-carmen-api#209), which must be merged first. Where this spec and the PRD differ, this spec governs.

## User Scenarios & Testing

### User Story 1 - Filter companies by service needed (Priority: P1)

**Acceptance Scenarios**:

1. **Given** a service picked in the filter,
   **When** the list is read,
   **Then** it is asked with `need_service_id` and shows what the API answers.
2. **Given** a filter that matches nothing,
   **When** the list is read,
   **Then** the empty state says so and offers to clear the filter.

## Requirements

- **FR-001**: The filter "Service needed" offers the active services of `GET /services` and sends `need_service_id`.
- **FR-002**: It says what it means: Need at or above the Reach out threshold of the settings.
- **FR-003**: It combines with the other filters, and the view remembers it.

## How this breaks

| What goes wrong | What the person sees |
|-----------------|----------------------|
| The read fails | The screen says so with the `request_id` and offers to try again; it never shows a failed read as an empty result |
| The field is missing, because the API is older than this feature | The type check against the generated contract fails the build, so it is not deployed |
| The remembered service no longer exists or is not active | The filter is dropped and the screen says so |
