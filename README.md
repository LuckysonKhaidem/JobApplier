# Job Applier

An Agent Skill for finding, preparing, and tracking job applications with a real browser. It searches postings, reads them, judges fit, fills forms, drafts answers, and keeps a log. **You review and submit.**

It works with any Agent Skills harness that can run Playwright MCP: Claude Code, Codex, Cursor, GitHub Copilot / VS Code, Gemini CLI, OpenCode, goose, Amp, and others.

## What it does

- **Search** — rank roles against your target titles, location, compensation floor, and dealbreakers.
- **Prepare** — open one posting, fill the form from your saved facts, and stop before submit.
- **Submit** — click the submit control only after you explicitly approve that specific job.
- Tracks every attempt in `references/applications.csv`.

## Requirements

- An agent harness that supports the [Agent Skills](https://agentskills.io/specification) format.
- A Playwright MCP server with browser tools such as navigate, snapshot, fill, select, upload, and screenshot.
- A Chrome window for the agent to drive.

## Install

### One line

```sh
curl -fsSL https://raw.githubusercontent.com/LuckysonKhaidem/JobApplier/main/install.sh | sh
```

This installs to `~/.agents/skills/job-applier` and links it into `~/.claude/skills/job-applier`. Re-running it updates the skill files but never overwrites your local `profile.md`, `answers.md`, `preferences.md`, or `applications.csv`.

### Manual

Download `job-applier.zip` from the Releases page and unzip it into a skills directory:

```sh
unzip -o job-applier.zip -d "$HOME/.agents/skills"
```

For Claude Code:

```sh
mkdir -p "$HOME/.claude/skills"
cp -R "$HOME/.agents/skills/job-applier" "$HOME/.claude/skills/job-applier"
```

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

If your harness already has a native copy, update that copy with `--dest` instead of creating a duplicate, or remove the old copy first.

## First run

Open your agent and ask for the skill by name:

- Codex: `/skills` or `$job-applier`
- OpenCode: `use the job-applier skill`
- Claude Code: `/job-applier` or ask for it by name

On first use it asks for:

1. Target titles, seniority, and exclusions
2. Current metro, target locations, remote policy, and relocation
3. Minimum base and total compensation per level
4. Target companies and exclusions
5. Sponsorship needs
6. Application volume limits and resume routing
7. Dealbreakers
8. Absolute paths to your resume files

It saves the answers to `references/preferences.md` and the resume paths to `references/profile.md`, then creates a blank `references/answers.md`. Setup is local file work only — it never navigates, uploads, or submits.

Profile facts, work history, and screener answers are filled in when a form actually needs them. Nothing is guessed.

## Usage

```text
Find senior infrastructure roles in Seattle or US-remote, posted in the last two weeks.
Prepare my application for this job: https://...
Fill out this form and stop before submit.
Submit the Ramp application I reviewed yesterday.
Show my application log for this month.
```

## Safety

- No submit-class action without explicit approval for that specific job.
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
