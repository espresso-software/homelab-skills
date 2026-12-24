# Homelab topology (snapshot 2026-12-24)

Volatile facts (power state, versions, VM count) go stale, so re-check them with Proxmox `get_cluster_resources` or `hosts.yml`.

Legend: **declared** = from `homelab-hosts` (H), `homelab-group-vars` (G), `homelab-host-vars` (V). **live** = Proxmox API. Guest IPs below are declared only; they were **not verified live** (Proxmox guest-agent lookup failed on all 11 VMs on 2026-12-24, see item 5 under Drift).

## Naming
- Hosts: `<cluster>-<role><NN><kind>l`
  - role: `mgr` = k3s server, `wkr` = agent, `pxy` = proxy
  - kind: `v` = Proxmox VM (NIC `ens18`), `p` = physical (mostly Raspberry Pi; `game-wkr04pl` is x86)
- Proxmox tags: `<env>;<role>`. VMIDs usually encode the IP's last three octets (2301 → 10.23.0.1), with exceptions: the ansible cluster (26xx) and test workers 2311/2312 (10.23.128.1/.2).
- Inventory groups: `<cluster>-k3s`, `<cluster>-k3s-managers`, `<cluster>-k3s-workers`. Umbrella groups: `k3s`, `k3s_managers`, `k3s_workers`.
- Other groups: `docker` (build workers), `use-proxy`, `proxies`, `deny-list-proxies`, `media`, `desktops`, `hypervisors`.
- `ansible-k3s` and `hypervisors` are defined only in `inventory/restricted.yml` (user `devops` / `root`).

## Clusters (declared; all pin k3s `v1.32.0+k3s1`)
API VIP is keepalived + HAProxy on **:6443**; HAProxy forwards to the managers on **:16443** (`k3s_port`). Earlier notes saying the VIP is :16443 were wrong. mgr01 is keepalived MASTER (prio 200), the others BACKUP (100).
| Cluster | Tier | Nodes | Hosts what |
|---|---|---|---|
| **game** (VLAN 420, `game.espresso.software`) | **PROD** | mgr01–03pl (Pi); wkr01–03pl (Pi), wkr04pl (x86, label `espresso.software/gamer`), build-wkr01–02pl (Pi), **build-wkr03–04vl (VM 3113/3114)**, tools-wkr01pl | Cilium, MetalLB (incl. `tools-vips`), Longhorn (S3 backups), cert-manager (LE via Cloudflare DNS-01), Traefik, **Pi-hole primary+secondary (LAN DNS)**, descheduler, Prometheus (+game-prometheus), Loki, Grafana (public via Cloudflare Tunnel), Minecraft (`games`/`minecraft` ns, pinned to wkr04pl), Palworld, GitHub runner StatefulSets (`devops` ns, mount host docker.sock) |
| **test** (VLAN 42, `test.espresso.software`) | beta | mgr01–03vl (VM 2301–2303, currently running; power state is volatile); wkr01–02vl (VM 2311/2312, exist and running live) | Same stack minus Pi-hole and Grafana, smaller sizes. Default target of every CI workflow. |
| **ansible** (VLAN 26) | infra-critical | mgr01–03vl (VM 2601–2603) | GitHub self-hosted runners that execute **all** homelab CI. Stopping these stops automation. |
| **proxy** (VLAN 24) | edge | proxy-mgr01pl (single Pi, currently Ubuntu; moving to Debian) | Replacement egress proxy cluster; no HA. |
| deny-list proxies (not k3s) | legacy, still the default egress | deny-pxy02pl/03pl (Pi; Squid+HAProxy+keepalived) | Marked DECOMMISSIONING, yet `internet_proxy` for every host still points here. |

Other hosts:
- `media-box` and `developer` desktop (Fedora; the `developer` inventory host is VM 100 `cloud-desk`)
- `visor-bastion`: the single Proxmox node (node name `bastion`), no HA, also hosts VM 100 `cloud-desk` (= inventory host `developer`)

