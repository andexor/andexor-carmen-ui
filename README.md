# Andexor Carmen UI

The front-end web app for Andexor Carmen, the Customer Relationship Management (CRM) system for Andexor Network. Next.js static export on Cloudflare Workers, served at `carmen.andexor.net`, behind Cloudflare Access.

| Repo | Role |
| --- | --- |
| `andexor-carmen-api` | Back-end services, the data model, and the governing documents |
| `andexor-carmen-ui` | Front-end web app (this repo) |

- Requirements: [`PRD.md`](PRD.md), which refines Part I of `PRD.md` in `andexor-carmen-api`. It is frozen. Later decisions are in [`specs/`](specs/).
- Conventions: [`CLAUDE.md`](CLAUDE.md).
- Constitution: `.specify/memory/constitution.md`, copied unchanged from `andexor-carmen-api`.
- Machine setup: [`setup.md`](setup.md). Manual platform steps: [`MANUAL-TASKS.md`](MANUAL-TASKS.md).

Work follows Spec Kit. The feature backlog is section 12 of the PRD. No app code exists yet; feature 001 creates it.

Check the repo with `./test-unit.sh`.
