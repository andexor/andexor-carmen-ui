<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Andexor Network, Inc.
Author: Ed Jenkins <ed@andexor.net>
-->

# Feature Specification: Questions about a change of recommendation

**Feature Branch**: `31-questions`

**Created**: 2026-12-06

**Status**: Draft. Mock-up: https://claude.ai/artifact/FwLAnaNqkCuDfjKapCUxUA (Scoring and Tasks of a company, for example Oak Hill Law).

**Input**: Issue #31, and Ed, 2026-12-06: when we notice a change in the recommendation, ask "What happened between 11/30/2025 and 03/14/2026 that moved the recommendation from MAYBE to REACH OUT?"; a "Question And Answer" feature with a new `qna` table; unanswered questions appear in the task list and in Next task; the question sits right in the list of reports. API side: `andexor-carmen-api` issue 233.

## User Scenarios & Testing

### User Story 1 - A question appears where the change is (Priority: P1)

1. **Given** two consecutive reports of a company with different recommendations, **Then** the reports table shows one question between them, with "Answer".
2. **When** a person answers, **Then** the answer is shown under the question, the button reads "Edit answer", and the question moves from TODO to Completed in Tasks.

### User Story 2 - An open question is on the to-do list (Priority: P1)

1. **Given** an unanswered question, **Then** it is in TODO of the Tasks section, after the tasks that have a due date, and Next task shows it when no task is due.
2. **Given** a company with none, **Then** nothing is added and the sections say "None".

## Requirements

- **FR-001**: A change of recommendation between two consecutive reports of one company makes exactly one question, however many times the same pair is scored or read. The API makes it in the same transaction as the score that caused it.
- **FR-002**: The question reads "What happened between {date of the first report} and {date of the second} that moved the recommendation from {first} to {second}?", with dates as MM/DD/YYYY and the two recommendations as uppercase words (for example MAYBE, REACH OUT). The UI builds the text from the two reports; the API stores the two reports and the two recommendation codes, not text.
- **FR-003**: In the reports table the question is a full-width row between the two reports. It has the text, the answer if there is one, and one button: "Answer", or "Edit answer". The button has clear space above it.
- **FR-004**: The form is a dialog with one labelled text field ("Answer"), required, at most 4000 characters, shown as plain text everywhere. Saving sends only the answer. A person can change an answer later; automation never writes or replaces one.
- **FR-005**: In Tasks, an open question is a TODO item (the word "Question", its text, "Answer"), listed after the tasks with a due date, oldest first. An answered one is under Completed. The counts of the section, its heading, and the page navigation include them. Questions are not tasks in the database: the list is built from both.
- **FR-006**: Next task shows the next task with a due date; with none, the oldest open question; with neither, "None". The "Next task" column of the company list is unchanged: a question has no due date.
- **FR-007**: A question is never deleted by a person. It goes with its company.
- **FR-008**: The list of reports shows the question for each report that is shown. When only the newest reports are shown, the question before the oldest of them is still shown.

## How this breaks

| What goes wrong | What happens |
|-----------------|--------------|
| Two scores of one company finish at once | One question: a unique index on company, first report, and second report, and an insert that ignores a duplicate |
| Two people answer at once | The save carries the version it was based on; the second gets 409, the form reads again and shows both |
| An answer is empty, too long, or contains markup | The form refuses empty and too long with a reason; markup is stored as typed and shown as text |
| The save fails | The dialog keeps the text and says why, with the request id |
| A report is added between two others later | Does not happen: reports are only added at the end. A pair that is no longer consecutive keeps its question |
| The recommendation changes back and forth | One question for each change |
| The same page is open on two devices | The answer appears on the other after the next read; no push |

## Success Criteria

- **SC-001**: A Playwright journey finds the question between two reports of a seeded company, answers it, and finds it under Completed after a reload.
- **SC-002**: Feature 001 adds a test that fails when a question is drawn outside the one shared helper that builds its text.
- **SC-003**: The API issue has a test with two scores finishing at once and a test with two answers at once, on the real schema.
