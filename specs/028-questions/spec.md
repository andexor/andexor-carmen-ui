<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Andexor Network, Inc.
Author: Ed Jenkins <ed@andexor.net>
-->

# Feature Specification: Questions about a change of recommendation

**Feature Branch**: `31-questions`

**Created**: 2026-12-06

**Status**: Draft. Mock-up: https://claude.ai/artifact/FwLAnaNqkCuDfjKapCUxUA (Scoring and Tasks of a company, for example Oak Hill Law).

**Changed**: Issue #33, 2026-12-07: lists are newest first and open by default, with "Show All"; the API contract is cited (FR-013).

**Input**: Issue #31, and Ed, 2026-12-06: when we notice a change in the recommendation, ask "What happened between 11/30/2025 and 03/14/2026 that moved the recommendation from MAYBE to REACH OUT?"; a "Question And Answer" feature with a new `qna` table; unanswered questions appear in the task list, in Next task, and on the Today page; the question sits right in the list of reports. Reports are observations and conclusions, so a person may ask any number of questions, also about the same report; the automatic question is only the first and most common kind. Two people may answer at once without a conflict. API side: `andexor-carmen-api` issue 233.

## User Scenarios & Testing

### User Story 1 - A question appears where the change is (Priority: P1)

1. **Given** two consecutive reports of a company with different recommendations, **Then** the Questions section lists one question about the later report, with "Answer". **When** it is answered, **Then** it leaves the list, which shows only open questions, and is seen again after "Show All".
2. **When** a person answers, **Then** the answer is shown under the question, the button reads "Edit answer", and the question moves from TODO to Completed in Tasks.

### User Story 2 - An open question is on the to-do list (Priority: P1)

1. **Given** an unanswered question, **Then** Next Task shows it when no open task has a due date, and the Tasks section does not list questions.
2. **Given** a company with none, **Then** nothing is added and the sections say "None".
3. **Given** open questions, **Then** the Today page lists them in a section "Questions", with the count, newest first, "None" when empty, each with "Answer".

### User Story 3 - A person asks their own question (Priority: P2)

1. **Given** the Questions section, **When** a person chooses "Add", types a question, and optionally picks one of the reports, **Then** it is added, whatever other questions it already has.
2. **Given** a question with no report, **Then** it reads "About the company".

### User Story 4 - Two people answer at once (Priority: P1)

1. **Given** two people answering the same question at the same time, **Then** both answers are saved and shown one after the other, each with its author and time, and nobody gets an error.

## Requirements

- **FR-001**: A question has a kind. `RECOMMENDATION_CHANGE` is made by the API, in the same transaction as the score that caused it, when the recommendation of a company differs from the recommendation of its previous report. `ASKED` is made by a person. Other kinds may come later as Ed finds them.
- **FR-002**: Only a `RECOMMENDATION_CHANGE` question is limited to one for each pair of consecutive reports, by a unique index that holds for that kind only, so that two scores finishing at once do not make two. There is no limit on `ASKED` questions: any number may be asked about one report or one company, and the same words may be asked twice.
- **FR-003**: The text of a `RECOMMENDATION_CHANGE` question is "What happened between {date of the first report} and {date of the second} that moved the recommendation from {first} to {second}?", with dates as MM/DD/YYYY and the recommendations as uppercase words (for example MAYBE, REACH OUT). The UI builds it from the two reports; the API stores the two reports and the two recommendation codes, not text. An `ASKED` question stores its own text (required, at most 1000 characters) and optionally the report it is about.
- **FR-004**: The company screen has a section "Questions" after Scoring (Ed chose this, 2026-12-07). Each question is a row with two columns: on the left its state ("Open" or "Answered") with "Answer" under it, on the right its text, a line "About the {date} report, asked {date}" (or "About the company"), its entries (author, date, text, and "Edit" on the person's own). Questions are newest first (Ed, 2026-12-07: every list by date is newest first). The section shows only the open questions by default; "Show All" under the list shows the answered ones too, dimmer, and while everything is shown the button reads "Show Open Questions". With no open question the section says "None". "Add" under the list opens a form with the text and an optional report. The reports table has no question rows and no question buttons.
- **FR-005**: An answer is an entry, not one shared text: its text (required, 1 to 4000 characters, shown as plain text everywhere), its author, and its time. A question is answered when it has at least one entry. Saving adds an entry and never touches another. The entries are shown newest first.
- **FR-006**: A person may edit their own entry. That save carries the version of the entry it is based on; if the entry changed meanwhile (the same person on two devices), the answer is 409 and the form reads again and shows both. Nobody can edit another person's entry. Automation never writes or changes an entry.
- **FR-007**: The Tasks section lists only tasks. Questions are in their own section.
- **FR-008**: Next task, on the company screen and as the "Next task" column of the company list, shows the next task with a due date; with none, the oldest open question, as "Question: " and its whole text; with neither, "None". The API answers `next_task` and `next_question` side by side and does not choose between them: the UI shows `next_task` when it has a `due_date`, else `next_question`, else "None". This is one question to act on, not a list, so it is the oldest and not the newest. This changes `specs/016-company-next-task/spec.md`. When the column is sorted, a question counts as having no due date, so it sorts after every task with a date.
- **FR-009**: The Today page has the section "Questions" of the open questions of every company that is not archived, newest first, 10 or 100 to a page as for every list, each with the company name (a link) and "Answer".
- **FR-010**: A question and its entries are never deleted by a person. They go with their company.
- **FR-011**: The Questions section shows every open question, and every question after "Show All", whichever reports the reports table shows.
- **FR-012**: A report, as the API names it, is a scoring run that was applied to the company. A comparison run that was never applied is no report: it raises no question, and the form's report choice lists only reports.
- **FR-013**: The API contract this spec uses (API specs 107 and 108, issue 233; the OpenAPI document governs):
  - `GET /api/v1/companies/{company_id}/questions`: open questions by default, all with `status=ALL`, newest first, paged, with a total.
  - `GET /api/v1/questions/open`: the open questions of every company that is not archived, newest first, paged, with a total, each with `company_name`.
  - `POST /api/v1/companies/{company_id}/questions`: `{"question": "...", "ai_run_id": "..."}`; the report is optional.
  - `POST /api/v1/questions/{question_id}/answers`: `{"body": "..."}`.
  - `PATCH /api/v1/answers/{answer_id}`: `{"body": "...", "version": 1}`; 409 means the entry changed since it was read, 403 means it is another person's entry.
  - A question carries `report` and `previous_report` (id, created_at, applied_at), `from_recommendation`, `to_recommendation`, and `answers`; an answer carries `created_by`, a user id.
  - The company list answers `next_question` beside `next_task`.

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
| A question names a report of another company, or a run that was never applied | The API refuses it (400) and the database has a foreign key that checks the company |
| A person edits another person's entry | The API refuses it (403); the UI shows "Edit" only on the person's own entries |
| The same page is open on two devices | The answer appears on the other after the next read; no push |
| Many open questions | The lists are paged and newest first; Next task reads the oldest open question |

## Success Criteria

- **SC-001**: A Playwright journey finds the question between two reports of a seeded company in the default list, answers it as two people at once, asks one more question about the same report, and after a reload finds that the answered one has left the list and the new one is shown, then finds the answered one again after "Show All", whose button now reads "Show Open Questions".
- **SC-002**: Feature 001 adds a test that fails when a question is drawn outside the one shared helper that builds its text.
- **SC-003**: The API issue has a test with two scores finishing at once (one question) and a test with two answers at once (two entries), on the real schema.
