# Job Applier

An Agent Skill for finding, preparing, submitting, and tracking job applications with a real browser. It searches postings, reads them, judges fit, fills forms, drafts answers, submits within your rules, and keeps a log. **You set the rules once; it applies for you.**

It works with any Agent Skills harness that can run Playwright MCP: Claude Code, Codex, Cursor, GitHub Copilot / VS Code, Gemini CLI, OpenCode, goose, Amp, and others.

## What it does

- **Auto** — search, rank, fill, and submit matching roles within your limits. No per-job approval.
- **Search** — rank roles against your target titles, location, compensation floor, and dealbreakers.
- **Prepare** — open one posting, fill the form from your saved facts, and stop before submit when you want a review.
- **Submit** — submit a prepared role, or let Auto handle it.
- Tracks every attempt in `references/applications.csv`.

## Requirements

- An agent harness that supports the [Agent Skills](https://agentskills.io/specification) format.
- A Playwright MCP server with browser tools such as navigate, snapshot, fill, select, upload, and screenshot.
- A Chrome window for the agent to drive.
- Node.js 18+ if you use the `npx` Playwright MCP command.
- PowerShell 5.1+ for the Windows installer (included with Windows 10/11).

## Install

### macOS / Linux

```sh
curl -fsSL https://raw.githubusercontent.com/LuckysonKhaidem/JobApplier/main/install.sh | sh
```

Installs to `~/.agents/skills/job-applier` and links it into `~/.claude/skills/job-applier`. Re-running it updates the skill files but never overwrites your local `profile.md`, `answers.md`, `preferences.md`, or `applications.csv`.

### Windows

Open PowerShell 5.1 or later and run:

```powershell
irm https://raw.githubusercontent.com/LuckysonKhaidem/JobApplier/main/install.ps1 | iex
```

Installs to `%USERPROFILE%\.agents\skills\job-applier` and copies it to `%USERPROFILE%\.claude\skills\job-applier`. To skip the Claude copy, download the script first:

```powershell
irm https://raw.githubusercontent.com/LuckysonKhaidem/JobApplier/main/install.ps1 -OutFile install.ps1
.\install.ps1 -NoClaude
```

The installer preserves your local `profile.md`, `answers.md`, `preferences.md`, and `applications.csv` when updating.

### Manual

Download `job-applier.zip` from the Releases page and unzip it into a skills directory:

```sh
unzip -o job-applier.zip -d "$HOME/.agents/skills"
```

On Windows, right-click the zip, choose **Extract All**, and move the `job-applier` folder into `%USERPROFILE%\.agents\skills\`.

For Claude Code:

```sh
mkdir -p "$HOME/.claude/skills"
cp -R "$HOME/.agents/skills/job-applier" "$HOME/.claude/skills/job-applier"
```

On Windows, copy the folder to `%USERPROFILE%\.claude\skills\job-applier`.

### Skill locations

| Harness | Personal | Project |
| --- | --- | --- |
| Claude Code | `~/.claude/skills/` | `.claude/skills/` |
| Codex | `~/.agents/skills/` | `.agents/skills/` |
| Cursor | `~/.cursor/skills/` or `~/.agents/skills/` | `.cursor/skills/` or `.agents/skills/` |
| Copilot / VS Code | `~/.copilot/skills/` or `~/.agents/skills/` | `.github/skills/` or `.agents/skills/` |
| Gemini CLI | `~/.gemini/skills/` or `~/.agents/skills/` | `.gemini/skills/` or `.agents/skills/` |
| OpenCode | `~/.config/opencode/skills/` or `~/.agents/skills/` | `.opencode/skills/` or `.agents/skills/` |
| goose / Amp | `~/.agents/skills/` | `.agents/skills/` |

`~/.agents/skills/` is the closest thing to a universal location. Some harnesses ask you to trust or enable a skill the first time it is used.

On Windows, `~` means `%USERPROFILE%` and `/` means `\`. For example, `~/.agents/skills/` is `%USERPROFILE%\.agents\skills\`.

If your harness already has a native copy, update that copy with `--dest` instead of creating a duplicate, or remove the old copy first.

## First run

Open your agent and ask for the skill by name:

- Codex: `/skills` or `$job-applier`
- OpenCode: `use the job-applier skill`
- Claude Code: `/job-applier` or ask for it by name

On first use it asks for:

1. Target titles, seniority, and exclusions
2. Current country/metro, target countries/regions, remote policy, and relocation
3. Minimum base and total compensation per level, in your chosen currency
4. Target companies and exclusions
5. Sponsorship needs by country
6. Application volume limits and resume routing
7. Submission policy: auto-submit yes/no, review exceptions, and stop conditions
8. Dealbreakers
9. Absolute paths to your resume files (on Windows, for example `C:\Users\you\Documents\resume.pdf`)
10. Any missing profile or screener answers that common forms require, including
    country-specific work authorization

It saves the answers to `references/preferences.md`, the resume paths to `references/profile.md`, and approved screener answers to `references/answers.md`. Setup is local file work only — it never navigates, uploads, or submits.

After setup, Auto mode is hands-off. It asks only for facts it does not already have, and it saves the answer so the same question is never asked twice. If a form needs an answer it does not have, that job is marked `needs-input` and the question is batched with the others at the end of the run.

## Autonomy

Auto mode is on when `references/preferences.md` says `Auto-submit: yes`.

The skill is not US-only. Set target countries or regions, a comparison currency, and
country-specific work authorization in `preferences.md`, `profile.md`, and `answers.md`.
It will not reuse a US work-authorization answer for a role in another country.

It will:

- search and rank roles against your titles, seniority, location, compensation floor,
  sponsorship rules, and dealbreakers
- skip duplicate applications, closed postings, and excluded companies
- fill and submit roles where every required field maps to `profile.md` or `answers.md`
- stop that job, not the run, when it needs a fact you have not saved
- batch all missing questions at the end and save your answers for next time
- log the confirmation and report exactly what it submitted

It will not guess a fact, bypass a CAPTCHA, create an account, or handle MFA. It keeps
LinkedIn and Indeed search-only.

## Usage

```text
Auto-apply to the top 3 roles that match my preferences today.
Run hands-off and tell me what you submitted.
Find senior infrastructure roles in my target cities or remote, posted in the last two weeks.
Prepare this job and stop before submit: https://...
Show my application log for this month.
```

## Safety

- Submits only within your standing authorization and saved rules.
- Stops a job when a required field is missing, a gate fails, or the form changes.
- No invented dates, titles, degrees, work authorization, salary, or demographic facts.
- No passwords, account creation, MFA, or CAPTCHA bypass. You handle those in the Chrome window.
- One application at a time; three submissions per session by default.
- LinkedIn and Indeed are search-only.

## Privacy

This repository ships **templates only**. It does not contain a real profile, resume path, answers, or application history.

Your local copies of `references/profile.md`, `references/answers.md`, `references/preferences.md`, `references/applications.csv`, and shortlists are ignored by Git. Do not commit or share them. The skill stores absolute resume paths; it does not copy resume files.

## Playwright MCP

Configure Playwright MCP in your harness before using the skill. A typical MCP entry looks like:

```json
{
  "mcpServers": {
    "playwright": {
      "command": "npx",
      "args": ["@playwright/mcp@latest"]
    }
  }
}
```

The exact config shape varies by harness. Tool names may appear with a prefix, such as `mcp__playwright__browser_navigate`.

## Development

Test the installer from a local checkout without touching your real skill directories:

```sh
./install.sh --local . --dest /tmp/job-applier-test --no-claude
```

On Windows:

```powershell
.\install.ps1 -LocalPath . -Destination "$env:TEMP\job-applier-test" -NoClaude
```

Build the release zip:

```sh
./scripts/build-release.sh
```

The archive is written to `dist/job-applier.zip` and extracts as `job-applier/`.

Publish the repository and release (after `gh auth login`):

```sh
./scripts/publish.sh
```

## License

MIT. See [LICENSE](LICENSE).