### Declared addressing (H/G/V; guest IPs not verified live)
| Cluster | VLAN | Node subnet / gw | API VIP | Nodes | Pod / svc CIDR | MetalLB unassigned / assigned |
|---|---|---|---|---|---|---|
| game | 420 | 10.0.0.0/12, 10.0.0.1 | 10.3.0.0:6443 | mgr01–03pl 10.3.0.1–.3; wkr01–04pl 10.3.1.1–.4; build-wkr01pl,02pl,03vl,04vl 10.3.1.11–.14; tools-wkr01pl 10.3.1.21 | 10.1/16, 10.2/16 | 10.0.255.0/24, 10.0.206.0/24 (+ `tools-vips` 10.8.206.0/24) |
| test | 42 | 10.16.0.0/13, 10.16.0.1 | 10.23.0.0:6443 | mgr01–03vl 10.23.0.1–.3; wkr01–02vl 10.23.128.1–.2 | 10.21/16, 10.22/16 | 10.20.255.0/24, 10.20.206.0/24 |
| ansible (`restricted.yml` only) | 26 | 10.26.0.0/15, 10.26.0.1 | 10.27.206.0:6443 | mgr01–03vl 10.27.206.1–.3, no workers | 10.26.128.0/17, 10.27.0.0/17 | 10.26.127.0/24, 10.26.23.0/24 |
| proxy | 24 | 10.24.0.0/15, 10.24.0.1 | 10.25.206.0:6443 | proxy-mgr01pl 10.25.206.1, no workers | 10.24.128.0/17, 10.25.0.0/17 | 10.25.127.0/24, 10.25.25.0/24 (**inside the service CIDR; drift**) |

