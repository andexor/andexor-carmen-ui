<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Andexor Network, Inc.
Author: Ed Jenkins <ed@andexor.net>
-->

# Feature Specification: A more enjoyable Overview on the company screen

**Feature Branch**: `28-overview-layout`

**Created**: 2026-12-06

**Status**: Draft. Proposed for Ed's review on the mock-up (https://claude.ai/artifact/FwLAnaNqkCuDfjKapCUxUA), which shows only this layout; Ed chose it and dropped the compact list.

**Input**: Issue #28, and Ed, 2026-12-06: the compact list of fields and lines is nice but reminiscent of Salesforce; make it more fun while still somewhat compact. This changes the Overview of PRD 5.3.

## User Scenarios & Testing

### User Story 1 - Filling in a company is quick and pleasant (Priority: P1)

1. **Given** a field, **Then** a person types in it where it stands; there is no edit mode and no Save button, and an empty field looks and behaves like a filled one.
2. **Given** a website, a phone, an email, or a LinkedIn address, **When** a person chooses its button, **Then** the site opens in a new tab, the phone dialer opens, or a new email opens.
3. **Given** an address, **When** a person chooses "Map", **Then** Google Maps opens in a new tab, searching for it.

## Requirements

- **FR-001**: There is no summary card, progress bar, or "fill the next blank". Overview starts with its tiles.
- **FR-002**: Fields are in four tiles, each with its own color and icon, 24 px apart, two to a row where the width allows and one on phones: "Reach Them", "Find Them", "Know Them", and "Our Story". "Our Story" is arranged as a stack (stage path first, then source, owner, source reference, disqualified reason) so that it does not need the width of a fourth column.
- **FR-003**: "Reach Them" is a grid: each row is a label, a field, and a button, every field of the same width and every button of the same width. Website ("Visit"), phone ("Call"), email ("Email"), and the company's LinkedIn address ("Visit") open in a new tab where they leave the app. A button of an empty field is disabled; the field itself is not marked.
- **FR-004**: "Find Them" has street, city, state, ZIP code, and country. "Map" is a button on the same line as the heading, to its right.
- **FR-005**: "Know Them" has name, industry, NAICS code, employees, geographic scale, and meeting mode. Geographic scale is a joined group of buttons: Local, Regional, National, International, Unknown (spec 027 FR-013). Meeting mode is a set of checkboxes (in person, video, phone) arranged vertically, any number of which may be checked.
- **FR-006**: Stage is a path from Lead to Former, with Disqualified apart. A choice of one of few values (source, owner) is a joined group of buttons. With more values than fit, it is a select.
- **FR-007**: Every field keeps a visible label. An empty field looks and behaves as a filled one, with no dashed outline. A text field filled in by the browser keeps the dark background.
- **FR-008**: Domain, created, and updated are in the header of the company screen, one under the other (spec 025 FR-001), not in Overview.
- **FR-009**: A field saves when a person leaves it, presses Enter, or stops typing for 2 seconds, sends only itself, and shows nothing when it succeeds. Escape restores it.

## How this breaks

| What goes wrong | What happens |
|-----------------|--------------|
| A save fails | The typed text stays, marked as not saved, with "Try again" and the request id |
| Someone else changed the field | 409: both values are shown, and the person chooses |
| The value is refused (an address, a duplicate domain) | The API's reason is shown at the field |
| A person leaves the page while typing | The change is sent on leaving the field; unsent text is kept as a draft |
| A journey step is selected by mistake | The change is on the timeline, and "Undo" is offered; Customer and Disqualified ask first |

## Success Criteria

- **SC-001**: A Playwright journey fills two blanks, checks two meeting modes, changes the stage on the path, and finds all after a reload, on a desktop and a phone width.
