# Regression, CI, and PR — Phases 6, 8, 9

## Regression discipline

Per anomaly: origin -> reproduction -> module-vs-environment verdict ->
minimal fix -> targeted non-regression test -> targeted run -> full
suite. Follow Puppet conventions and project standards; do not widen
the API. Stability policy (public params, types, documented vars,
public Exec titles, managed paths/structures, versioning): any
incompatible change is flagged and documented, never silent.

## CI review

Read `.github/workflows/ci.yml` fully before proposing changes.
Per-PR gate today: lint, spec, powershell (render+lint+Pester), 
powershell_windows (5.1 + pwsh parse/lint/runtime/Pester), 
integration_windows, integration_repository_windows, module_build,
aggregated in `tests`. Scheduled-only (informational, never gate):
`integration_gallery_windows`, `integration_upgrade_windows`,
`integration_repository_brackets_windows`.

Rules: no duplicate jobs, no needless deps, no lab credentials in
public workflows. Lab-only runs stay manual/scheduled and out of the
release gate (`verify_ci` requires green `Test suite` on the tagged
commit).

## Docs per fix

- `TESTING.md` manual matrix + dated runs + run URLs.
- `README.md` Limitations when behavior is confirmed host-specific
  (e.g. 5.1 BOM-less ANSI decode, bracketed repository refusal).
- `CHANGELOG.md` entry, `REFERENCE.md` regenerated
  (`strings:generate:reference`), `.pmtignore`/`.pdkignore` parity
  when payload changes.

## Git + PR

- Remote: `https://github.com/kfrlabs/windowspowershell`.
  `git remote -v`, `git status`, `git log --oneline -5` first.
- Branch from updated `main`: `test/acceptance-lab-validation`.
  Never work on `main`.
- Identity: personal GitHub (`kfrlabs` / `franck.sallet@gmail.com`).
  Never use the GitLab professional identity; never push to the
  GitLab control-repo.
- Verify with `git config user.name / user.email` (local repo scope
  if needed).

PR body template:

```markdown
## Audit
<existing tests mapped, gaps found>

## Lab
<Windows + OpenVox/Puppet + PS 5.1/7 versions, inventory date>

## Results
<coverage matrix summary: PASS / FAIL / BLOCKED / NOT TESTED>

## Changes
<fixes + non-regression tests added>

## Blocked / limits
<what could not run and why>
```

Create the PR with `gh`, request review, never auto-merge.
