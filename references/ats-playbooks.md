# ATS Playbooks

Identify the ATS from the domain before filling. Flows change; these are the stable
shapes and the usual traps.

## Greenhouse

`boards.greenhouse.io/<company>` or `job-boards.greenhouse.io/<company>`

- Single page. "Apply" reveals the form or scrolls to it.
- Typical fields: first/last name, email, phone, resume, LinkedIn, custom questions,
  "How did you hear about us?".
- **Trap:** the resume parser writes into fields after upload. Upload first, then
  verify every parsed field against `profile.md`, then fill the rest.
- Custom questions can be native selects, multi-selects, or long text. Read the whole
  form before answering so conditional fields do not surprise you.
- Submit button: "Submit Application".

## Lever

`jobs.lever.co/<company>/<id>`

- "Apply for this job" opens a single-page form.
- Typical fields: name, email, phone, current company, resume, LinkedIn,
  "Additional information", custom questions.
- **Trap:** resume parsing can overwrite manually typed fields. Re-verify after upload.
- Submit button: "Submit application".

## Ashby

`jobs.ashbyhq.com/<company>/<id>`

- Single page, often with an "Autofill from resume" control.
- **Trap:** autofill is frequently wrong on dates, titles, and location. Never trust
  it. Verify every field it writes.
- Conditional questions appear as you answer; re-snapshot after each branch.
- Submit button: "Submit Application".

## Workday

`<company>.wd1.myworkdayjobs.com/...` (also wd2, wd3, wd5)

- Requires an account and email verification. **Stop and ask the user** to create the
  account and verify the email; never invent credentials.
- Multi-step: My Information → My Experience → Application Questions →
  Voluntary Disclosures → Review → Submit.
- **Traps:** session timeouts, duplicate accounts on retry, autofill overwriting
  entries, dates requiring MM/YYYY, work history added one job at a time.
- Expect this to be the slowest flow. One job per session is reasonable.
- Submit button: "Submit" on the final Review page. Never click it without approval.

## LinkedIn

Search and collect only.

- Do not automate Easy Apply or any application flow. It violates their terms and
  triggers bot detection.
- Allowed: search, read postings, extract company / title / location / URL, and hand
  off. Prefer the company's own careers link when the posting has one.
- The user applies manually.

## Indeed

Search and collect only.

- Same limits as LinkedIn.
- Many postings redirect to the employer's ATS. Prefer the direct ATS URL and use the
  matching playbook above.

## Unknown ATS

- Read the full form with `browser_snapshot` before typing.
- Identify required fields and their exact validation rules.
- Fill only what `profile.md` and `answers.md` cover; batch the rest as questions.
- Locate the submit control, describe it, and stop.
