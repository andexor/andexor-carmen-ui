<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Andexor Network, Inc.
Author: Ed Jenkins <ed@andexor.net>
-->

# Feature Specification: Questions about a change of recommendation

**Feature Branch**: `31-questions`

**Created**: 2026-12-06

**Status**: Draft. Mock-up: https://claude.ai/artifact/FwLAnaNqkCuDfjKapCUxUA (Scoring and Tasks of a company, for example Oak Hill Law).

**Input**: Issue #31, and Ed, 2026-12-06: when we notice a change in the recommendation, ask "What happened between 11/30/2025 and 03/14/2026 that moved the recommendation from MAYBE to REACH OUT?"; a "Question And Answer" feature with a new `qna` table; unanswered questions appear in the task list, in Next task, and on the Today page; the question sits right in the list of reports. Reports are observations and conclusions, so a person may ask any number of questions, also about the same report; the automatic question is only the first and most common kind. Two people may answer at once without a conflict. API side: `andexor-carmen-api` issue 233.

## User Scenarios & Testing

### User Story 1 - A question appears where the change is (Priority: P1)

1. **Given** two consecutive reports of a company with different recommendations, **Then** the reports table shows one question between them, with "Add Answer".
2. **When** a person answers, **Then** the answer is shown under the question, the button reads "Edit answer", and the question moves from TODO to Completed in Tasks.

### User Story 2 - An open question is on the to-do list (Priority: P1)

1. **Given** an unanswered question, **Then** it is in TODO of the Tasks section, after the tasks that have a due date, and Next task shows it when no open task has a due date.
2. **Given** a company with none, **Then** nothing is added and the sections say "None".
3. **Given** open questions, **Then** the Today page lists them in a section "Questions", with the count, oldest first, "None" when empty, each with "Add Answer".

### User Story 3 - A person asks their own question (Priority: P2)

1. **Given** a report, **When** a person chooses "Ask Question" on its row and types a question, **Then** it is added under that report, whatever other questions it already has.
2. **Given** the Tasks section, **When** a person chooses "Ask Question", **Then** the question belongs to the company and to no report.

### User Story 4 - Two people answer at once (Priority: P1)

1. **Given** two people answering the same question at the same time, **Then** both answers are saved and shown one after the other, each with its author and time, and nobody gets an error.

## Requirements

- **FR-001**: A question has a kind. `RECOMMENDATION_CHANGE` is made by the API, in the same transaction as the score that caused it, when the recommendation of a company differs from the recommendation of its previous report. `ASKED` is made by a person. Other kinds may come later as Ed finds them.
- **FR-002**: Only a `RECOMMENDATION_CHANGE` question is limited to one for each pair of consecutive reports, by a unique index that holds for that kind only, so that two scores finishing at once do not make two. There is no limit on `ASKED` questions: any number may be asked about one report or one company, and the same words may be asked twice.
- **FR-003**: The text of a `RECOMMENDATION_CHANGE` question is "What happened between {date of the first report} and {date of the second} that moved the recommendation from {first} to {second}?", with dates as MM/DD/YYYY and the recommendations as uppercase words (for example MAYBE, REACH OUT). The UI builds it from the two reports; the API stores the two reports and the two recommendation codes, not text. An `ASKED` question stores its own text (required, at most 1000 characters) and optionally the report it is about.
- **FR-004**: In the reports table a question is a full-width row under the report it is about (for a `RECOMMENDATION_CHANGE`, between the two reports). It has the text and its answers, and the buttons "Add Answer" and, for an `ASKED` question, nothing else. Each report row has "Ask Question". The buttons have clear space above them.
- **FR-005**: An answer is an entry, not one shared text: its text (required, 1 to 4000 characters, shown as plain text everywhere), its author, and its time. A question is answered when it has at least one entry. Saving adds an entry and never touches another. The entries are shown oldest first.
- **FR-006**: A person may edit their own entry. That save carries the version of the entry it is based on; if the entry changed meanwhile (the same person on two devices), the answer is 409 and the form reads again and shows both. Nobody can edit another person's entry. Automation never writes or changes an entry.
- **FR-007**: In Tasks, an open question is a TODO item (the word "Question", its text, "Add Answer"), listed after the tasks with a due date, oldest first. An answered one is under Completed. The counts of the section, its heading, and the page navigation include them. Questions are not tasks in the database: the list is built from both.
- **FR-008**: Next task, on the company screen and as the "Next task" column of the company list, shows the next task with a due date; with none, the oldest open question, as "Question: " and its whole text; with neither, "None". This changes `specs/016-company-next-task/spec.md`. When the column is sorted, a question counts as having no due date, so it sorts after every task with a date.
- **FR-009**: The Today page has the section "Questions" of the open questions of every company, oldest first, 10 or 100 to a page as for every list, each with the company name (a link) and "Add Answer".
- **FR-010**: A question and its entries are never deleted by a person. They go with their company.
- **FR-011**: When only the newest reports are shown, the questions under a shown report are shown, and so is the `RECOMMENDATION_CHANGE` question before the oldest of them.

## How this breaks

| What goes wrong | What happens |
|-----------------|--------------|
| Two scores of one company finish at once | One `RECOMMENDATION_CHANGE` question: the unique index of that kind, and an insert that ignores a duplicate |
| Two people answer at once | Two entries; each insert stands alone, so there is nothing to conflict |
| A person edits their entry on two devices | The second save is 409; the form reads again and shows both |
| An answer or question is empty, too long, or contains markup | The form refuses empty and too long with a reason; markup is stored as typed and shown as text |
| The save fails | The dialog keeps the text and says why, with the request id |
| A report is added between two others later | Does not happen: reports are only added at the end. A pair that is no longer consecutive keeps its question |
| The recommendation changes back and forth | One question for each change |
| A question names a report of another company | The API refuses it (422) and the database has a foreign key that checks the company |
| The same page is open on two devices | The answer appears on the other after the next read; no push |
| Many open questions | The lists are paged; the Today page and Next task read the oldest first |

## Success Criteria

- **SC-001**: A Playwright journey finds the question between two reports of a seeded company, answers it as two people at once, asks one more question about the same report, and finds the first under Completed and the second under TODO after a reload.
- **SC-002**: Feature 001 adds a test that fails when a question is drawn outside the one shared helper that builds its text.
- **SC-003**: The API issue has a test with two scores finishing at once (one question) and a test with two answers at once (two entries), on the real schema.
