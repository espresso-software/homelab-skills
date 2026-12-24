# Blast-radius matrix

Policy: destructive operations are **denied on prod clusters** and **allowed with approval on test**. The permission rules in `permissions.jsonc` enforce this for shell and `gh` commands; this file is the guidance behind them.

Prod = `game-k3s`, `ansible-k3s`, `proxy-k3s`, the deny-list proxies, `visor-bastion` and anything else that isn't `test-*`. Test = `test-k3s` (`test-mgr*`, `test-wkr*`).

## Destructive operations
- **Playbooks:**
  - `reset-cluster.yml` (uninstalls k3s, **wipes `/var/lib/longhorn`**)
  - `upgrade-cluster.yml`
  - `restart-nodes.yml`
  - `patch-cluster.yml`
  - `deploy-nodes.yml` init
  - `test-command.yml`
  - `remove-agent.yml`
  - `post-provisioning.yml` (deletes the bootstrap user)
  - `bootstrap.yml`
  - netplan/NM changes (`netcfg`, legacy `rocky-pi-netcfg.yml`)
  - `proxy.yml`
  - `temp-update-proxy.yml`
  - `runner-agents/cleanup.yml`
  - `deploy-full.yml` (runs reset)
- **`kubectl` / `helm`:** `delete`, `drain`, `cordon`, `taint`, `replace`, `scale`, `rollout restart`, `uninstall`, `rollback`.
- **GitHub:** workflow dispatch or branch/PR pushes that fire any of the above.

| Class | What | Agent behaviour |
|---|---|---|
| **Read-only** | Reading repos. Proxmox `get_*`/`list_*` (the Proxmox MCP is read-only). `kubectl get/describe/logs/top`. `helm list/template`. `ansible-inventory --graph`. `--syntax-check`, `--list-hosts`, `--list-tasks`. Unit tests in `homelab-cluster-setup/tests` | Do freely. |
| **Safe (test tier)** | `--check --diff --limit test-k3s` (needs the vault password from the user). One tag of deploy-middleware/monitoring on test-k3s. Descheduler with `descheduler_dry_run: true` on test | Briefly state intent, then do it if the request covers it. |
| **Destructive on test** | Any destructive operation above, limited to `test-k3s` | **Ask.** Show the exact command and `--limit`, then wait for "yes". Prefer `--check --diff` first. |
| **Destructive on prod** | Any destructive operation above that targets, or may reach, `game-k3s`, `ansible-k3s`, `proxy-k3s`, the deny-list proxies, or `visor-bastion`. Includes unlimited runs (`hosts: all`, or no `--limit`) | **Denied.** Don't run it, don't work around it. Explain the impact and give the exact command for the user to run themselves. |
| **Non-destructive change on prod** | Deploy-middleware/monitoring for one tag on prod. Game-server deploys (Minecraft/Palworld rollout-restart and rotate RCON). Runner-agents redeploys (CI capacity). Proxmox start/stop of 3113/3114 or 2601–2603 (CI) | **Ask first.** |
| **High-impact prod config** | The Pi-hole tag, the `pihole-system` namespace or `tools-vips` (**LAN DNS outage**). Editing `primary_dns`, `secondary_dns` or `internet_proxy` in `all.yml` (affects every host). Cilium, MetalLB pool or VIP changes. Decommissioning the deny-list proxies (still the default egress) | **Ask first**, and say what breaks. |
| **Proxmox** | The Proxmox MCP can't change anything. For storage `data` (~87% full, checked 2026-12-24: check before new disks, snapshots, clones or backups). `bastion` has no HA, so a reboot takes down test, CI and 2 prod workers | Read freely. Never suggest actions on `bastion` itself without spelling out that blast radius. |

## Caveats
- Shell rules match command text on a best-effort basis; they can't see inside scripts, variables or `-e @file`. Treat the rules as a seatbelt and still read every command before running it.
- A push to a non-main branch or a PR to `main` runs workflows that default to `test-k3s`, including a reset on PR. That counts as **destructive on test**: ask first.
- `inventory/hosts.yml` is the truth for what is prod or test. If a host's tier is unclear, treat it as prod.
