#!/bin/bash

# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Andexor Network, Inc.
# Author: Ed Jenkins <ed@andexor.net>

# Copied from andexor-net-website. Installs the Higgsfield CLI and its skills.

set -Eeuo pipefail
trap 'echo "install-higgsfield.sh failed at line ${LINENO}: ${BASH_COMMAND}" >&2' ERR

npm install @higgsfield/cli
npx skills add higgsfield-ai/skills
npm install skills
