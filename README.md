# Azure Marketplace – IBM Cloud Pak for Business Automation (CP4BA)

This repository contains Azure Marketplace artifacts for deploying **IBM Cloud Pak for Business Automation (CP4BA)** on Red Hat OpenShift on Azure. It includes ARM/Bicep deployment templates, capability configuration property files, and database setup scripts.

## Overview

IBM Cloud Pak for Business Automation (CP4BA) is an integrated platform that helps organizations automate their business operations. This offering deploys CP4BA on **Red Hat OpenShift on Azure (ARO)** or self-managed OpenShift running on Azure infrastructure.

Supported deployment models:

- **New VNet** – Provisions a new Azure Virtual Network and OpenShift cluster, then deploys CP4BA
- **Existing VNet** – Deploys CP4BA into an existing Azure Virtual Network and OpenShift environment

---

## Supported CP4BA Capabilities

The following capabilities can be selected during deployment:

| Capability | Directory |
|---|---|
| Content Cortex Essentials (CCx) | `templates/ccx/` |
| Content Cortex AI Services (CCx AI Services) | `templates/ccxai/` |
| Operational Decision Manager (ODM) | `templates/odm/` |
| Business Automation Workflow – Authoring (BAW) | `templates/baw_authoring/` |
| Business Automation Workflow – Runtime (BAW) | `templates/baw_runtime/` |
| Business Automation Application (BAA) | `templates/baa/` |
| Automation Document Processing – Dev (ADP) | `templates/adp_dev/` |
| Automation Document Processing – Runtime (ADP) | `templates/adp_runtime/` |
| Automation Workstream Services | `templates/aws/` |
| Decision Intelligence Client Managed Software (DICMS) | `templates/dicms/` |
| Workflow Process Service Authoring (WFPSA) | `templates/wfpsa/` |

Each capability directory includes:
- **`propertyfiles/`** – Configuration property files for that capability
- **`dbscripts/`** – Database setup scripts (DB2, PostgreSQL, MSSQL, Oracle)

---

## Property Files

Property files drive the CP4BA deployment configuration. Shared property files are located at:

- [`templates/common/propertyfiles/cp4ba_db_server.property`](templates/common/propertyfiles/cp4ba_db_server.property) – Database server connection details
- [`templates/common/propertyfiles/cp4ba_LDAP.property`](templates/common/propertyfiles/cp4ba_LDAP.property) – LDAP / directory service configuration

### How Property Files Are Used

1. Fill in the required property files for your selected capabilities.
2. Upload the completed property files to an **Azure Blob Storage** container.
3. Provide the Azure Blob Storage URLs as template parameters during deployment.

---

## Prerequisites

Before deploying, ensure you have:

- An **IBM Entitlement Key** from [IBM Container Library](https://myibm.ibm.com/products-services/containerlibrary)
- A **Red Hat pull secret** from [Red Hat Console](https://console.redhat.com/openshift/downloads)
- An active **Azure subscription** with sufficient quota for the required VM sizes
- **Azure CLI** installed and authenticated (`az login`)
- An **Azure Blob Storage** container for deployment logs and property files
- An existing **database server** (Azure Database for PostgreSQL, Azure SQL, DB2, or Oracle)
- An **LDAP / directory services server** (e.g., Azure Active Directory, IBM Security Directory Server)

---

## License

By deploying this offering you accept the IBM Cloud Pak for Business Automation license:
- [CP4BA License (v24.0.0)](https://ibm.biz/cp4ba_license_2400)
- [CP4BA Reserved License (v24.0.0)](https://ibm.biz/cp4ba-reserved-license-2400)
