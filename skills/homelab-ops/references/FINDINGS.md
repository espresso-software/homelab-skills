# Defects and drift found while building the steering pack

These are candidates for issues in `espresso-software`. Items marked ✔ were re-verified by hand; the rest come from subagent reads of the code. Severity is a judgement call.

| # | Sev | Repo / file | Problem |
|---|---|---|---|
| 1 | High | `homelab-cluster-setup/reset-cluster.yml` ✔ | `hosts: k3s` with no guard or prompt. Without a limit it wipes k3s and Longhorn on every cluster. Add an `assert` for `ansible_limit`, or a `vars_prompt`. |
| 2 | High | `.github/workflows/deploy-full.yml` | Runs reset plus a full redeploy of test-k3s on every PR to `main`. |
| 3 | High | `actions/ansible/run-playbook/action.yml` ✔ | `hosts` defaults to `all`. The vault cleanup runs only `if: steps.vault.conclusion == 'success'`, not `always()`, so a failed playbook leaves `.vault_password` on the self-hosted runner. Inputs are interpolated straight into shell (injection risk). `vars` is split on spaces. |
| 4 | High | `homelab-cluster-setup/roles/k3s-upgrade/tasks/main.yml:24,36,43` ✔ | Delegates to the global `groups['k3s_managers'][0]`, which drains and uncordons through the wrong cluster. Also installs k3s on workers without agent mode, and drains with `--timeout=0`. |
| 5 | Med | `.github/workflows/patch-cluster.yml` ✔ | The game job's condition is `schedule == '0 12 * * 1'`, but the only cron is `0 12 * * *`, so it never runs. The job has no checkout step. The daily run targets test; its VMs were stopped as of 2026-12-20, but were running when checked in Proxmox on 2026-12-24. |
| 6 | Med | `roles/k3s-patching`, `roles/k3s-restart` | Manager host names are built as strings, with `pl` only for `game`. This breaks on `proxy`. |
| 7 | Med | `reset-cluster.yml:53` | `with_items: collected_files` should be `collected_files.files`. |
| 8 | Med | `roles/k3s-server` (~L100) | Compares `k3s_status.status != 'running'` (a dict) to a string, so it is always true. |
| 9 | Med | `homelab-ansible/remove-agent.yml` | Uses a registration token for `config.sh remove`; GitHub expects a remove token. |
| 10 | Med | Homelab repos | No `.gitignore` for `.vault_password` or `.secret/`. No `requirements.yml`, no pinned Ansible version, no lint config. |
| 11 | Med | `homelab-host-vars/deny-pxy02pl.yml`, `deny-pxy03pl.yml` | Both are keepalived MASTER with priority 100, so both can claim the VIP (split-brain). `vip_router_id: 51` is shared by every cluster. |
| 12 | Low | `runner-agents/roles/docker` | Uses `docker.gid` where `all.yml` has `docker.group_id`. Detects arm64 with `'pi' in ansible_hostname`, which never matches the `pl` naming. Runner pods don't select the `espresso.software/docker` label. |
| 13 | Low | `minecraft` | `prominence-ii.yml` schema drift. Stray quote at `roles/deploy/tasks/main.yml:246`. The workflow offers modpacks that have no playbooks. |
| 14 | Low | `palworld` | Targets the non-existent group `gamers` and label `kubernetes.io/role: gamer`. |
| 15 | Low | Various | Workflows reference the non-existent `inventory/hosts.ini` and groups `bastions`, `tools-k3s`, `build-k3s`, `allow-list-proxies`, `swarm`. |
| 16 | Low | `homelab-group-vars/network.md` vs `*.yml` | Zone, VLAN and CIDR values disagree. Decide which one is canonical. |
| 17 | Low | `roles/pihole/handlers` | Restarts `statefulset pihole -n pihole`, which doesn't exist. `pihole_version` and `cloudflared` are `latest`. |
| 18 | Low | `homelab-hosts/test.ini` | Plaintext test SSH password committed (local docker target only). |
| 19 | Ops | Proxmox `bastion` | Storage `data` was about 87% full (2026-12-24). Single node, no HA. On 2026-12-20 VM 2311 was stuck with `lock=create` and test workers `wkr01/02vl` did not exist; on 2026-12-24 VMs 2311/2312 existed and were running. Check Proxmox before relying on current state. |
| 20 | Low | Six repos | READMEs still titled "ansible-template". |
