<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Andexor Network, Inc.
Author: Ed Jenkins <ed@andexor.net>
-->

# Feature Specification: Search shows the contact that matched

**Feature Branch**: `13-matched-contacts`

**Created**: 2026-12-05

**Status**: Accepted. Built with backlog feature 012 Shortcuts and polish (PRD 5.12); there is no app yet.

**Input**: Issue #13. This spec adds to `PRD.md` and closes a row of its section 12.1. It uses API spec 092 of `andexor-carmen-api` (andexor/andexor-carmen-api#212), which must be merged first. Where this spec and the PRD differ, this spec governs.

## User Scenarios & Testing

### User Story 1 - Search shows the contact that matched (Priority: P1)

**Acceptance Scenarios**:

1. **Given** a search that matches a contact,
   **When** the results show,
   **Then** the company's row names the contact and its email.
2. **Given** a search that matches the company only,
   **When** the results show,
   **Then** the row names no contact.

## Requirements

- **FR-001**: The search box shows, under each company, the contacts of `matched_contacts`: at most 3, then the number of the others.
- **FR-002**: A contact's name and email are shown as text and are never logged.

## How this breaks

| What goes wrong | What the person sees |
|-----------------|----------------------|
| The read fails | The screen says so with the `request_id` and offers to try again; it never shows a failed read as an empty result |
| The field is missing, because the API is older than this feature | The type check against the generated contract fails the build, so it is not deployed |
| An older answer arrives after a newer search | It is ignored: results always belong to the text in the box |
