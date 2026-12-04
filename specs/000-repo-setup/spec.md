<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Andexor Network, Inc.
Author: Ed Jenkins <ed@andexor.net>
-->

# Feature Specification: Repository setup

**Feature Branch**: `1-write-prd`

**Created**: 2026-12-04

**Status**: Implemented.

**Input**: Issue #1. Initialize this repo: write its Product Requirements Document (PRD) from the API's, copy the constitution, sync the governing documents, and set the stack to Node.js before the first feature.

This spec is numbered `000` so that the folders `001` and up carry the numbers of the backlog in PRD section 12.

## Requirements

- **FR-001**: `.specify/memory/constitution.md` MUST be identical to the file in `andexor-carmen-api`.
- **FR-002**: The stack is Node.js and npm. The repo holds no Bun, Docker, or RabbitMQ script or instruction; only the constitution, copied unchanged, and this specification name them.
- **FR-003**: `CONTRIBUTING.md`, `SECURITY.md`, `.prettierignore`, `install-cf.sh`, `install-uv.sh`, `install-spec-kit.sh`, `install-plantuml.sh`, `plantuml.sh`, and `.github/CODEOWNERS` are copies of the files in `andexor-carmen-api`.
- **FR-004**: `test-unit.sh` checks the shell syntax and the straight quotes, and fails by itself. The job `Preview and smoke test` runs it. It deploys nothing, because there is no app yet.
- **FR-005**: Feature 001 MUST extend that job with the preview deploy and the smoke test of PRD section 9 before anything is deployed to production (constitution IV).
- **FR-006**: Manual platform steps are in `MANUAL-TASKS.md`.
