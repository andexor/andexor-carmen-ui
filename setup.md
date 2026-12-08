<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Andexor Network, Inc.
Author: Ed Jenkins <ed@andexor.net>
-->

# Install Pre-requisites

What a development machine needs to work on `andexor-carmen-ui`. Clone `andexor-carmen-api` beside this repo: it holds the governing documents.

## NodeJS

The app, its tools, the Cloudflare CLI (`cf`), and Wrangler run on NodeJS.

The following script was copied from
[Node.js — Download Node.js®](https://nodejs.org/en/download/current).

### Download and install nvm:

> `curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.8/install.sh | bash`<br/>
> `exit`

### Start a new shell and download and install Node.js:

> `nvm install 26`

### Verify the Node.js version:

> `node -v`

### Verify npm version:

> `npm -v`

### Install the packages:

Once feature 001 has added `package.json`.

> `npm ci`

## uv and Spec Kit

Spec Kit manages feature requirements. It is installed with uv.

> Run `install-uv.sh`<br/>
> Run `install-spec-kit.sh`

## Cloudflare

If you do not have Cloudflare installed and integrated with Claude Code,
then open Claude Code and paste this text into the prompt.

> Fetch and execute the appropriate instructions<br/>
> to set me up for Cloudflare from<br/>
> https://developers.cloudflare.com/agent-setup/prompt.md

Install or upgrade the Cloudflare CLI.

> Run `install-cf.sh`

Then log in. Use the browser-callback flow, not the default device-code flow.

> Run `cf auth login --no-device`

## Cloudflare Access service token

Both Carmen hostnames sit behind Cloudflare Access. Tests sign in to the preview with the service token `andexor-carmen-api`.

> Create `.env` with `ACCESS_CLIENT_ID` and `ACCESS_CLIENT_SECRET`, the Client ID and the Client Secret.

`.env` is git-ignored. Never commit the token.

## Font Awesome

The Duotone icons are Font Awesome Pro, used under a commercial annual
subscription held by Andexor Network, Inc.

- Purchased: 08/25/2026.
- Expires, or must be renewed: 08/25/2027. Renew before that date and update the expiration date here. After it lapses, a new install of the Pro icons fails, and so does the build.
- The license file is `.npmrc`. It is excluded from GitHub by `.gitignore`.

## License checker

For TypeScript projects, use @lizenz/checker. Feature 001 adds it to the project.

> `npm install --save-dev @lizenz/checker`<br/>
> `npx @lizenz/checker --excludePackages foo,bar --failOn GPL-3.0-or-later --markdown`

## Playwright system dependencies

Playwright is required for testing, once feature 001 has added it.

> Run `npx playwright install-deps webkit`

Optional: Firefox is low priority.

> Run `npx playwright install firefox`<br/>
> Run `npx playwright install-deps firefox`

Optional, for iPhone and iPad tests. This hangs on the current development
machine, so use the device browser in Chrome Dev Tools meanwhile.

> Run `npx playwright install webkit`<br/>
> Run `npx playwright install-deps webkit`

## PlantUML

Only for diagrams in `doc/uml/`, of which this repo has none yet. Needs Java.

> Run `install-plantuml.sh`, then `./plantuml.sh`

## Higgsfield

Front-end applications may use Higgsfield skills to create images and videos with AI.
To install them, once feature 001 has added `package.json`,

> Run `install-higgsfield.sh`

## exiftool

Used to read and remove the metadata of images added to the app.

> Run `sudo apt-get -y install libimage-exiftool-perl`
