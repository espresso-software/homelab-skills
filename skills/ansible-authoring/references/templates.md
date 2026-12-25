# Skeletons

Replace `<...>`. Secrets: vault variable names only. Review against `SKILL.md` rules.

## Playbook
```yaml
---
- name: Deploy <component> to <group>
  hosts: <specific_group>      # never `all`
  gather_facts: true
  become: true
  tags: [<component>, kubernetes]
  roles:
    - role: <component>
```
Rolling variant: add `serial: 1`, `max_fail_percentage: 0`. Cluster-level tasks: `run_once: true`.

## Role layout
```
roles/<name>/
  tasks/main.yml
  defaults/main.yml
  handlers/main.yml
  meta/main.yml
  meta/argument_specs.yml
  templates/<name>.conf.j2
```

### tasks/main.yml
```yaml
---
- name: Install <name> packages
  ansible.builtin.apt:
    name: "{{ <name>_packages }}"
    state: present
    update_cache: true

- name: Render <name> configuration
  ansible.builtin.template:
    src: <name>.conf.j2
    dest: /etc/<name>/<name>.conf
    owner: root
    group: root
    mode: '0644'
    validate: <name> --check %s    # drop if the tool has no validator
  notify: Restart <name>

- name: Enable and start <name>
  ansible.builtin.service:
    name: <name>
    state: started
    enabled: true
```

### defaults/main.yml
```yaml
---
<name>_packages:
  - <name>
<name>_port: 8080
```

### meta/main.yml
```yaml
---
galaxy_info:
  author: espresso-software
  description: <one line>
  license: MIT
  min_ansible_version: "2.15"
  platforms:
    - name: Debian
      versions: [all]
dependencies: []
```

### meta/argument_specs.yml
```yaml
---
argument_specs:
  main:
    short_description: <one line>
    options:
      <name>_packages:
        type: list
        elements: str
        default: ["<name>"]
        description: Packages to install.
      <name>_port:
        type: int
        default: 8080
        description: Listen port.
      <name>_api_token:
        type: str
        required: true
        no_log: true
        description: Token, supplied via a vault variable in group_vars.
```

### templates/<name>.conf.j2
```jinja
# Managed by Ansible; do not edit.
port = {{ <name>_port }}
```

## Handler pattern
```yaml
---
- name: Restart <name>
  ansible.builtin.service:
    name: <name>
    state: restarted
  listen: restart <name> service
```
Notify with the handler name or the `listen` topic. Use `- ansible.builtin.meta: flush_handlers` after the config task if later tasks need the restarted service.

## Check-mode-safe command task
```yaml
- name: Read current <thing> version
  ansible.builtin.command: <tool> --version
  register: <name>_version
  changed_when: false
  check_mode: false          # read-only, so it runs under --check

- name: Apply <thing> change
  ansible.builtin.command: <tool> apply
  when: <name>_version.stdout is version('<x.y>', '<')
  changed_when: true
  # skipped under --check automatically; add `when: not ansible_check_mode` to guard
  # dependent tasks that read this task's result
```
Use `args: creates:`/`removes:` for idempotence when there is a marker file.

## Preflight assert
```yaml
- name: Validate required inputs
  ansible.builtin.assert:
    that:
      - <name>_port | int > 0
      - <name>_api_token is defined
      - <name>_api_token | length > 0
    fail_msg: "<name>_port and <name>_api_token must be set (token via vault variable in group_vars)"
    quiet: true
```
Do not add `no_log: true` here: it would hide `fail_msg`. Assert only `is defined` and `length > 0` on tokens, never their values.

## kubernetes.core.k8s with template lookup
```yaml
- name: Apply <name> manifest
  kubernetes.core.k8s:
    state: present
    definition: "{{ lookup('ansible.builtin.template', '<name>.yml.j2') | from_yaml_all | list }}"
    namespace: "{{ <name>_namespace }}"
  run_once: true
  no_log: "{{ <name>_no_log | default(true) }}"   # manifests may embed secrets
```
Existing repos use `lookup('template', 'x.yml.j2')`; new code uses the FQCN lookup. `from_yaml_all | list` is needed for multi-document templates; for a single document, drop it. The `| list` form is untested. Alternative: `kubernetes.core.k8s` has a native `template:` parameter (mutually exclusive with `src`/`resource_definition`) that renders the file itself. Unverified: not run against a cluster; check with `--check --diff --limit test-k3s` (note `k8s_info` still hits the live API in check mode).
