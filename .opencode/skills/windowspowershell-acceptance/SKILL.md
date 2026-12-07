---
name: windowspowershell-acceptance
description: Campagne complete d'acceptance testing du module Puppet windowspowershell sur un vrai serveur Windows (labo 172.18.122.202). A utiliser chaque fois que l'utilisateur mentionne acceptance testing, validation labo, campagne de tests Windows, double puppet apply, idempotence, runtime PowerShell 5.1/7, backend repository/gallery/proxy, profils PowerShell, facts powershell7/long_paths_enabled, regression ou PR test/acceptance-lab-validation, meme sans nommer explicitement ce skill.
---

# Windowspowershell Acceptance Testing

Skill reutilisable pour valider le module `kfrlabs-windowspowershell`
(depot `https://github.com/kfrlabs/windowspowershell`) sur un vrai
serveur Windows avant toute PR.

Source de verite du repo : `TESTING.md`, `README.md`, `REFERENCE.md`,
`CHANGELOG.md`, `metadata.json`, `.fixtures.yml`,
`.github/workflows/ci.yml`, `spec/`, `tools/`.
Ne jamais reinventer ce qui existe et fonctionne : auditer d'abord,
completer ensuite.

## Principes non-negociables

1. **Preuves reelles uniquement.** Ne jamais annoncer PASS sans log,
   code de retour et fichier temoin. Un test non execute = `NOT TESTED`,
   jamais `PASS`.
2. **Plan avant labo.** Phase 1 (audit) produit toujours un plan de
   campagne ecrit. Aucune operation sur `172.18.122.202` avant
   inventaire (Phase 2) et staging securise (Phase 3).
3. **Securite labo d'abord.** Voir `references/safety-guardrails.md`.
   En cas de doute : stop, sauvegarde, autorisation explicite.
4. **Idempotence = double apply.** Chaque scenario d'integration :
   apply 1 -> exit `2` si changements, apply 2 meme catalogue ->
   exit `0`, zero ressource changee. Toujours `--detailed-exitcodes`.
5. **SSH ne porte pas stdin.** Le provider Puppet PowerShell utilise
   stdin. Tout vrai `puppet apply` passe par une tache planifiee
   temporaire sous SYSTEM. Voir `references/execution-runbook.md`.
6. **Ne jamais toucher** le control-repo GitLab, ses configs
   permanentes, ni `main` (branche dediee
   `test/acceptance-lab-validation`, identite GitHub `kfrlabs`).

## Workflow en 9 phases

Executer dans l'ordre. Chaque phase produit son livrable avant de
passer a la suivante.

### Phase 1 — Audit du depot et des tests existants

Lire integralement : `TESTING.md`, `README.md`, `REFERENCE.md`,
`CHANGELOG.md`, `metadata.json`, `.fixtures.yml`, `ci.yml`,
`spec/` (classes, defines, hosts, unit, integration), `tools/`.

Cartographier ces niveaux (cf. `TESTING.md`) :

- rspec-puppet, PowerShell rendu (parse + PSScriptAnalyzer),
  version-compare (Pester), runtime smoke 5.1 + 7 (`Test-WindowsRuntime`),
  double-apply (`Test-PuppetApply`), backend repository
  (`Test-RepositoryBackend`), Gallery (`Test-GalleryBackend`),
  upgrade (`Test-Upgrade`), proxy (`Test-ProxyBackend`),
  profils (`Test-ProfilesUpgrade`), encodage UTF-8/BOM (canari
  `CafeTools`/`Get-CafeTest` dans `site.pp`).

Livrable : tableau existant / planifie / documente-only, + liste
precise des lacunes. Ne pas recreer un test fonctionnel.

### Phase 2 — Inventaire du serveur Windows

Cible : SSH `adminlocalecritel@172.18.122.202`, agent OpenVox installe,
deja integre a l'environnement Puppet du control-repo
`git@gitlab.ecritel.net:clients/software-and-images-and-management-limited/puppet.git`.

Collecter (lecture seule, voir `references/lab-inventory.md`) :
version Windows Server, agent Puppet/OpenVox, PowerShell 5.1 + 7,
compte du service agent, droits SYSTEM, environnement Puppet actif,
dependances (`stdlib`, `concat`, `powershell`), etat initial
(profils, `PSModulePath`, ACL module root, repositories, NuGet).

Livrable : fiche d'inventaire horodatee. Bloquer toute suite si
l'agent a une execution concurrente (verrou) en cours.

### Phase 3 — Staging temporaire et securise

- Depot courant = source de reference. Stager comme en CI :
  `C:\wps-int\modules\windowspowershell` + deps Forge pinees
  (memes versions que `.fixtures.yml`) + fixture `wps_integration`.
- Environnement de test independant du control-repo existant.
- Profils : utiliser des repertoires/profils temporaires isoles.
  `manage_profiles => true` sur des profils existants = interdit
  sans sauvegarde + inventaire + autorisation explicite.
- Modules repository/Gallery : modules dedies, versions pinees,
  nettoyage meme en cas d'echec. Privilegier offline (repo local
  `WpsLocal`) ; isoler les tests Internet.

Voir `references/execution-runbook.md` et
`references/safety-guardrails.md`.

### Phase 4 — Executer les tests existants sur le labo

