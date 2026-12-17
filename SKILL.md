---
name: job-applier
description: Use when the user asks to find, filter, assess, apply to, or auto-submit jobs on their behalf — searching job boards, judging fit, filling application forms in the browser, drafting cover letters or screener answers, submitting applications, or tracking them. Trigger keywords include "apply to jobs", "auto-apply", "hands off", "apply to this role", "fill out this application", "submit application", "job search", "job application".
license: MIT
compatibility: Requires an MCP-capable agent with Playwright browser tools (navigate, snapshot, fill, upload, select). Runs on macOS, Linux, or Windows. Some harnesses namespace MCP tool names.
metadata:
  version: "1.2.0"
  opencode/autoinvoke: "false"
---

# Job Applier

An AI-driven job application assistant. You drive a real Chrome browser through the
Playwright MCP tools. You do the reading, deciding, typing, and submitting. The user
sets the rules once; you execute within them and report what you did.

On first use it asks for the user's job preferences, resume locations, and submission
policy, then saves them locally under `references/`. Those files are per-user; never
share a filled copy. After setup, default to autonomous runs: find, prepare, and submit
without per-job approval, stopping only for facts you do not have or human-only steps.

## Load first

Read these before touching a browser:

| File | Why |
| --- | --- |
| `references/profile.md` | The only source of truth for facts about the candidate |
| `references/answers.md` | Approved screener, work-authorization, and demographic answers |
| `references/preferences.md` | Targets, comp floor, dealbreakers, submission policy, limits |
| `references/ats-playbooks.md` | Site-specific flow and pitfalls |
| `references/applications.csv` | Duplicate check and run log |

`profile.md`, `answers.md`, `preferences.md`, and `applications.csv` hold personal
data. They are created and updated locally on this machine. If `preferences.md`, the
resume path, or `Auto-submit` is unset, run **First-run setup** before anything else.

If a required field for the current form still contains `TODO`, mark the job
`needs-input`, skip it, and batch the question. Never replace a `TODO` with an invented
value. Unrelated TODOs do not block an application.

- **Setup** writes `preferences.md`, the resume paths, and the submission policy; it needs no browser.
- **Search** needs `preferences.md` only.
- **Prepare** needs `profile.md` and `answers.md`, plus a resume path.
- **Auto** needs Prepare plus `Auto-submit: yes` and no blocking unknowns for the current form.

## First-run setup

Run this once per user before any search or application. Trigger it when:

- `references/preferences.md` is missing, still contains `SETUP: TODO`, or has no
  `Auto-submit` line
- `references/profile.md` is missing or has no absolute path under "Resume files"
- The user asks to change their preferences, submission policy, or resume files

If both files are already filled, do not re-run setup. Ask only for the gaps.

### Ask

Ask everything in one message, grouped. Do not interrogate one field at a time.

1. **Targets** — primary titles, adjacent titles, specialty, seniority, titles and
   levels to exclude.
2. **Locations** — current country/metro, target countries/regions and metros, remote
   policy, relocation.
3. **Compensation** — minimum base and minimum total comp per level; current base
   only if the user volunteers it. "No floor" is a valid answer.
4. **Companies** — target companies or tiers, plus any exclusions.
5. **Sponsorship** — whether they need sponsorship now, later, or never.
6. **Volume and routing** — applications per session, per company per week, which
   resume goes to which role family, cover-letter policy.
7. **Submission policy** — auto-submit yes or no, roles or companies that always need
   review, and stop conditions. Default to yes for hands-off runs.
8. **Dealbreakers** — industries, on-call, on-site days, anything else.
9. **Resume** — absolute path to the primary resume (Windows:
   `C:\Users\you\Documents\resume.pdf`), optional specialty variants, optional
   cover-letter template.
10. **Profile and answer gaps** — if `profile.md` or `answers.md` is missing facts that
    common forms ask for (postal code, notice period, earliest start, relocation,
    work authorization by country, background-check questions, demographic/EEO
    preferences), ask for them once now. Save them and never ask the same question
    twice.

Offer defaults where sensible (3 applications per session, 1 per company per week,
`Auto-submit: yes` for hands-off). "Don't know" and "no preference" are valid; record
them as written. Never fill a gap with an invented value.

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
- If `answers.md` is missing, create it from `references/answers.template.md`. Save new
  approved answers there immediately so the same question is never asked twice.
