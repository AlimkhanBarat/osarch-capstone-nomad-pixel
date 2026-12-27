# osarch-capstone-nomad-pixel

Capstone project for the Operating System Architecture course.

## Team 
**Team name:** Nomad Pixel

| Member | Role |
|---|---|
| Barat Alimkhan | Linux node: Ubuntu server, Samba file share, bash scripts |
| Niyazbek Damir | Windows node: Windows workstation, PowerShell scripts |
| Shakenov Tamerlan | Documentation: architecture, decisions, runbooks, evidence |


## Client: Variant 8, Nomad Pixel Games

- **Contact:** Dina A., producer
- **Staff:** 12 people (5 programmers, 4 artists, 2 testers, 1 producer)
- **Problem today:** huge art files are copied between PCs by hand, and disks fill up every week.
- **Request:** "We need one place for our big files, and the PCs must stop filling up with junk."
- **Special requirement:** a file server for large assets on the Linux node, and a nightly clean-up of build caches and temporary files, with a report.

## Our solution (planned)

- **Linux node (Ubuntu):** Samba file server that shares one folder for all project assets.
- **Windows node:** employee workstation that opens the shared folder as a network drive.
- **Nightly job:** a scheduled script deletes build caches and temporary files and writes a report.

## Repository structure

| Folder | Content |
|---|---|
| [docs/](docs/) | Architecture, decisions log, hardware standard |
| [scripts/bash/](scripts/bash/) | Scripts for the Linux node |
| [scripts/powershell/](scripts/powershell/) | Scripts for the Windows node |
| [runbooks/](runbooks/) | Step-by-step fixes for the three most likely failures |
| [evidence/](evidence/) | Screenshots, logs and the deployment walkthrough |

## Milestones

| Milestone | Date | Status |
|---|---|---|
| 1: structure, architecture, decisions, ping | 13 Dec 2026 | Done |
| 2: onboarding, inventory, hardware standard | 27 Dec 2026 | Done |
| 3: scheduled job, runbooks, walkthrough | 10 Jan 2027 | Not started |

## AI use
We use an AI assistant (Claude) to explain concepts and to draft documents. Every team member checks and understands the result which goes into the repository. The full declaration will be added in Milestone 3.

| File | Tool | Used for |
|---|---|---|
| `scripts/powershell/New-Employee.ps1` | Claude Code | Draft of the script, first tests |
| `scripts/powershell/Get-Inventory.ps1` | Claude Code | Draft of the script, first tests |
| `scripts/powershell/README.md` | Claude Code | Draft of the text |
| `scripts/bash/new-npg-user.sh` | Claude | Draft of the script, explanation of the code |
| `scripts/bash/README.md` | Claude | Draft of the text |
| `docs/architecture.md`, `docs/decisions.md` | Claude | Draft of the text |
| `docs/hardware-standard.md`, decisions 5-7 | Claude | Price search, draft of the text |
| `BUILD-LOG.md` | Claude | Draft from the commit history |
