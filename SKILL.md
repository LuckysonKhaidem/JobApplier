---
name: job-applier
description: Use when the user asks to find, filter, assess, or apply to jobs on their behalf — searching job boards, judging fit, filling application forms in the browser, drafting cover letters or screener answers, or tracking applications. Trigger keywords include "apply to jobs", "apply to this role", "fill out this application", "job search", "submit application", "job application".
license: MIT
compatibility: Requires an MCP-capable agent with Playwright browser tools (navigate, snapshot, fill, upload, select). Runs on macOS, Linux, or Windows. Some harnesses namespace MCP tool names.
metadata:
  version: "1.0.1"
  opencode/autoinvoke: "false"
---

# Job Applier

An AI-driven job application assistant. You drive a real Chrome browser through the
Playwright MCP tools. You do the reading, deciding, and typing. The human owns the
submit button.

On first use it asks for the user's job preferences and resume locations, then saves
them locally under `references/`. Those files are per-user; never share a filled copy.

## Load first

Read these before touching a browser:

| File | Why |
| --- | --- |
| `references/profile.md` | The only source of truth for facts about the candidate |
| `references/answers.md` | Approved screener and EEO answers |
| `references/preferences.md` | Targets, comp floor, dealbreakers, limits |
| `references/ats-playbooks.md` | Site-specific flow and pitfalls |
| `references/applications.csv` | Duplicate check and run log |

`profile.md`, `answers.md`, `preferences.md`, and `applications.csv` hold personal
data. They are created and updated locally on this machine. If `preferences.md` or
the resume path is unset, run **First-run setup** before anything else.

If a file needed for the current mode still contains `TODO`, stop and ask the user to
fill it. Never replace a `TODO` with an invented value.

- **Setup** writes `preferences.md` and the resume paths; it needs no browser.
- **Search** needs `preferences.md` only.
- **Prepare** and **Submit** need `profile.md` and `answers.md`, plus a resume path.

## First-run setup

Run this once per user before any search or application. Trigger it when:

- `references/preferences.md` is missing or still contains `SETUP: TODO`
- `references/profile.md` is missing or has no absolute path under "Resume files"
- The user asks to change their preferences or resume files

If both files are already filled, do not re-run setup. Ask only for the gaps.

### Ask

Ask everything in one message, grouped. Do not interrogate one field at a time.

1. **Targets** — primary titles, adjacent titles, specialty, seniority, titles and
   levels to exclude.
2. **Locations** — current metro, target metros, remote policy, relocation.
3. **Compensation** — minimum base and minimum total comp per level; current base
   only if the user volunteers it. "No floor" is a valid answer.
4. **Companies** — target companies or tiers, plus any exclusions.
5. **Sponsorship** — whether they need sponsorship now, later, or never.
6. **Volume and routing** — applications per session, per company per week, which
   resume goes to which role family, cover-letter policy.
7. **Dealbreakers** — industries, on-call, on-site days, anything else.
8. **Resume** — absolute path to the primary resume (Windows:
   `C:\Users\you\Documents\resume.pdf`), optional specialty variants, optional
   cover-letter template.

Offer defaults where sensible (3 applications per session, 1 per company per week).
"Don't know" and "no preference" are valid; record them as written. Never fill a gap
with an invented value.

### Validate

- Expand `~`, `%USERPROFILE%`, and relative paths to absolute paths. Keep the
  platform's native separators; never rewrite a Windows path as `/c/...`.
- Verify each resume path exists and is a readable PDF or DOCX. Use `Test-Path`
  on Windows and `test -f` on macOS/Linux. If not, ask again.
- Store paths only. Do not copy resume files into the skill folder.
- Never ask for passwords, SSNs, government IDs, or demographic data in setup.

### Save locally

- Write the answers to `references/preferences.md` with the section order of
  `references/preferences.template.md`; remove the `SETUP: TODO` marker (or replace
  it with `SETUP: DONE`).
- Write the resume paths to the "Resume files" section of `references/profile.md`.
  If `profile.md` is missing, create it from `references/profile.template.md`.
- If `answers.md` is missing, create it from `references/answers.template.md` and
  leave the TODOs. Prepare asks for them when a form needs them.
- If `applications.csv` is missing, create it with the header row from **Tracking**.
- Keep existing values the user did not change. Setup fills gaps and explicit
  updates only.
- Show a compact summary and the saved file paths. Ask the user to correct anything
  wrong, then continue with the requested mode.

Setup is local file work. It never navigates, uploads, or submits.

## Non-negotiables

1. **No submit-class action without explicit approval for that specific job.**
   Submit-class means anything that transmits data: Submit, Apply, Send, Finish,
   Complete, Withdraw, Accept. Navigating and filling are fine. Transmitting is not.
2. **Never invent a fact.** No guessed dates, degrees, employers, titles, GPA,
   clearance, work authorization, or salary. If a required field is not covered by
   `profile.md` or `answers.md`, stop and ask.