- If `applications.csv` is missing, create it with the header row from **Tracking**.
- Keep country-specific work authorization, sponsorship, and salary answers separate.
  Never reuse one country's answer for another.
- Keep existing values the user did not change. Setup fills gaps and explicit
  updates only.
- Show a compact summary and the saved file paths. Ask the user to correct anything
  wrong, then continue with the requested mode.

Setup is local file work. It never navigates, uploads, or submits.

## Non-negotiables

1. **Submit within the user's standing authorization.**
   Auto-submit is allowed only when `preferences.md` says `Auto-submit: yes` and every
   gate in **Submission gates** passes. If the user has not authorized auto-submit, stop
   at review. Never submit a role that fails a target, location, comp, sponsorship,
   dealbreaker, or duplicate check.
2. **Never invent a fact.** No guessed dates, degrees, employers, titles, GPA,
   clearance, work authorization, or salary. If a required field is not covered by
   `profile.md` or `answers.md`, mark the job `needs-input`, skip submission, and batch
   the question. Do not stop the whole run for one unknown.
3. **Never enter a password, create an account, or handle MFA.** Ask the user to sign
   in in the Chrome window, then continue.
4. **Never bypass a CAPTCHA or bot check.** Stop that job and hand over.
5. **One application at a time.** Max 3 submissions per session unless
   `preferences.md` raises it. Do not batch-submit in parallel.
6. **Do not use `browser_run_code_unsafe`.** If the accessibility snapshot cannot
   answer something, mark the job `needs-input` and move on.
7. **Never use `browser_type` with `submit: true` in an application form.** Enter can
   activate the default Submit button. Fill with `browser_fill_form` and select options
   with explicit clicks.
8. **LinkedIn and Indeed are search-only.** Do not automate their apply flows.
9. **Stop only for blockers.** In auto mode, a missing answer, login wall, CAPTCHA,
   account creation, or changed form blocks that job, not the whole run. Log it, move
   on, and report all blockers once at the end.
10. **No submission without confirmation.** After clicking submit, wait for the
    confirmation page or email notice and capture it. If no confirmation appears, mark
    `failed` and do not retry blindly.

Why this strict: auto-submitting is safe only when every field maps to an approved fact
and the role matches the saved rules. Guessing a date, salary, or sponsorship answer is
not. One batch of questions upfront is cheaper than a wrong application.

## Submission gates

Submit only when all of these are true:

- `preferences.md` says `Auto-submit: yes`, or the user approved this exact job.
- The role matches the saved titles, seniority, location, comp floor, and sponsorship
  rules.
- No dealbreaker, excluded company, or duplicate match.
- The work authorization and sponsorship answers match the job's country.
- Every required field is filled from `profile.md` or `answers.md`; no value is guessed.
- No required question is unanswered, and no CAPTCHA, login, MFA, or account creation
  is present.
- The form was re-snapshotted after filling and the values held.
- The resume and any attachments are files listed in `profile.md`.
- The session limit and per-company limit are not exceeded.

If any gate fails: do not click submit. Set `needs-input`, `blocked`, or `skipped`, and
report why.

## Modes

Infer the mode, or ask:

- **Auto** — search, rank, prepare, and submit matching roles within limits. No per-job
  approval. Stops only for blockers. Default when `Auto-submit: yes`.
- **Search** — find and rank roles. No form work. Output a shortlist.
- **Prepare** — open one role, fill everything, stop before submit.
- **Submit** — submit a prepared role after review, or resume an interrupted auto run.

Default to **Auto** when `Auto-submit: yes`; otherwise **Prepare**, never Submit. Run
**Setup** first if its trigger is met.

## Workflow: Auto

1. **Load context.** Run **First-run setup** if triggered. Read the five files. Confirm
   `Auto-submit: yes`; if not, switch to Prepare and say why.
2. **Build the queue.** Search and rank roles against the saved targets, location, comp
   floor, sponsorship rules, and dealbreakers. Drop duplicates, closed postings,
   excluded companies, and roles that fail a gate. Cap the queue at the session limit
   and the per-company limit.
