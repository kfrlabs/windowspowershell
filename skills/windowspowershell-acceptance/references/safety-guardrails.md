# Safety guardrails — Phases 3-7

The lab server may host business software and configs. These rules are
absolute and override any test instruction.

## Never

- Modify existing PowerShell profiles without backup + inventory +
  explicit approval. Profiles management is destructive by design.
- Delete pre-existing PowerShell modules, or uninstall versions the
  campaign did not install.
- Change existing proxy settings, existing repository registrations,
  or remove pre-existing NuGet providers.
- Change ACLs of business directories; enforce ACLs only inside the
  dedicated temporary module roots.
- Delete files outside the dedicated temporary directories.
- Restart Windows, stop the OpenVox service durably, or change the
  permanent OpenVox configuration.
- Commit or push anything to the GitLab control-repo
  (`.../puppet.git`); it is read-context only.
- Work on `main`; use `test/acceptance-lab-validation` with the
  personal GitHub identity, never the GitLab one.

## Always

- Prefer isolated temp dirs/profiles (`C:\wps-ci`, `C:\wps-int` trees
  created by the `tools/Test-*.ps1` scripts).
- Repository/Gallery tests: dedicated test modules
  (e.g. `WpsRepoTest`), pinned versions, recorded initial state,
  cleanup even on failure (`Uninstall-Module -Only pinned version`,
  drop only the `WpsLocal` registration the test created).
- Prefer offline tests (local file repo) first; run Internet tests
  (`Gallery`, `proxy`) separately and label them online.
- `manage_profiles => true` on existing server profiles: only with
  saved SHA-256 hashes + `PSModulePath`/ACL/module listing + explicit
  approval. Otherwise use temp/isolated profiles.
- Cleanup on failure paths too (try/finally in wrappers, guarded
  deletes as in `Test-RepositoryBackend.ps1` cycle 3).
- Reboot-class or service-impacting doubt: stop and ask.

## Profile rollback proof (issue #108)

Follow `TESTING.md` "Production rollout / profile rollback": pre-flight
hashes, pilot catalogue with `manage_profiles => false` (exit 0, hashes
unchanged), opt-in `true` (2 then 0), rollback to `false` (exit 0,
files preserved as-last-written). `tools/Test-ProfilesUpgrade.ps1`
automates the managed-to-implicit assertion on CI; reuse its pattern
on the lab.
