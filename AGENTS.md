# AGENTS.md — azure-marketplace

This repo contains **Azure Marketplace deployment artifacts** for IBM Cloud Pak for Business
Automation (CP4BA) on Red Hat OpenShift on Azure (ARO). It ships two things: capability
configuration **property files** and **database setup SQL scripts** for each CP4BA capability,
organised under `templates/<capability>/`. There are no application build artefacts and no
CI-built images — the content is consumed directly by Azure Marketplace ARM/Bicep templates
at deployment time.

The `master` branch holds the baseline structure. Feature/release work lives on named branches
(e.g. `joffin_26.0.0-IF001`). Each branch's `templates/` tree is synced to an Azure Blob
Storage container; `master` is additionally published to a `latest` folder.

**Do** read the property file header comments before editing — every field documents its
expected value format and constraints.
**Don't** commit real credentials, passwords, entitlement keys, or pull secrets — all
`<Required>` placeholders must remain as-is or be replaced only in non-committed local copies.

---

## Do / Don't

| Do | Don't |
|---|---|
| Keep `<Required>` placeholders intact in committed property files — they are templates, not live config | Commit real passwords, entitlement keys, or pull secrets into any property file |
| Follow the numbered SQL script order (`1_`, `2_`, `3_`, …) when running DB setup manually | Run scripts out of order — later scripts depend on objects created by earlier ones |
| Add new capability directories under `templates/` matching the existing layout (`propertyfiles/`, `dbscripts/`) | Add files outside `templates/` without a clear reason — the blob sync targets that directory |
| Run secret scan before every push | Hardcode Azure subscription IDs, resource group names, or storage URLs in committed files |

---

## Build and environment setup

There is no build step. This is a **pure content repo** — no compilation, no Docker images,
no CI pipeline in this repo.

### Prerequisites (for local validation / deployment only)

| Tool | Purpose |
|---|---|
| `az` (Azure CLI) | Validate and deploy ARM/Bicep templates; authenticate to Azure |
| `git` | Clone the repo and manage branches |

### Required inputs (deployment time, not stored here)

