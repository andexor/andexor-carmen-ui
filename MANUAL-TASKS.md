<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Andexor Network, Inc.
Author: Ed Jenkins <ed@andexor.net>
-->

# Manual tasks

Setup steps that a person must do. Mark a step `[x]` with the date when it is finished.

## To do

### GitHub: the Font Awesome token

Needed before the pull request of feature 001 can pass. The token is the one in the `.npmrc` of `andexor-net-website` (after `_authToken=`). `gh` asks for the value, so it stays out of the shell history.

- [x] (2026-12-05) `gh secret set FONTAWESOME_PACKAGE_TOKEN --repo andexor/andexor-carmen-ui`
- [x] (2026-12-05) `gh secret set FONTAWESOME_PACKAGE_TOKEN --repo andexor/andexor-carmen-ui --app dependabot`

### Cloudflare: this repo's API token

- [ ] In the dashboard (Manage account, Account API tokens), check the token that is in this repo's `CLOUDFLARE_API_TOKEN` secret. The static site needs Workers Scripts Edit, and Workers Routes Edit on the `andexor.net` zone, and nothing else. The `cf` login on this machine is not allowed to list tokens, so this was not checked by script.

### This machine

- [ ] Copy `.env.example` to `.env` and fill in the Client ID and Client Secret of the Access service token `andexor-carmen-api` (the same two lines as in `../andexor-carmen-api/.env`).
- [ ] Run `/reload-plugins` in Claude Code, so the Cloudflare plugin is loaded afresh.
- [ ] Optional: the plugin `cloudflare` is installed twice, from `claude-plugins-official` and from `cloudflare`. Remove one: `claude plugin uninstall cloudflare@claude-plugins-official`.

### Cloudflare: a read-only billing token

For reading what Cloudflare itself charges (Workers AI, D1, Queues). It does not cover the Claude or TypeSafe bills, and the app does not use it.

- [ ] In the dashboard: Manage account, Account API tokens, Create Token, Create Custom Token. Name `carmen-billing-read`. One permission: Account, Billing, Read. Account resources: this account only. Set an end date.
- [ ] Add the token to `.env` of this repo as `CLOUDFLARE_BILLING_TOKEN`. Do not name it `CLOUDFLARE_API_TOKEN`, and do not paste it into a chat.

### Later

- [ ] In `andexor-carmen-api/MANUAL-TASKS.md`, mark "copy the constitution into `andexor-carmen-ui`" as done (a change in that repo).
- [ ] Before launch: rotate the Cloudflare secrets that are in `.env`, here and in the API repo.
- [ ] 2027-08-25: renew the Font Awesome Pro subscription before this date.
- [ ] 2027-11-17: the Access service token `andexor-carmen-api` expires. Renew it in Cloudflare; the secrets stay the same.

## API keys

The UI holds no API key. The Claude and TypeSafe keys are in Cloudflare Secrets Store and bound to the API only.

| Name | Where | State |
| --- | --- | --- |
| `CLOUDFLARE_API_TOKEN` | GitHub secrets, Actions and Dependabot | Present (checked 2026-12-04) |
| `CLOUDFLARE_ACCOUNT_ID` | GitHub secrets, Actions and Dependabot | Present (checked 2026-12-04) |
| `ACCESS_CLIENT_ID`, `ACCESS_CLIENT_SECRET` | GitHub secrets, Actions and Dependabot; `.env` locally | In GitHub (checked 2026-12-04); `.env` to do |
| `FONTAWESOME_PACKAGE_TOKEN` | GitHub secrets, Actions and Dependabot; `.npmrc` locally | Present in both; `.npmrc` present (checked 2026-12-05) |

## Done

- [x] (2026-12-04) This machine: `.npmrc` for the Font Awesome registry is in the root of this repo.
- [x] (2026-12-04) Domain Name System (DNS): proxied `AAAA carmen` and `AAAA carmen-preview` exist.
- [x] (2026-12-04) Cloudflare Access applications `carmen` and `carmen-preview` exist.
- [x] (2026-12-04) GitHub: the ruleset `andexor-default-ruleset` is active and requires the check `Preview and smoke test`; secret scanning, push protection, Dependabot security updates, and private vulnerability reporting are on.
- [x] (2026-12-04) This machine: Cloudflare plugin for Claude Code, `cf` installed with npm, and `cf` signed in.

Nothing to do for the UI: D1, R2, Queues, Workers AI, Secrets Store, and email belong to the API. The Workers `andexor-carmen-ui` and `andexor-carmen-ui-preview` and their routes are created by the first deploy (feature 001). Keep Workers Builds disconnected for both.
