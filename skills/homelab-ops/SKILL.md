---
name: homelab-ops
description: Operating rules, topology and blast-radius matrix for the espresso-software homelab (k3s clusters game/test/ansible/proxy, Proxmox node bastion, Ansible repos, Pi-hole DNS, GitHub self-hosted runners, Minecraft/Palworld). Use before reading, changing, deploying, or troubleshooting anything in the homelab or its Ansible repos.
---

# Homelab operations

Read `references/topology.md` for hosts, clusters and networks. Read `references/risk-matrix.md` before running or suggesting any playbook, workflow, or Proxmox action.

## Ground rules
1. **Sources of truth:** for hosts and IPs, `homelab-hosts/hosts.yml` and `homelab-group-vars/*.yml` win. `network.md` describes intent and is known to drift. Use Proxmox only for live VM state; query it, don't assume.
2. **Order:** test-k3s first, then game-k3s. VMs 2311/2312 exist and were running when checked in Proxmox on 2026-12-24; check Proxmox before relying on any test VM's state or role. If test is down, say so; don't silently fall back to game.
3. **Always limit:** use `--limit <one group>`. Plays on `hosts: k3s_managers` with `run_once` change only the first matching cluster when unlimited. `reset-cluster.yml` and `test-command.yml` hit **every** cluster when unlimited.
4. **Destructive operations:** denied on prod (`game-k3s`, `ansible-k3s`, `proxy-k3s`, deny-list proxies, `visor-bastion`); allowed with approval on `test-k3s` only. If a prod target is requested, don't try to get around the denial: explain the impact and give the exact command for the user to run. Other changes outside the read-only and safe rows of the risk matrix still need confirmation that names the cluster.
5. **CI is deploy:** in `homelab-cluster-setup`, `runner-agents` and `homelab-ansible`, pushing a branch or opening a PR runs playbooks on real hosts. Before a push, list the workflows it will trigger: check `on:` and the `paths:` filters in `.github/workflows/`.
6. **Secrets:** inline `!vault` values in group_vars, host inventory and role `vars/`. Never print, decrypt or move them. Treat `.vault_password` and `.secret/` as secret, and note that no `.gitignore` covers them.
7. **Access path:** workstation-originated SSH and Ansible runs, as well as `kubectl`, must reach homelab VMs via `cloud-desk` (VM 100 on `visor-bastion`, also inventory host `developer`) using SSH ProxyJump (`devops@10.32.206.206`); direct workstation-to-VM SSH is unavailable. `cloud-desk` is a single point of access with no HA: stopping or rebooting it or `visor-bastion` cuts off this path.

## Validation ladder (stop at the highest step that is possible)
```sh
git submodule update --init           # inventory/, group_vars/, host_vars/
ansible-inventory -i inventory/hosts.yml --graph
ansible-playbook -i inventory/hosts.yml <pb>.yml --syntax-check
ansible-playbook -i inventory/hosts.yml <pb>.yml --list-hosts --list-tasks --limit test-k3s [--tags <t>]
ansible-playbook -i inventory/hosts.yml <pb>.yml --check --diff --limit test-k3s --tags <t> --ask-vault-pass   # needs user and running test VMs
```
- LSP (`ansible-language-server`) gives diagnostics on YAML edits, but it doesn't replace the steps above and doesn't expand templates against real inventory.
- Pair it with `ansible-lint` if installed; neither `ansible` nor `ansible-lint` is on the workstation today, so say what you couldn't run.
- In check mode, `command` and `shell` tasks are skipped and `k8s_info` still reads the live API.
- `ansible-lint` and `yamllint` aren't configured, so their defaults are noisy. Report only the findings that apply to the change.
- `homelab-cluster-setup/tests`: `DESCHEDULER_CHART=<tgz> python3 -m unittest discover -s tests`.

## Known traps (check before you rely on them)
- `actions/ansible/run-playbook`:
  - defaults `hosts` to `all`
  - splits `vars` on spaces
  - has no check-mode input
  - leaves `.vault_password` behind if the playbook fails
- `roles/k3s-upgrade` delegates to `groups['k3s_managers'][0]`, the global group, which can drain through the wrong cluster.
- `k3s-patching` and `k3s-restart` build manager names with `pl` only for `game`, so they break on `proxy`.
- The `patch-cluster` game job never runs: its cron condition doesn't match.
- Pi-hole: edit the **primary** only. orbital-sync overwrites the secondary every 5 minutes.
- Proxmox storage `data` is about 87% full (LVM, not thin; checked 2026-12-24). Check it before creating disks, snapshots, clones or backups there.
- VMs 2311/2312 exist and were running when checked in Proxmox on 2026-12-24. Check their tags, config, and live state before relying on them.
- Full list: `references/FINDINGS.md`.
