# Repo conventions

Observed in the espresso-software clones (checked 2026-12-24). Re-verify before relying on a detail; repos change. Safety and CI rules: `homelab-ops`. Layout of the repos: workspace `AGENTS.md`.

## homelab-cluster-setup
Existing:
- Root playbooks named for the lifecycle operation: `deploy-nodes`, `deploy-middleware`, `deploy-monitoring`, `patch-cluster`, `upgrade-cluster`, `restart-nodes`, `reset-cluster`. `test-command.yml` is an ad hoc test playbook, not a lifecycle op.
- Named plays with target groups; they set `gather_facts`, `become` and `tags`, then an ordered `roles:` list or inline tasks. No `pre_tasks`.
- `serial: 1` for rolling patch/upgrade/restart; `run_once` for cluster-level work. Descheduler uses `include_role` with a selected-manager condition.
- Tags: component tag plus category tags (`server`/`agent`/`kubernetes`).
- Roles: mostly a single `tasks/main.yml`, optional `vars/`, `templates/`, `files/`, `handlers/`. No `meta/`, no `include_tasks`/`import_tasks` splitting. Only `roles/descheduler` has `defaults/` (role-prefixed vars).
- FQCN used (`ansible.builtin`, `kubernetes.core`, `community.docker`). `command` tasks use `changed_when` or `removes:` guards; no `check_mode` overrides. Handlers for service restart/reboot.
- `tests/`: one pytest test (`test_descheduler.py`) rendering a template and running `helm template`. No `ansible.cfg`, requirements file or lint config.
- Inconsistent: `.yml` vs `.yaml`, task-name casing, `with_items` vs `loop`, typo'd names, lowercase handler names.

New code: `.yml`; sentence-case imperative names; `loop`; every role gets `defaults/` and `meta/argument_specs.yml`; role-prefixed vars; capitalised handler names with `listen:`; keep the playbook-per-lifecycle-op naming and the component + category tags; add a pytest for new templates where practical.

## homelab-ansible
Existing: root playbooks `docker.yml`, `proxy.yml`, `media.yml`, `developer.yml`; `roles/<r>/tasks/main.yml` with `handlers/` and `templates/`; `ansible.cfg` with default callback and `callback_result_format = yaml`; title-case task names; `ansible.builtin` FQCN.
New code: sentence-case task names (existing title case is fine to leave in untouched files; don't mass-rename). Keep the `ansible.cfg` callback settings.

## minecraft / palworld / runner-agents
Existing:
- `roles/deploy` with `tasks/`, `templates/`, `vars/`; `kubernetes.core` tasks that render manifests via `lookup('template', 'x.yml.j2')`.
- minecraft: `deploy.yml.template` plus `create-instance.sh` generate per-modpack playbooks (`gtnh`, `prominence-ii`, `vault-hunters`) via `sed`.
- Anti-patterns: `runner-agents/roles/docker` uses unqualified `apt_key`/`apt_repository`/`apt`; minecraft uses camelCase vars (`envConfigMap`, `rconSecret`); minecraft, `remote-pihole` and `ansible-template` `ansible.cfg` use `stdout_callback = yaml` (removed in core 2.22).

New code: always FQCN; `snake_case` role-prefixed vars (`deploy_env_config_map`); new modpack = run `create-instance.sh`, never hand-copy; use `stdout_callback = default` + `callback_result_format = yaml`; replace `apt_key` with a keyring file plus `signed-by` in `ansible.builtin.apt_repository` when touching that role.

## Shared action `espresso-software/actions/ansible/run-playbook@main`
Inputs: `playbook_path` (required), `inventory_path` (default `inventory/hosts.yml`), `with_vault` (default `true`), `tags`, `debug_level` (`-v`), `hosts` (default `all`, maps to `-l`), `vars` (space-split into repeated `-e`; values with spaces unsupported).
- No check-mode input, so a workflow cannot dry-run.
- Always includes `inventory/hosts.yml` too.
- Workflows omitting `hosts` run on `all`, so the play's own `hosts:` pattern limits the blast radius. Use a specific group in plays.
- Changes to the action affect every consumer (they pin `@main`).

## Data submodules
`inventory/`, `group_vars/`, `host_vars/` are separate repos; change them there first, then bump the pointer. Role variables for a group go in the `group_vars` file named for that group; role `defaults/` hold safe defaults only. Secrets: reference vault variable names only; never inline or print values.
