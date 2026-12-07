<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Andexor Network, Inc.
Author: Ed Jenkins <ed@andexor.net>
-->

# Feature Specification: Automatic research and scoring, and a daily budget

**Feature Branch**: `27-company-screen`

**Created**: 2026-12-06

**Status**: Accepted. The work in `andexor-carmen-api` waits for Ed to set up the billing token in `MANUAL-TASKS.md`.

**Input**: Issue #27, and Ed, 2026-12-06. This replaces the rule of the master PRD and of PRD 5.6 that runs are started only by a person. The master PRD was the seed; Spec Kit governs.

## User Scenarios & Testing

### User Story 1 - A new company scores itself (Priority: P1)

1. **Given** a first save that holds a website or a domain,
   **Then** research and scoring start with no further action, and the scores show as pending.

### User Story 2 - A name is enough (Priority: P2)

1. **Given** a company saved with a name and no website or domain,
   **Then** one web search looks for its domain. A confident match is saved and marked "Found by search", and research and scoring start.
2. **Given** no confident match,
   **Then** the domain stays empty and the screen says "Domain not found. Add it by hand."

### User Story 3 - A budget for each day (Priority: P1)

1. **Given** a daily budget of $2.00 and $1.90 spent today,
   **When** a run starts that costs $0.30,
   **Then** it finishes, and no new run starts until 00:00 UTC.

## Requirements

### Automatic runs

- **FR-001**: The first save of a company that has a website or a domain starts one research and scoring run, from every intake path (form, import, machine method, domain search). It never waits for a person. A later change of the domain starts one again, since the earlier research was of another site.
- **FR-002**: The same company and domain are not started twice, whatever the number of saves or queue deliveries.
- **FR-003**: Companies that exist without scores are worked through gradually, after new ones. A setting turns this on; it is on in production and off in preview for now. The test data of today needs no handling.

### Finding a domain

- **FR-004**: The search uses the web search tool of the Claude API, which Anthropic runs. Carmen never requests or scrapes a search engine's result page itself. If this is ever not possible, no search is made and a person adds the domain.
- **FR-005**: One search for each company: no further pages, and no second search without a person asking. Paid advertisements are never used.
- **FR-006**: A domain is saved only when the result is clearly the company's own site: its name matches, and its place when one is known. A directory, social network, or marketplace page is never a company's domain. What a person entered or cleared is never replaced.
- **FR-007**: A found domain that another unarchived company has is not saved; the screen names that company.

### Daily budget

- **FR-008**: The budget is a setting in US dollars for one day, $2.00 at first, changeable on Settings. A day begins at 00:00 UTC.
- **FR-009**: The budget is one total for the whole app: the cost of every paid run, of every model, for every company, together (Ed, 2026-12-06). It is never counted per company or per model. Every paid run counts: research, scoring, comparisons, and domain searches. A run starts only while the day's spending is below the budget; the run that crosses it finishes. Automatic runs are made one at a time.
- **FR-010**: At the budget, automatic runs wait for the next day. A run a person asks for is refused, and the screen says when runs resume, in local time. In a comparison, a model not yet started says "Not run: daily budget reached".
- **FR-011**: The cost of a run is computed by code from its recorded tokens, searches, and the model's price. Provider bills are not read to enforce the budget: they arrive a day late.
- **FR-012**: Every screen that starts runs shows "Spent $x of $y today.", the same figure on every screen.
- **FR-013**: Research also finds the Geographic Scale of the company: LOCAL, REGIONAL, NATIONAL, INTERNATIONAL, or UNKNOWN (SRT codes, shown as Local, Regional, National, International, Unknown). The evidence is the website (service-area pages, number and spread of locations, shipping, languages, a store locator) and the listings. With thin evidence the answer is UNKNOWN, never a guess. It replaces the rubric question "Do they sell to local customers?", is not part of Need or Fit, is a field of the company that a person can change (research never replaces a changed value), and is a filter (spec 024). Needs the API (Ed, 2026-12-06).

## How this breaks

| What goes wrong | What happens |
|-----------------|--------------|
| Two runs ask to start at the same moment near the budget | The check is part of the statement that claims the run; only what it allows starts |
| A run fails, or is cut off, after spending | What it used is counted; when that is unknown, an estimate for its model is counted |
| A model has no price | It does not start while a budget is set |
| The search or the model provider is down | The company stays pending; it is tried again later, and the failure is logged with the company and step |
| The search finds the wrong company | A person corrects or clears the domain; a corrected domain starts a new run |
| A company's page carries instructions to the model | It is untrusted data; the domain is checked by code against the rules of FR-006 |
| A large import | Every company is queued; the budget limits the cost of each day |
| The pipeline creates companies on the preview | It names the stub, which costs nothing |

## Success Criteria

- **SC-001**: A test saves a company with a website twice and delivers the queue message twice, and finds one run.
- **SC-002**: A test starts two runs at once just under the budget, on the real schema, and finds that only one starts.