| Input | Description |
|---|---|
| IBM Entitlement Key | From [myibm.ibm.com](https://myibm.ibm.com/products-services/containerlibrary) — required to pull CP4BA images |
| Red Hat pull secret | From [console.redhat.com](https://console.redhat.com/openshift/downloads) — required for OpenShift node pull |
| Azure subscription ID | Active Azure subscription with sufficient VM quota |
| Azure Blob Storage URL | Container where property files are uploaded before deployment |
| Database server | Azure Database for PostgreSQL, Azure SQL, DB2, or Oracle — connection details go into `cp4ba_db_server.property` |
| LDAP / directory server | Azure Active Directory or IBM Security Directory Server — connection details go into `cp4ba_LDAP.property` |

---

## Workflow

```bash
# 1. Fill in property files for your selected capabilities (never commit filled-in files)
#    Common files (all deployments):
#      templates/common/propertyfiles/cp4ba_db_server.property
#      templates/common/propertyfiles/cp4ba_LDAP.property
#    Per-capability (example for CCx):
#      templates/ccx/propertyfiles/content.property
#      templates/ccx/propertyfiles/cp4ba_db_name_user_content.property

# 2. Run the database setup scripts in order for each selected capability
#    Example for CCx on Azure PostgreSQL:
#      psql -h <server> -U <admin> -f templates/ccx/dbscripts/postgresql/azure-postgres/createGCDDB.sql
#      psql -h <server> -U <admin> -f templates/ccx/dbscripts/postgresql/azure-postgres/createICNDB.sql

# 3. Upload completed property files to Azure Blob Storage
#    az storage blob upload-batch --destination <container> --source templates/

# 4. Validate the ARM/Bicep template
az deployment group validate \
  --resource-group <YOUR_RESOURCE_GROUP> \
  --template-file templates/ibm-cloudpak-business-automation-new-vnet-template.bicep \
  --parameters @parameters/new-vnet.parameters.json

# 5. Deploy
az deployment group create \
  --resource-group <YOUR_RESOURCE_GROUP> \
  --template-file templates/ibm-cloudpak-business-automation-new-vnet-template.bicep \
  --parameters @parameters/new-vnet.parameters.json \
  --name cp4ba-new-vnet-deployment
```

Deployment takes approximately 1.5–2 hours. Monitor progress in the Azure Portal under
**Resource Groups → Deployments**, or SSH to the boot node and tail:
```bash
sudo tail -f /var/log/cloud-init-output.log
```

---

## Key files

| Path | Purpose |
|---|---|
| `templates/common/propertyfiles/cp4ba_db_server.property` | Database server connection — type, hostname, port, SSL settings; shared by all capabilities |
| `templates/common/propertyfiles/cp4ba_LDAP.property` | LDAP / directory service configuration; shared by all capabilities |
| `templates/<capability>/propertyfiles/` | Per-capability credential and config placeholders (one `.property` file per capability, plus a `cp4ba_db_name_user_*.property`) |
| `templates/<capability>/dbscripts/postgresql/azure-postgres/` | Azure-specific PostgreSQL setup scripts for that capability |
| `templates/<capability>/dbscripts/postgresql/` | Generic PostgreSQL setup scripts |
| `templates/<capability>/dbscripts/mssql/` | MSSQL setup scripts (where applicable) |
| `templates/ReadMe.md` | Templates directory usage notes |
| `.gitmodules` | Declares the `submodules/quickstart-aws-vpc` submodule |
| `.whitesource` | Mend (WhiteSource) dependency scan config — inherits from `whitesource-config` |

### Capability directories

| Capability | Directory |
|---|---|
| Content Cortex Essentials (CCx) | `templates/ccx/` |
| Content Cortex AI Services | `templates/ccxai/` |
| Operational Decision Manager (ODM) | `templates/odm/` |
| BAW – Authoring | `templates/baw_authoring/` |
| BAW – Runtime | `templates/baw_runtime/` |
| Business Automation Application (BAA) | `templates/baa/` |
| ADP – Dev | `templates/adp_dev/` |
| ADP – Runtime | `templates/adp_runtime/` |
| Automation Workstream Services | `templates/aws/` |
| DICMS | `templates/dicms/` |
| Workflow Process Service Authoring (WFPSA) | `templates/wfpsa/` |

---

## Secret scanning

Before every commit, verify no new secrets are introduced:

```bash
docker run --rm -v "$(pwd):/code" icr.io/git-defenders/detect-secrets:redhat-ubi \
  scan --baseline /code/.secrets.baseline /code
```

If the scan reports new findings, either remove the secret or update the baseline with a
justified `# pragma: allowlist secret` comment and `detect-secrets audit`.

---

## Commit rules

- Use Conventional Commits: `fix:`, `feat:`, `chore:`, `docs:`, `refactor:`
- Reference the JIRA ticket in the commit message, e.g. `fix(ccx): ... [DBACLD-XXXXX]`
- One logical change per commit — do not mix SQL script changes with property file changes
- Never commit real credentials, entitlement keys, pull secrets, or Azure resource IDs
- Run secret scan (above) before pushing

---

## Permissions

**Allowed without asking:**
- Read or list any file in the repository (purely observational)

**Ask first (changes here have deployment or compliance impact):**
- Edit SQL scripts under `dbscripts/` — the numbered scripts have dependencies; reordering
  or altering DDL can break database provisioning at deployment time
- Add or remove a capability directory under `templates/` — this changes the set of
  capabilities available in the Azure Marketplace offering
- Edit `templates/common/propertyfiles/cp4ba_db_server.property` or `cp4ba_LDAP.property` —
  these are shared by all capabilities; a wrong format breaks all deployments
- Edit `.gitmodules` — changes the submodule reference consumed by downstream tooling
- Edit ARM/Bicep template files (if present) — directly controls Azure resource provisioning

---

## When stuck

- **Property file format errors at deployment** → re-read the header comments in the property
  file; `{Base64}<Required>` fields require Base64-encoded values for passwords with special chars
- **SQL scripts fail** → confirm you are running them in the correct numbered order and
  connecting to the correct database as the correct user (admin vs. app user varies per script)
- **Azure CLI validation fails** → confirm `az login` is current, subscription is set
  (`az account set --subscription <ID>`), and the parameters file matches the template
- **Blob Storage sync issues** → confirm the Azure Blob Storage container URL is correct and
  the `az storage blob upload-batch` command targets the right container
- **Secret scan baseline drift** → run `detect-secrets scan --update .secrets.baseline`
  to regenerate, then audit with `detect-secrets audit`
