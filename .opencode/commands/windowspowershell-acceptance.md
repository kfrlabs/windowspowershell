---
description: Campagne complete d'acceptance testing du module windowspowershell sur labo Windows 172.18.122.202
---

Exécute la campagne d'acceptance testing via le skill @windowspowershell-acceptance.

Suis strictement le workflow en 9 phases de `.opencode/skills/windowspowershell-acceptance/SKILL.md` et lis les références associées (`lab-inventory.md`, `safety-guardrails.md`, `execution-runbook.md`, `coverage-matrix.md`, `regression-pr.md`) au moment indiqué par le skill.

Objectif / périmètre demandé :
$ARGUMENTS

Si aucun argument n'est fourni : réalise la Phase 1 (audit du dépôt et des tests existants) puis produis le plan de campagne écrit, sans aucune opération sur 172.18.122.202 avant l'inventaire (Phase 2) et le staging sécurisé (Phase 3).

Règles non-négociables : preuves réelles uniquement (jamais de PASS sans log), double `puppet apply` avec `--detailed-exitcodes` (codes 2 puis 0), vrai `puppet apply` uniquement via tâche planifiée temporaire sous SYSTEM, ne jamais toucher au control-repo GitLab ni à `main`.