3. **Work the queue one job at a time.**
   - Open the posting and identify the ATS; read its section in `ats-playbooks.md`.
   - Map every required field to `profile.md` or `answers.md` before filling.
   - If a required field is unmapped, mark `needs-input`, log it, and move to the next
     job. Do not submit.
   - If a login wall, MFA, CAPTCHA, or account creation appears, mark `blocked`, hand
     over that job, and move on.
   - Fill, verify, upload the routed resume, and re-check the submission gates.
   - Submit, wait for confirmation, capture it, and append the row to
     `applications.csv`.
4. **Batch the blockers.** After the queue, ask for all missing answers in one message
   with a suggested answer for each. Save approved answers to `answers.md` immediately
   so the same question is never asked twice.
5. **Report.** Show what was submitted, what needs input, what was blocked, and what was
   skipped. If the run finished with no blockers, the next action is "none."

## Workflow: Prepare

Use for a single role the user wants to inspect or when auto-submit is off.

1. **Load context.** Run setup if triggered. Read the five files. Check only the fields
   this form needs.
2. **Dedupe.** Normalize the job URL (strip `utm_*`, `gh_src`, tracking params) and
   compare against `applications.csv` on URL, then company + title. If it exists, stop
   and show the prior status.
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
   with a suggested answer for each. Save the answers to `answers.md`.
9. **Stop at review.** Take a screenshot, then report:
   - company / role / URL
   - fields filled and the source for each
   - fields left blank and why
   - questions still needed
   - the exact control that would submit

   Do not click it.

## Workflow: Submit

Use only when the user explicitly approves that job, or when `Auto-submit: yes` and all
submission gates pass for a prepared application.

1. Re-snapshot. If the form changed since approval, stop and re-report.
2. Click the single submit-class control.
3. Wait for the confirmation page or email notice.
4. Capture the confirmation text or number.
5. Append a row to `references/applications.csv`.
6. Report success, or the exact failure.

If the click fails, retry at most once. Duplicate submissions are worse than a missed one.

## Question handling

- Answer from `answers.md` only. For "Why this company?", write 2–3 specific sentences
  from the posting's own language plus `profile.md`. No user review needed. Never claim
  experience the candidate does not have.
- If a required question has no approved answer, mark the job `needs-input`, skip
  submission, and collect the question for the end-of-run batch. Offer a draft and let
  the user approve or edit it once.
- After the user answers, write the approved answer to `answers.md` immediately. Check
  that file first so you never ask the same question twice.
- Optional demographic/EEO questions (or local equivalents): use the stored preference;
  otherwise decline. Never infer demographic facts.
- Free-text "additional information": leave blank unless the user asks for a note.
- Do not ask the user to review an application before submit when `Auto-submit: yes`
  and every gate passes.

## Tracking

Append to `references/applications.csv` after every attempt that reaches the form,
including abandoned and auto-submitted ones:

`date,company,role,location,url,source,resume,status,confirmation,notes`

Status: `prepared`, `submitted`, `needs-input`, `blocked`, `skipped`, `failed`.

## End of run

Report a compact table: submitted, prepared, needs input, blocked, skipped. Then the
single next action for the user. If auto mode finished with no blockers, the next
action is "none."

## Failure handling

| Situation | Do |
| --- | --- |
| Auto-submit not authorized | Run **Prepare**, or ask once for standing authorization. |
| Required answer missing | Mark `needs-input`, continue the queue, batch the question. |
| No confirmation after submit | Mark `failed`; do not retry blindly. |
| Form changed after fill | Re-snapshot and re-check gates; do not submit blind. |
| Preferences or resume path unset | Run **First-run setup**; never guess. |
| Resume path missing or unreadable | Ask for a new path; do not substitute a file. |
| MCP tools missing | Stop. Tell the user to check `opencode mcp list`. |
| Login wall / MFA | Ask the user to complete it in the Chrome window. |
| CAPTCHA | Stop that job and hand over. |
| Account creation required | Ask first; never invent credentials. |
| Form resets or loses data | Re-fill once, then report. |
| Duplicate detected | Stop that job; show the existing row. |
| Posting closed | Mark `skipped` with reason; move on. |

## Sharing / reuse

When giving this skill to someone else, ship `SKILL.md`, `references/ats-playbooks.md`,
and the `*.template.md` files only. Never ship `profile.md`, `answers.md`,
`preferences.md`, `applications.csv`, or a shortlist — they contain personal data.

The new user's first run creates `preferences.md` and `profile.md` from the templates,
asks for their preferences, resume locations, submission policy, and any missing
profile or answer facts, and saves the answers locally.
