# Homelab Platform: Proxmox, Ansible, CI/CD, and Kubernetes

A single-host lab that builds a small, production-style platform entirely from code. OpenTofu
provisions virtual machines on Proxmox, Ansible configures them and builds an upstream Kubernetes
cluster with kubeadm, GitHub Actions tests and builds every change, and Argo CD deploys workloads
from Git.

Built by **Hunter Clements** as a hands-on portfolio project and preparation for the Certified
Kubernetes Administrator (CKA) exam. [LinkedIn](https://www.linkedin.com/in/hunter-clements-579128208/)

<!-- Add CI status badges here once .github/workflows/infra-ci.yml exists. -->

> **Status (December 2026):** the Proxmox host and its VM and container templates are done.
> Provisioning and the Ansible foundation are in progress. See the [roadmap](#roadmap).

---

## Skills this lab covers

| Area | Tools |
| --- | --- |
| Virtualization and provisioning | Proxmox VE, ZFS, OpenTofu (Terraform-compatible), cloud-init |
| Configuration management | Ansible roles, inventories and group variables, Ansible Vault, Execution Environments (`ansible-builder`, `ansible-navigator`) |
| Kubernetes | kubeadm, containerd, Calico, MetalLB, NFS CSI storage, Traefik ingress, cert-manager |
| CI/CD and GitOps | GitHub Actions (hosted and self-hosted runners), GitHub Container Registry, Trivy image scanning, Argo CD |
| Observability | Prometheus, Grafana, alerting rules |
| Security | Least-privilege tokens, SELinux enforcing, firewalld, sealed secrets, pod security standards, network policy, CIS benchmarks |
| Operations | etcd backup and restore, rolling cluster upgrades, failure drills, runbooks |

---

## Architecture

```mermaid
flowchart LR
  ws[Workstation] -->|git push| gh[GitHub<br/>repos + GHCR]
  gh -->|triggers| hosted[Hosted runners<br/>lint, test, build, scan]
  hosted -->|image + manifest commit| gh
  gh -->|pulled by| argo[Argo CD]
  gh -->|approved lab jobs| labrunner[Self-hosted lab runner<br/>drift checks]
  argo -->|applies| k8s[Kubernetes via kubeadm<br/>1 control plane, 2 workers]
  tofu[OpenTofu] -->|creates VMs| pve[Proxmox VE]
  ansible[Ansible] -->|configures hosts,<br/>builds cluster| k8s
```

Everything runs on one desktop: 4 cores, 32 GB of RAM, an SSD, and a 1 TB hard drive.

| Host | Type | Role |
| --- | --- | --- |
| `k8s-cp1` | VM | Kubernetes control plane (static pods and etcd), on the SSD |
| `k8s-worker1`, `k8s-worker2` | VM | Kubernetes workers, on the hard drive |
| `runner` | VM | Self-hosted GitHub Actions runner for jobs that must reach the lab |
| `dns` | LXC container | dnsmasq for internal names under `home.arpa` |

Source control and builds live on GitHub, outside the lab: the cluster can be destroyed and rebuilt
without losing its own source of truth, and builds never compete with the cluster for disk.

---

## Goals

The lab is being built to these standards. Each one links to evidence in [`docs/`](docs/) once it is met.

1. **Everything as code.** No VM, package, or setting is created by hand.
2. **Idempotent configuration.** Every Ansible role can run repeatedly; a second run reports `changed=0`.
3. **Every change through a pipeline.** Pushes are linted and validated in CI before they merge; images
   are built, scanned, and published automatically.
4. **GitOps delivery.** Argo CD pulls the desired state from Git. CI never holds cluster credentials.
5. **Secure by default.** Least privilege, encrypted secrets, and default-deny networking.
6. **Recoverable.** Backups that have actually been restored, and a timed rebuild of the cluster from Git.

**Non-goals:** true high availability (it is one physical host, one control plane, despite multiple workers or deployment configurations), anything exposed to the internet, and production scale.

---

## Repositories

| Repository | Contents |
| --- | --- |
| `homelab-infra` (this one) | OpenTofu, Ansible, the Execution Environment, and infrastructure CI |
| [`homelab-apps`](https://github.com/<github-user>/homelab-apps) | Kubernetes manifests that Argo CD deploys |
| [`demo-app`](https://github.com/<github-user>/demo-app) | A small Python service with its build, scan, and deploy pipeline |

```text
homelab-infra/
├── tofu/                      # VM and container definitions
├── ansible/
│   ├── inventory/             # hosts.yml and group_vars/
│   ├── roles/                 # base, dnsmasq, github_runner, k8s_node, k8s_control_plane, k8s_worker, k8s_addons
│   └── playbooks/             # site.yml, verification, upgrade, and restore playbooks
├── execution-environment/     # ansible-builder definition
├── docs/                      # setup guide, design notes, runbooks, evidence
└── .github/workflows/         # CI pipelines
```

To build the lab yourself, start with [docs/SETUP.md](docs/SETUP.md).

---

## Roadmap

- [x] Proxmox host, VM and container templates
- [ ] VMs and containers provisioned with OpenTofu
- [ ] Ansible foundation: base role, internal DNS, Execution Environment
- [ ] GitHub repositories, GHCR, and a locked-down self-hosted lab runner
- [ ] CI for this repository (lint, syntax check, `tofu validate`)
- [ ] Kubernetes cluster built with kubeadm by Ansible: Calico, MetalLB, NFS storage, rolling upgrades
- [ ] Demo application with build, scan, and push pipeline
- [ ] GitOps delivery with Argo CD
- [ ] Ingress, internal DNS, and TLS from an internal CA
- [ ] Metrics, dashboards, and alerting
- [ ] Secrets in Git, pod security, network policy, and hardening reports
- [ ] Backups, restore tests, and failure drills
- [ ] Documentation and evidence

---

## Design decisions

- **kubeadm instead of k3s.** Upstream Kubernetes keeps every component visible: static pods, etcd, certificates, a deliberately chosen network plugin, and kubeadm upgrades.
- **GitHub instead of self-hosted Git.** CI runs are public and reviewable, builds stay off the lab's single hard drive, and source control survives a cluster rebuild.
- **One self-hosted runner, tightly scoped.** Lab jobs never run on pull requests, wait for manual approval, and run as an unprivileged user that connects outbound only.
- **Storage matched to the workload.** etcd on the SSD, persistent volumes on the hard drive over NFS (backed up with ZFS snapshots), and Prometheus on node-local storage because its database does not support NFS.
- **DNS in its own container.** Names keep resolving while other machines reboot or are rebuilt.
- **An Execution Environment instead of a local Ansible install.** One pinned image for the workstation and CI.

---

## License

MIT. See [LICENSE](LICENSE).
