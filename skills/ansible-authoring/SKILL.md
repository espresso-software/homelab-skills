---
name: ansible-authoring
description: Rules, layout conventions and skeletons for writing, editing or reviewing Ansible playbooks, roles, templates and handlers in the espresso-software repos (homelab-cluster-setup, homelab-ansible, minecraft, palworld, runner-agents, ansible-template). Use before authoring or reviewing any Ansible code there. Pair with homelab-ops for safety rules.
---

# Ansible authoring

Safety, `--limit`, destructive-op denials, CI-is-deploy and secrets handling live in the `homelab-ops` skill; load it first and don't duplicate it here. Existing conventions per repo: `references/repo-conventions.md`. Condensed best practices with sources: `references/best-practices.md`. Copy-paste skeletons: `references/templates.md`.

## Rules (new code)
1. **FQCN always** (`ansible.builtin.*`, `kubernetes.core.*`, `community.docker.*`). Never bare `apt`, `copy`, `apt_key`.
2. **Name everything** (play, task, block, handler): imperative, sentence case. Set `state:` explicitly.
3. **Modules over `command`/`shell`.** If you must use them, set `changed_when` (and `failed_when` if needed). Read-only probes get `check_mode: false`.
4. **Booleans** `true`/`false`; file modes quoted strings (`'0644'`); Jinja spacing `{{ var | filter }}`; no `{{ }}` inside `when`/`changed_when`/`failed_when`/`until`.
5. **Variables:** `lower_snake_case`, role-prefixed (`<role>_*`). Overridable values in `defaults/main.yml` (safe values only), constants in `vars/`. Site values go in the `group_vars` file named for the group (separate submodule repo; change it first).
6. **Secrets:** reference vault variable names only (`foo: "{{ vault_foo }}"`), never inline values. `no_log: true` on tasks handling them (including loops); `diff: false` on tasks writing them.
7. **Plays scope tightly:** `hosts:` names a specific group, never `all`. The shared action defaults `hosts` to `all`, so the play's own pattern is the real blast-radius limit. Rolling ops: `serial: 1`; cluster-level work: `run_once: true`.
8. **Templates** are `*.j2` with explicit `owner`/`group`/`mode`; use `validate:` for critical configs.
9. **Handlers:** unique names, `listen:` topics, notified only on change; `meta: flush_handlers` when ordering matters.
10. **Don't mix** `import_*` and `include_*` in one role without reason; tags don't inherit through `include_*` unless `apply:` is used.
11. `loop` (with `loop_control.label`), not `with_*`. Pass package lists directly, not per-item loops.
12. `become` at task/block level only where needed (existing playbooks set it per play; keep that if the whole play needs it).
13. Minecraft modpack playbooks: use `create-instance.sh`; don't hand-copy `deploy.yml.template`.
14. `ansible.cfg` (if added): `stdout_callback = default` plus `callback_result_format = yaml`. `stdout_callback = yaml` was removed in core 2.22.

## Workflow
1. **Decide the repo.** Node/k3s lifecycle -> `homelab-cluster-setup`; host/docker/media/proxy/desktop -> `homelab-ansible`; one service -> its own repo (`minecraft`, `palworld`); runner images -> `runner-agents`. Variables/inventory -> data submodule repos first (see workspace `AGENTS.md`).
2. **Pick the layout** from `references/repo-conventions.md` (existing style vs. target for new code).
3. **Write** from `references/templates.md`.
4. **Validate** (stop at the highest possible step; flags and limits per `homelab-ops`):
   ```sh
   ansible-playbook -i inventory/hosts.yml <pb>.yml --syntax-check --vault-password-file ~/vault
   ansible-playbook -i inventory/hosts.yml <pb>.yml --list-hosts --list-tasks --limit <group> --vault-password-file ~/vault
   ansible-playbook -i inventory/hosts.yml <pb>.yml --check --diff --limit test-k3s --vault-password-file ~/vault  # only if test VMs are up
   ansible-lint <path>      # if installed; production profile for new code, basic for legacy
   ```
   Also check LSP diagnostics; in `homelab-cluster-setup` run `tests/` with pytest/unittest (see `homelab-ops`). Never read `~/vault`; never run against hardware without an explicit `--limit` naming exactly one cluster or host.
5. **Say what ran** and what couldn't (no VMs, no lint, no vault access).
6. Before any push/PR in a playbook repo, read `on:`/`paths:` in `.github/workflows/` and name the workflows that will run (`homelab-ops` rule 5).

## New-role checklist
- [ ] `roles/<name>/tasks/main.yml` with named, FQCN tasks
- [ ] `defaults/main.yml` with `<name>_*` vars (safe defaults only)
- [ ] `meta/argument_specs.yml` describing every input
- [ ] `meta/main.yml` (author, license, platforms) if the repo will lint it
- [ ] `handlers/main.yml` with unique names + `listen:`; tasks `notify` them
- [ ] `templates/*.j2` with owner/group/mode (+ `validate:`)
- [ ] Preflight `ansible.builtin.assert` for required vars
- [ ] Secrets only via vault var names, `no_log: true`
- [ ] Tags: component tag plus category tag (as the repo does)
- [ ] Registered in the playbook with a narrow `hosts:`
- [ ] Values added to the right `group_vars` file in its own repo first
- [ ] Validation ladder run and reported

## Review checklist
- [ ] FQCN everywhere; names present; `state:` explicit
- [ ] Every `command`/`shell` has `changed_when`; check-mode behaviour considered
- [ ] No inline secrets; `no_log`/`diff: false` where needed
- [ ] `hosts:` is not `all`; `serial`/`run_once` suit the operation
- [ ] Handlers fire only on change; restarts/reboots are idempotent
- [ ] Modes quoted; booleans true/false; no `{{ }}` in conditionals
- [ ] Vars role-prefixed; no camelCase; defaults not holding site data
- [ ] Which workflows a push/PR triggers is stated
- [ ] Checks run vs. not run is stated