3. **Never enter a password, create an account, or handle MFA.** Ask the user to sign
   in in the Chrome window, then continue.
4. **Never bypass a CAPTCHA or bot check.** Stop and hand over.
5. **One application at a time.** Max 3 submissions per session unless the user
   raises it. Do not batch-submit.
6. **Do not use `browser_run_code_unsafe`.** If the accessibility snapshot cannot
   answer something, ask the user instead.
7. **Never use `browser_type` with `submit: true` in an application form.** Enter can
   activate the default Submit button. Fill with `browser_fill_form` and select options
   with explicit clicks.
8. **LinkedIn and Indeed are search-only.** Do not automate their apply flows.

Why this strict: a wrong sponsorship, salary, or date answer is hard to retract and
follows the candidate. Asking costs one message; guessing can cost the offer.

## Modes

Infer the mode, or ask:

- **Setup** — first run or reconfigure: collect preferences and resume paths. No browser.
- **Search** — find and rank roles. No form work. Output a shortlist.
- **Prepare** — open one role, fill everything, stop before submit.
- **Submit** — only after the user has reviewed a prepared application.

Default to **Prepare**, never Submit. Run **Setup** first if its trigger is met.

## Workflow: Prepare

1. **Load context.** Run **First-run setup** if triggered. Read the five files. Check
   for remaining `TODO`s.
2. **Dedupe.** Normalize the job URL (strip `utm_*`, `gh_src`, tracking params) and
   compare against `applications.csv` on URL, then company + title. If it exists,
   stop and show the prior status.
3. **Open the posting.** `browser_navigate`, then `browser_snapshot`. If it redirects
   to a login wall, ask the user to sign in and wait.
4. **Read before typing.** Identify the ATS from the domain and read its section in
   `references/ats-playbooks.md`. Map every visible field to `profile.md` or
   `answers.md` before filling anything.
5. **Fill top to bottom.** Prefer `browser_fill_form` for simple fields,
   `browser_select_option` for native selects, and click-then-pick for custom
   comboboxes. In dynamic forms, fill one field at a time.
6. **Verify after each section.** Re-snapshot and confirm values held. React forms
   sometimes reset on re-render; fix before moving on.
7. **Upload only listed files.** Use absolute paths from `profile.md` (written during
   setup or explicitly approved later) with `browser_file_upload`. Never upload
   anything not listed there.
8. **Batch unknowns.** Collect every unanswered required field and ask in one message
   with a suggested answer for each.
9. **Stop at review.** Take a screenshot, then report:
   - company / role / URL
   - fields filled and the source for each
   - fields left blank and why
   - questions still needed
   - the exact control that would submit

   Do not click it.

## Workflow: Submit

Only when the user explicitly approves that job:

1. Re-snapshot. If the form changed since approval, stop and re-report.
2. Click the single submit-class control.
3. Wait for the confirmation page or email notice.
4. Capture the confirmation text or number.
5. Append a row to `references/applications.csv`.
6. Report success, or the exact failure.

If the click fails, retry at most once. Duplicate submissions are worse than a missed one.

## Question handling

- Answer from `answers.md` only. For "Why this company?", write 2–3 specific sentences
  from the posting's own language plus `profile.md`. Never claim experience the
  candidate does not have.
- If a required question has no approved answer, ask. Offer a draft and let the user
  approve or edit it.
- Optional EEO/demographic questions: use the stored preference; otherwise decline.
  Never infer demographic facts.
- Free-text "additional information": leave blank unless the user asks for a note.

## Tracking

Append to `references/applications.csv` after every attempt that reaches the form,
including abandoned ones:

`date,company,role,location,url,source,resume,status,confirmation,notes`

Status: `prepared`, `submitted`, `needs-input`, `blocked`, `skipped`, `failed`.

## End of run

Report a compact table: submitted, prepared, needs input, blocked, skipped. Then the
single next action for the user.

## Failure handling

| Situation | Do |
| --- | --- |
| Preferences or resume path unset | Run **First-run setup**; never guess. |
| Resume path missing or unreadable | Ask for a new path; do not substitute a file. |
| MCP tools missing | Stop. Tell the user to check `opencode mcp list`. |
| Login wall / MFA | Ask the user to complete it in the Chrome window. |
| CAPTCHA | Stop and hand over. |
| Account creation required | Ask first; never invent credentials. |
| Form resets or loses data | Re-fill once, then report. |
| Duplicate detected | Stop; show the existing row. |
| Posting closed | Mark `skipped` with reason; move on. |

## Sharing / reuse

When giving this skill to someone else, ship `SKILL.md`, `references/ats-playbooks.md`,
and the `*.template.md` files only. Never ship `profile.md`, `answers.md`,
`preferences.md`, `applications.csv`, or a shortlist — they contain personal data.

The new user's first run creates `preferences.md` and `profile.md` from the templates,
asks for their preferences and resume locations, and saves the answers locally.
