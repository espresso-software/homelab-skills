# Best practices (condensed)

Docs base: https://docs.ansible.com/projects/ansible/latest/ (`B`). Lint rules: https://docs.ansible.com/projects/lint/rules/<rule>/ (`L`).

## Style
- Use FQCN (`ansible.builtin.*`). L: `fqcn`.
- Name every play, task, block and handler; imperative, sentence case. L: `name`, `name[casing]`, `name[play]`.
- Explicit `state:`. L: `args`, `risky-file-permissions`.
- Booleans `true`/`false` (L: `yaml[truthy]`); modes as quoted strings, e.g. `'0644'` (L: `risky-octal`); multiline text with `|` or `>`.
- Jinja spacing `{{ var | filter }}` (L: `jinja[spacing]`); no `{{ }}` inside `when`, `changed_when`, `failed_when`, `until` (L: `no-jinja-when`, `jinja[invalid]`).
- yamllint line length 160.
- B: tips_tricks/ansible_tips_tricks.html

## Modules and idempotence
- Prefer modules over `command`/`shell` (L: `command-instead-of-module`, `command-instead-of-shell`).
- When needed, always set `changed_when`/`failed_when` (L: `no-changed-when`).
- Read-only checks: `check_mode: false`. Tasks that can't run in check mode: `when: not ansible_check_mode`. Secret-writing tasks: `diff: false`.
- Preflight validation with `ansible.builtin.assert` (`fail_msg`, `quiet: true`).
- `block`/`rescue`/`always` for risky sequences. B: playbook_guide/playbooks_blocks.html
- B: playbook_guide/playbooks_checkmode.html

## Roles
- Layout: `tasks/ handlers/ templates/ files/ vars/ defaults/ meta/`. B: playbook_guide/playbooks_reuse_roles.html
- `meta/argument_specs.yml` validates inputs.
- Variable names `lower_snake_case`, role-prefixed `<role>_*` (L: `var-naming[no-role-prefix]`, `var-naming[pattern]`). `defaults/` for overridable values, `vars/` for constants.

## Reuse and loops
- Choose one of `import_*` (static: tags and `--list-tasks` work) or `include_*` (dynamic: loops, inventory-dependent). Tags don't inherit through `include_*` unless `apply:` is used. B: playbook_guide/playbooks_reuse.html
- `loop` over `with_*`; pass package lists directly to the module; `loop_control.label` to keep output short. B: playbook_guide/playbooks_loops.html

## Handlers
- Unique names; `listen:` topics; notify only on change; `meta: flush_handlers` when ordering matters. L: `no-handler`. B: playbook_guide/playbooks_handlers.html

## Files, secrets, privilege
- Templates `*.j2` with explicit `owner`/`group`/`mode`; `validate:` for critical configs; `backup: true` where useful. L: `risky-file-permissions`.
- `no_log: true` on secret-handling tasks, including loops (L: `no-log-password`); vault indirection `var: "{{ vault_var }}"`. B: vault_guide/index.html
- `become` at task/block level, only where needed. B: playbook_guide/playbooks_privilege_escalation.html

## Rolling operations
- `serial` plus `max_fail_percentage` or `any_errors_fatal`. B: playbook_guide/playbooks_strategies.html

## Tooling
- ansible-lint profile: `production` for new code, `basic` for legacy. https://docs.ansible.com/projects/lint/profiles/
- Molecule is optional.

Validation ladder and safety limits: see the `homelab-ops` skill and `SKILL.md`.

Verified 2026-12-24: all doc URLs above return HTTP 200; the rule pages (incl. `jinja[spacing]`, `jinja[invalid]`, `yaml[truthy]`, `yaml[octal-values]`) and profiles page mention the names used here.
