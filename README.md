# LearningSteps – Azure Two-Tier Architecture

Automated deployment of the [LearningSteps API](https://github.com/CyberstepsDE/learningsteps) (Python FastAPI + PostgreSQL) to a secure two-tier architecture on Microsoft Azure, built entirely with **Azure CLI** and **Bash**.

The creation of this repository was heavily inspired by [Azure & DevSecOps CLI Labs](https://github.com/AnnoDomine/azure-sessions)

**AI Use Disclaimer**

This Project was manually written and not vibe coded. AI was nonetheless consulted abundantly to grasp the various technological requirements and boundaries. The only fully AI Generated content of the project is this README.md

## Overview

The project was originally built step by step in the Azure Portal as part of the CyberSteps Cloud Security module. This repository recreates the same setup as a set of reproducible, numbered `az` CLI scripts.

- **Tier 1 – Application:** FastAPI (uvicorn, systemd service) on VM1 in a **public subnet**, reachable from the internet on TCP 8000.
- **Tier 2 – Database:** PostgreSQL 14 on VM2 in a **private subnet**, without a public IP. Only VM1 can reach it.
- **Network Security Groups** enforce least privilege between the internet, the public subnet and the private subnet.

## Architecture

```mermaid
---
title: Two-Tier Architecture on Azure
---
flowchart LR
    admin["👤 Admin<br/>($ADMIN_IP)"]
    client["🌐 Internet clients"]

    subgraph rg["Resource Group: learningStepsRG (westeurope)"]
        subgraph vnet["VNet: learningStepsVN (10.0.0.0/16)"]
            subgraph pub["Public Subnet (10.0.1.0/24)<br/>NSG: learningStepsNSG_Public"]
                api["VM1 – FastAPI<br/>10.0.1.4 + $Public_IP<br/>uvicorn :8000 (systemd)"]
            end
            subgraph priv["Private Subnet (10.0.2.0/24)<br/>NSG: learningStepsNSG_Private<br/>no public IP"]
                db[("VM2 – PostgreSQL 14<br/>10.0.2.4<br/>DB: learning_journal")]
            end
        end
    end

    client -->|"TCP 8000 (any source)"| api
    admin -->|"SSH 22 (only $ADMIN_IP/32)"| api
    api -->|"TCP 5432 (only 10.0.1.4)<br/>pg_hba: scram-sha-256"| db
    api -.->|"SSH 22 jump host (only 10.0.1.4)"| db
    client -.-x |"TCP/UDP (deny all)"| db
    admin -.-x |"SSH 22 (without jumphost)"| db
```


| Component      | Name (default)               | Setting                   |
| -------------- | ---------------------------- | ------------------------- |
| Resource group | `learningStepsRG`            | `westeurope`              |
| VNet           | `learningStepsVN`            | `10.0.0.0/16`             |
| Public subnet  | `learningStepsVN_Public`     | `10.0.1.0/24`             |
| Private subnet | `learningStepsVN_Private`    | `10.0.2.0/24`             |
| NSG (public)   | `learningStepsNSG_Public`    | SSH from admin IP, TCP 8000 from any |
| NSG (private)  | `learningStepsNSG_Private`   | 5432 + 22 from VM1 only, deny all other |
| VM1 (API)      | `learningStepsVM_FastAPI`    | `10.0.1.4`, public IP     |
| VM2 (DB)       | `learningStepsVM_PostgreSQL` | `10.0.2.4`, no public IP  |

All names are derived from `PROJECT` in `.env` and can be changed there.

## Repository Structure

```
.
├── 01_Start.sh                  # Runs all steps in order (full deployment)
├── 02_Cleanup.sh                # Deletes the whole resource group
├── .env.example                 # Configuration template -> copy to .env
├── helpers/
│   ├── _load_variables.sh       # Loads .env, sets ROOT_DIR + SUBSCRIPTION (sourced by every script)
│   └── _list_available_sku.sh   # Lists VM sizes available in your subscription/region
├── steps/
│   ├── 01_create_resource_group.sh
│   ├── 02_create_vnet.sh
│   ├── 03_configure_nsg.sh
│   ├── 04_create_vm.sh
│   ├── 05_install_postgresql.sh
│   ├── 06_install_fastAPI.sh
│   └── 07_testing_api.sh
└── tests/
    ├── _CRUD_test.sh            # POST -> GET -> PATCH -> DELETE against the public API
    └── _PATCH_test.sh
```

## Prerequisites

- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli), logged in with `az login`
- An Azure subscription with permission to create VMs and networks
- Bash, `curl` and `jq`
- An SSH key pair (default: `~/.ssh/azure_lab.pub`) if `VM_AUTH_TYPE="ssh"`

> **Note:** Some subscriptions (e.g. student or training subscriptions) only allow certain VM sizes and regions. Run `./helpers/_list_available_sku.sh` and set `VM_SIZE` / `LOCATION` accordingly.

## Usage

```bash
git clone <this-repo>
cd <this-repo>

cp .env.example .env
nano .env                       # set PROJECT, LOCATION, DB_PASS, SSH key path, ...

./01_Start.sh                   # full deployment
```

Each step can also be run on its own, e.g. `./steps/03_configure_nsg.sh`. Every script loads `.env` through `helpers/_load_variables.sh`, so they work from any working directory.

The scripts configure the VMs with `az vm run-command invoke`, so no manual SSH session is needed during deployment.

## Testing

```bash
./steps/07_testing_api.sh       # shows VM status and runs the API tests
./tests/_CRUD_test.sh           # full CRUD cycle against http://<public-ip>:8000/entries
```

Verified during the project:

- API reachable via the public IP of VM1 on TCP 8000
- VM2 has no public IP, PostgreSQL is not reachable from the internet
- All CRUD operations (POST, GET, PATCH, DELETE) work through the API
- Data persists after a reboot of VM1

## Security Notes

- **Network segmentation:** the database lives in a private subnet without a public IP.
- **Least-privilege NSGs:** SSH to VM1 only from the admin's current public IP (`/32`). VM2 only accepts PostgreSQL (5432) and SSH (22) from VM1's private IP. Everything else is denied.
- **Defense in depth on the DB:** PostgreSQL listens only on `localhost` and its private IP, and `pg_hba.conf` accepts only VM1 (`10.0.1.4/32`) with `scram-sha-256`. The application user is not a superuser.
- **Secrets:** all credentials live in `.env`, which is git-ignored. Only `.env.example` with placeholders is committed.

**Known limitations** (out of scope for this project):

- The API is served over plain HTTP on port 8000 (no TLS). A reverse proxy with HTTPS would be the next step.
- SSH is exposed to the admin IP. Azure Bastion would remove the public SSH port entirely.
- Secrets are stored in a `.env` file. Azure Key Vault would be the production choice.

## Cleanup

```bash
./02_Cleanup.sh
```

This deletes the entire resource group, including all VMs, disks, NICs, public IPs, NSGs and the VNet, to avoid ongoing costs.

## Credits

- Application: [CyberstepsDE/learningsteps](https://github.com/CyberstepsDE/learningsteps) (`reference` branch)
- Project brief: CyberSteps Cloud Security module – "LearningSteps Origins"