- Deny-list proxies: deny-pxy02pl 10.24.206.2, deny-pxy03pl 10.24.206.3, VLAN 24, keepalived VIP 10.24.206.0. Per role templates (unverified live), HAProxy forwards 80/443 → Squid 3128. Both hosts declare keepalived MASTER priority 100, unusual for a VIP pair.
- `media-box` 10.206.206.208 (VLAN 1, 10.206.0.0/16, gw 10.206.0.1). `developer` desktop = VM 100 `cloud-desk`, 10.32.206.206 (VLAN 32, 10.32.0.0/16, gw 10.32.0.1). `visor-bastion` 10.31.3.23 (hypervisors VLAN 31 per `hypervisors.yml` after homelab-group-vars PR #3, pending merge; was a copy/paste error of 26; vmbr0 10.31.0.0/16, gw 10.31.0.1; `restricted.yml`). In Proxmox the bastion's vmbr0 is untagged and not VLAN-aware.

### Live Proxmox (node `bastion`, online; 11 running QEMU VMs, no CTs)
| VMID | Name | Tag | Size | Disk | VLAN |
|---|---|---|---|---|---|
| 3113, 3114 | build-wkr03vl, build-wkr04vl | prod;worker | 4c/8G | data 128G | 420 |
| 2301–2303 | test-mgr01–03vl | beta;manager | 2c/4G | local-lvm 64G | 42 |
| 2311, 2312 | test-wkr01vl, test-wkr02vl | beta;worker | 2c/8G | data 64G | 42 |
| 2601–2603 | ansible-mgr01–03vl | ansible;manager | 2c/4G | data 64G | 26 |
| 100 | cloud-desk (inventory host `developer`) | cloud-desk | 4c/8G, guest agent enabled but not running | data 128G (+ detached unused `unused0` on data) | 32 |

- Storage: `data` LVM (non-thin) 832/953.9G = 87.2% (was ~94%); `local-lvm` thin 55%; `backups` dir 52.8%; `local` 6.4%.
- `vmbr0` uplink `nic0`, not VLAN-aware per the API; guest tags in use 26, 32, 42, 420; `nic1` unused.
- Guest IP lookup (2026-12-24): QEMU guest agent not configured on 2301–2303, 2311–2312, 2601–2603, 3113–3114; VM 100 has it enabled but the agent is not running. No cloud-init ipconfig is used, so guest IPs stay declared-only.
- Game Pis and other physical hosts are not in Proxmox.

## Access
- The workstation cannot SSH directly to homelab VMs. Route workstation-originated SSH, Ansible runs and `kubectl` access through `cloud-desk` (VM 100 on `visor-bastion`, inventory host `developer`) using SSH ProxyJump; for example, `ssh -J devops@10.32.206.206 <user>@<target>` or `ProxyJump devops@10.32.206.206`.
- `cloud-desk` and the `developer` desktop are the same machine (10.32.206.206, VLAN 32; user-confirmed). It is the single point of access and has no HA. Stopping or rebooting it, or `visor-bastion`, interrupts this access path.

OS: k3s nodes run Ubuntu; proxy Pis run Ubuntu today and will move to Debian; desktops and media run Fedora.
- Rocky is **legacy**. `homelab-ansible/rocky-pi-netcfg.yml`, the `rocky` user in `homelab-hosts/bootstrap.yml`, and the Rocky branches in `k3s-server` are leftovers, not the target. Don't extend them, and don't write new Rocky or `dnf` logic for Pis.
- For new Pi work, write for Ubuntu now and keep it Debian-compatible: use `apt`, netplan only where Ubuntu needs it (Debian uses ifupdown or NetworkManager), and branch on `ansible_distribution`, not hostname.

## Network zones (internal)
- The following zone ranges are intent from `homelab-group-vars/network.md`; its zone list covers only Prod, Non-prod, Proxy and Visor/Bastion/Automation ranges 10.31–10.33. Ranges 10.26–10.30 (ansible and hypervisors) are from group_vars, not `network.md`.
- **Zones:**
  - Prod `10.0–10.15`
  - Non-prod `10.16–10.23`
  - Proxy `10.24–10.25`
  - Visor/Bastion/Automation `10.31–10.33`
- **Pod and service CIDRs per cluster:**
  - game `10.1/16`, `10.2/16`
  - test `10.21/16`, `10.22/16`
  - ansible and proxy use `/17`s inside their zone
- **DNS:** Pi-hole primary 10.8.206.0 (`primary.dns.espresso.software`) and secondary 10.8.206.206, both in game `tools-vips`. CoreDNS forwarding to the cluster gateway, then 1.1.1.1/1.0.0.1, is from role templates, not group_vars.
- **Domains:** `espresso.software`, `<cluster>.espresso.software`; `local_domain` is `local.espresso.software`.
- **Egress:** global `internet_proxy` = 10.24.206.0:80 (deny-proxy VIP). Only explicit `use-proxy` children use it: desktops, game, ansible, hypervisors, test. The media and proxy groups do **not**. `no_proxy` includes `10.0.0.0/8`.

## Drift / open items (declared vs `network.md`)
1. `network.md` assigns allowlist 10.24/16 and denylist 10.25/16, but declarations put the deny proxies in 10.24 and the replacement proxy cluster in 10.25, both on VLAN 24.
2. Game `/12` and test `/13` node subnets span several `network.md` zones; build/tools workers sit in 10.3.1.x, not their namesake ranges.
3. `network.md` omits media 10.206/16, bastion automation/personal ranges, and the :16443 HAProxy hop.
4. Deny ACL lists only 10.21.0.0/24 and 10.22.0.0/24 for test pods/svcs, not the /16s.
5. Resolved 2026-12-24: `cloud-desk` (VM 100) and inventory host `developer` are the same machine at 10.32.206.206 on VLAN 32 (user confirmed). Guest IPs for all 11 VMs remain declared-only: the guest-agent lookup failed (not configured on 10 VMs; VM 100 agent enabled but not running) and no cloud-init ipconfig is used.
6. ansible-k3s hosts/subnets are not in `network.md` Automation.
7. The old wording "everything goes through the proxy" was overstated (see Egress).
8. Proxy-cluster MetalLB pools sit inside its service CIDR (see table).
9. Resolved (pending merge): `hypervisors.yml` VLAN 26 was a copy/paste error; corrected to 31 in homelab-group-vars PR #3 (https://github.com/espresso-software/homelab-group-vars/pull/3).

## Repos (`github.com/espresso-software`)
- **Shared data (submodules everywhere):** `homelab-hosts` → `inventory/`, `homelab-group-vars` → `group_vars/`, `homelab-host-vars` → `host_vars/`.
- `actions`: composite actions. Includes `ansible/run-playbook` and the docker build/promote actions. Consumed as `@main`.
- `homelab-ansible`: base OS bootstrap, users/ssh/netplan, proxies, desktops, media, docker, VM runners.
- `homelab-cluster-setup`: k3s nodes, middleware, monitoring, patch/upgrade/restart/reset.
- `runner-agents`: runner images (Docker Hub `coffee206/github-actions`) plus the k8s StatefulSet deploy.
- `minecraft`, `palworld`: game servers on game-k3s.
- `ansible-template`, `remote-pihole`, `discord-bot`: template skeletons only. Pi-hole is actually deployed by `homelab-cluster-setup/roles/pihole`.
- **Tooling gaps:** no `requirements.yml`. Collections used are `kubernetes.core`, `community.general`, `community.docker` and `ansible.posix`. No pinned Ansible version, and no lint config.
