<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Andexor Network, Inc.
Author: Ed Jenkins <ed@andexor.net>
-->

# Feature Specification: A more enjoyable Overview on the company screen

**Feature Branch**: `28-overview-layout`

**Created**: 2026-12-06

**Status**: Draft. Proposed for Ed's review on the mock-up (https://claude.ai/artifact/FwLAnaNqkCuDfjKapCUxUA), where "Overview layout" switches between this and a compact list.

**Input**: Issue #28, and Ed, 2026-12-06: the compact list of fields and lines is nice but reminiscent of Salesforce; make it more fun while still somewhat compact. This changes the Overview of PRD 5.3.

## User Scenarios & Testing

### User Story 1 - Filling in a company is quick and pleasant (Priority: P1)

1. **Given** a company with empty fields,
   **When** a person chooses "Fill the next blank",
   **Then** the next empty field is scrolled to and focused, and the profile count rises when it is saved.
2. **Given** a field,
   **Then** a person types in it where it stands; there is no edit mode and no Save button.

## Requirements

- **FR-001**: At the top, a card with the company's initials, its summary, "Profile: 13 of 16 filled" with a bar, and "Fill the next blank", or "Profile complete". The bar is used because this count has a real maximum.
- **FR-002**: Fields are in four tiles, each with its own color and icon: "Reach them" (website, phone, email, each with its action), "Find them" (address, with a map link), "Know them" (name, industry, NAICS code, employees, meeting mode), and "Our story" (stage, source, owner, source reference, disqualified reason).
- **FR-003**: Stage is a path from Lead to Former, with Disqualified apart. A choice of few values (meeting mode, source, owner) is a joined group of buttons. With more values than fit, it is a select.
- **FR-004**: Every field keeps a visible label. An empty field has a dashed outline and invites input.
- **FR-005**: Domain, created, and updated are one labelled line below the tiles.
- **FR-006**: A field saves when a person leaves it or presses Enter, sends only itself, and shows that it was saved. Escape restores it.
- **FR-007**: The tiles are one column on phones.

## How this breaks

| What goes wrong | What happens |
|-----------------|--------------|
| A save fails | The typed text stays, marked as not saved, with "Try again" and the request id |
| Someone else changed the field | 409: both values are shown, and the person chooses |
| The value is refused (an address, a duplicate domain) | The API's reason is shown at the field |
| A person leaves the page while typing | The change is sent on leaving the field; unsent text is kept as a draft |
| A journey step is selected by mistake | The change is on the timeline, and "Undo" is offered; Customer and Disqualified ask first |

## Success Criteria

- **SC-001**: A Playwright journey fills two blanks from the button, changes the stage on the path, and finds both after a reload, on a desktop and a phone width.
