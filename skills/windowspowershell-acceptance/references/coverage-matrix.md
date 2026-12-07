# Coverage matrix — Phases 5 + 7

One row per scenario per campaign. Statuses: `PASS`, `FAIL`,
`BLOCKED`, `NOT TESTED`. Never mark unexecuted as passed.

## How to fill

Copy this table into the campaign report / PR body and fill `Result`,
`Duration`, `Logs`, `Anomalies`. Durations are wall-clock per
double-apply cycle.

| Scenario | Puppet resource | Windows | Agent | PowerShell | Type | Result | Duration | Logs | Anomalies |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| class compiles + defaults | `class windowspowershell` | 2025 | OpenVox 8 | 5.1 | rspec/integration | | | | |
| non-Windows behavior | `class windowspowershell` | n/a | Puppet 8 | n/a | rspec | | | | |
| module_root / ACL / path_length_policy | `class windowspowershell` | 2025 | OpenVox 8 | 5.1 | integration | | | | |
| proxy + proxy_credential | `class windowspowershell` | 2025 | OpenVox 8 | 5.1 | proxy/offline | | | | |
| in-house module lifecycle (create/version/psd1/GUID/source/multi/purge/regenerate/witness/errors/long paths) | `windowspowershell::module` | 2025 | OpenVox 8 | 5.1 | integration | | | | |
| script lifecycle (content/source/subfolders/names/non-ASCII/BOM/unblock/absent/parent notify) | `windowspowershell::script` | 2025 | OpenVox 8 | 5.1 | integration | | | | |
| repository backend local (install/pin/absent/purge/interrupted/SYSTEM) | `windowspowershell::external_module` | 2025 | OpenVox 8 | 5.1 | repository offline | | | | |
| repository backend Gallery (pinned PSScriptAnalyzer) | `windowspowershell::external_module` | 2025 | OpenVox 8 | 5.1 | gallery online | | | | |
| source backend (copy/versions/manifest/cleanup/absent/multi) | `windowspowershell::external_module` | 2025 | OpenVox 8 | 5.1 | integration | | | | |
| profiles 5.1 64-bit + SysWOW64 (+ PS7 if present) | profiles/`concat` | 2025 | OpenVox 8 | 5.1/7 | integration | | | | |
| manage_profiles false / pre-existing | profiles | 2025 | OpenVox 8 | 5.1 | integration | | | | |
| facts powershell7 / long_paths_enabled + pluginsync | facts | 2025 | OpenVox 8 | 5.1 | facts | | | | |
| runtime replay 5.1 + pwsh shared subset | rendered scripts | 2025 | n/a | 5.1 + 7 | runtime | | | | |
| parse + PSScriptAnalyzer | rendered scripts | 2025 | n/a | 5.1 + 7 | lint | | | | |
| version-compare Pester | `_version_compare` partial | 2025 | n/a | 5.1 + 7 | unit | | | | |
| upgrade previous tag -> current | full catalogue | 2025 | OpenVox 8 | 5.1 | upgrade online-adjacent | | | | |
| voluntary changes (script/version/manifest/remove/present->absent) | mixed | 2025 | OpenVox 8 | 5.1 | idempotence | | | | |

## Class checklist (detail)

`module_root`, `manage_profiles`, `manage_pwsh_profile`,
`import_in_profile`, `proxy`, `proxy_credential`,
`manage_module_root_acl`, `path_length_policy`, Windows support,
non-Windows no-op.

## Idempotence checklist (every integration row)

- [ ] Apply 1 exit 2 (when changes needed), state verified on disk.
- [ ] Apply 2 same catalogue exit 0, zero resources changed.
- [ ] Manifest/GUID stable, `Import-Module` round-trip green.
- [ ] Voluntary-change run changes only the expected resources.