Ordre recommande (adapter chemins/parametres sans changer le
comportement fonctionnel des scripts `tools/`) :

1. `Test-RenderedPowerShell.ps1` sous `powershell.exe` puis `pwsh.exe`.
2. `Test-WindowsRuntime.ps1` (`-RenderedPath ...\runtime`), puis
   `-Shell pwsh` (subset partage).
3. `Test-PuppetApply.ps1 -Site spec/integration/site.pp`
   (double apply, via tache SYSTEM).
4. `Test-ProfilesUpgrade.ps1` (managed puis implicit).
5. `Test-RepositoryBackend.ps1` (offline d'abord).
6. Seulement apres : `Test-GalleryBackend.ps1`,
   `Test-ProxyBackend.ps1`, `Test-Upgrade.ps1` (separes, documentes
   comme online / planifies).

Chaque run : codes 2 puis 0, logs conserves, duree mesuree.

### Phase 5 — Identifier lacunes et anomalies

Couvrir les 4 ressources + profils + facts (matrice dans
`references/coverage-matrix.md`) :

- **class** `windowspowershell` : compilation, defauts, support
  Windows vs non-Windows, `module_root`, profils
  (`manage_profiles`, `manage_pwsh_profile`, `import_in_profile`),
  `proxy`/`proxy_credential`, `manage_module_root_acl`,
  `path_length_policy`.
- **`windowspowershell::module`** : interne, version, `.psd1`,
  auteur/entreprise, GUID, `source`, versions multiples, purge,
  regeneration, temoin `.manifest-params`, erreurs de generation,
  chemins longs, idempotence.
- **`windowspowershell::script`** : `content`/`source`,
  sous-dossiers, noms de fonctions, noms invalides/dupliques,
  non-ASCII, UTF-8/BOM, Unblock-File, `ensure => absent`,
  dependance parent, idempotence.
- **`windowspowershell::external_module`** : backend `repository`
  (repo local, PSGallery, version pinee, present/absent, purge,
  bootstrap NuGet, installs interrompues, SYSTEM, proxy/credentials)
  et backend `source` (copie, manifest, nettoyage, absent,
  multi-versions) — separes.
- **Profils machine-wide** : 5.1 64-bit, 5.1 32-bit/SysWOW64,
  7 si present. Ordre `concat`, imports internes/externes,
  `import_in_profile`, ajout/retrait, `manage_profiles => false`,
  profils preexistants.
- **Facts** : `powershell7`, `long_paths_enabled` (valeurs, types,
  chemins standard, absence de PS7, non-standard, erreurs registre),
  pluginsync et disponibilite catalogue.

Pour chaque anomalie : origine, reproduction, defaut module vs
environnement.

### Phase 6 — Corrections + non-regression

1. Corriger le code minimal, conventions Puppet/standards projet.
2. Ne pas modifier l'API publique sans necessite ; toute rupture =
   identifiee + documentee (stability policy : params, types,
   variables, titres Exec publics, chemins/structures, versionnement).
3. Ajouter le test de non-regression cible.
4. Lancer le test cible, puis la suite complete.
5. Re-verifier l'idempotence (double apply).

### Phase 7 — Validation complete

Rejouer la campagne entiere, remplir la matrice
(`references/coverage-matrix.md`) : scenario, ressource, Windows,
OpenVox/Puppet, PowerShell, type, resultat
(`PASS`/`FAIL`/`BLOCKED`/`NOT TESTED`), duree, logs, anomalies.
Tester aussi les changements volontaires (script, version, manifest,
suppression, present->absent) : seul le necessaire change.

### Phase 8 — Documentation et rapport

Mettre a jour : `TESTING.md` (matrice manuelle), `README.md`
(limits si decouverte), `CHANGELOG.md`, `REFERENCE.md`
(`strings:generate:reference`). Rapport de campagne : versions
testees, resultats, bloques, limites restantes.

### Phase 9 — Pull Request GitHub

Voir `references/regression-pr.md` : branche
`test/acceptance-lab-validation` depuis un `main` a jour, remote
verifie, identite GitHub personnelle (jamais GitLab), zero commit
vers le control-repo GitLab. PR descriptive (audit, lacunes, tests,
corrections, resultats labo, bloques, limites). Ne jamais merger
soi-meme.

## Ressources embarquees

| Fichier | Quand le lire |
| --- | --- |
| `references/lab-inventory.md` | Phase 2, pre-flight de chaque run |
| `references/safety-guardrails.md` | Phases 3-7, avant tout acte destructif |
| `references/execution-runbook.md` | Phases 3-4, staging + tache SYSTEM |
| `references/coverage-matrix.md` | Phases 5 + 7, matrice de validation |
| `references/regression-pr.md` | Phases 6, 8, 9 |
| `scripts/Invoke-LabInventory.ps1` | Inventaire labo (sortie texte/JSON) |
| `scripts/New-LabScheduledApply.ps1` | Wrapper tache SYSTEM pour `puppet apply` |

## Compatibilite

- Labo : Windows Server (2022/2025 verifies en CI), Puppet/OpenVox 8,
  PowerShell 5.1 (+ 7 si installe), SSH `adminlocalecritel@172.18.122.202`.
- Ne requiert aucun credential dans le skill ; les tests Gallery/proxy
  restants en ligne restent separes des jobs publics.
