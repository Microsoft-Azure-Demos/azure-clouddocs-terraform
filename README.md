# Project 06 – Azure CloudDocs Infrastructure as Code with Terraform

## 1. Project Overview

This project demonstrates how to provision, manage and maintain Microsoft Azure infrastructure using **Terraform – Infrastructure as Code (IaC)**.

It builds upon **Project 05 – Automated CI/CD for a Document Management Portal**, which introduced automated application testing, Docker image publishing and deployment using GitHub Actions.

While Project 05 focused on application delivery, Project 06 focuses on managing the underlying Azure infrastructure through reusable Terraform modules.

The infrastructure supports the CloudDocs application and includes:

- Azure Resource Groups
- Azure Container Registry
- Azure Storage Account and Blob Storage
- Azure Container Apps and Container Apps Environment
- Azure Log Analytics
- Microsoft Entra ID
- User-assigned Managed Identity
- Azure Role-Based Access Control (RBAC)
- Terraform remote state management

Terraform manages infrastructure provisioning and configuration, while GitHub Actions continues to handle application testing, Docker image publishing and application deployment.

**Project objective:** Build a modular, repeatable, secure and maintainable approach to managing Azure infrastructure through version-controlled Terraform configurations.

## 2. Business Scenario

A small company operates an internal Document Management Portal where employees can upload, view, download and manage business documents.

As the application evolves, the company needs reliable cloud infrastructure that supports application availability, persistent document storage, secure access and consistent deployments.

Initially, Azure resources were provisioned and configured manually. This approach introduces several operational challenges:

- Inconsistent infrastructure configuration.
- Repetitive manual provisioning.
- Difficulty reproducing environments.
- Limited tracking of infrastructure changes.
- Risk of configuration errors.
- Difficulty managing permissions and resource dependencies.
- Increased effort when maintaining or extending the infrastructure.

To address these challenges, the company adopts **Infrastructure as Code using Terraform**.

## 3. Proposed Solution

The solution introduces Terraform to provision and manage the Azure infrastructure required by CloudDocs.

The implementation follows these principles:

- **Infrastructure as Code:** Define Azure resources declaratively using Terraform.
- **Modular architecture:** Organize infrastructure into reusable Terraform modules.
- **Remote state management:** Store Terraform state in Azure Blob Storage.
- **Resource adoption:** Import existing Azure resources into Terraform state where appropriate.
- **Identity-based security:** Use Microsoft Entra ID, OpenID Connect (OIDC), Managed Identities and Azure RBAC.
- **Separation of responsibilities:** Keep infrastructure provisioning separate from application CI/CD.
- **Repeatability:** Use version-controlled Terraform configurations to manage infrastructure changes.

## 4. Architecture

The architecture separates two main responsibilities:

1. **Infrastructure provisioning:** Terraform manages the Azure resources and their configuration.
2. **Application delivery:** GitHub Actions tests, builds and deploys application updates.

### 4.1 Infrastructure Provisioning – Terraform

Terraform provisions and manages the Azure infrastructure, including:

- Resource Group
- Azure Container Registry integration
- Storage Account and private Blob container
- Log Analytics Workspace
- Container Apps Environment
- Azure Container App
- User-assigned Managed Identity
- Microsoft Entra ID application and federated identity credential
- Azure RBAC role assignments
- Networking resources

Terraform uses an Azure Blob Storage remote backend to maintain infrastructure state.

The existing Azure Container Registry is adopted into Terraform management rather than recreated.

### 4.2 Application Delivery – GitHub Actions

GitHub Actions handles the application CI/CD workflow:

1. A developer pushes application changes to the GitHub repository.
2. GitHub Actions executes automated Python tests.
3. Docker builds the application image.
4. The image is tagged using the Git commit SHA.
5. GitHub Actions authenticates to Azure using OIDC.
6. The Docker image is pushed to Azure Container Registry.
7. GitHub Actions updates the Azure Container App with the new image reference.
8. Azure Container Apps pulls and runs the updated image using its managed identity.

Example Docker image reference:

```text
awudi18acr.azurecr.io/clouddocs:<commit-sha>
```

Using the Git commit SHA as the image tag provides traceability between application code changes and deployed versions.

### 4.3 Infrastructure Data Flow Diagram

The following diagram illustrates how Terraform provisions the Azure infrastructure, manages remote state and configures the identities and permissions required by the application.

```text
                    Developer
                        |
                        |
              Updates Terraform Code
                        |
                        v
                 GitHub Repository
                        |
                        |
              Provides Terraform Code
                        |
                        v
                  Terraform CLI
                        |
              ---------------------
              |                   |
              v                   v
       Azure Blob Storage    Microsoft Azure
       (Remote State)              |
                           Provisions and Manages
                             Infrastructure
                                   |
                              Resource Group
                                   |
              ---------------------------------------
              |          |          |              |
              v          v          v              v
          Container   Storage   Log Analytics   Networking
          Registry    Account    Workspace       Resources
              |          |
              |          v
              |    Private Documents
              |       Container
              |
              v
       Container Apps Environment
              |
              v
        Azure Container App
              |
              |
       User-Assigned Managed Identity
              |
              v
       Azure Role Assignments
              |
         --------------------
         |                  |
         v                  v
      AcrPull        Storage Blob Data
      Permission       Contributor
         |                  |
         v                  v
   Container Registry  Storage Account


       Microsoft Entra ID Application
                    |
                    v
       Federated Identity Credential
                    |
                    v
          GitHub Actions Identity
                    |
                    v
          Azure Role Assignments
                    |
              -----------------
              |               |
              v               v
           AcrPush       Container Apps
                         Contributor
```

**Key relationships:**

- Terraform reads and updates infrastructure state in Azure Blob Storage.
- Terraform creates or manages the Azure resources.
- The Container App runs inside the Container Apps Environment.
- The application uses its user-assigned Managed Identity to pull images and access stored documents.
- GitHub Actions uses a separate federated identity to authenticate to Azure and perform deployment operations.

## 5. Infrastructure and Security Highlights

| Component | Purpose |
|---|---|
| Terraform | Infrastructure provisioning and management |
| Azure Blob Storage | Remote Terraform state and persistent application documents |
| Azure Container Registry | Stores versioned Docker images |
| Azure Container Apps | Hosts the CloudDocs application |
| Container Apps Environment | Provides the hosting environment for containerized applications |
| Log Analytics | Collects application and environment logs |
| Microsoft Entra ID | Manages identities and application registration |
| GitHub OIDC | Enables secure GitHub Actions authentication to Azure |
| User-assigned Managed Identity | Enables passwordless access to Azure resources |
| Azure RBAC | Controls access to Azure resources |

### 5.1 Identity Separation

The project uses two separate identities with different responsibilities.

**GitHub Actions identity – `github-clouddocs-cicd`**

This identity allows GitHub Actions to authenticate to Azure through OIDC.

Permissions:

- `AcrPush` – Allows GitHub Actions to publish Docker images to Azure Container Registry.
- `Container Apps Contributor` – Allows GitHub Actions to update the Container App deployment.

**Container App identity – `clouddocs-acr-identity`**

This is a user-assigned Managed Identity attached to the Azure Container App.

Permissions:

- `AcrPull` – Allows Azure Container Apps to retrieve Docker images from Azure Container Registry.
- `Storage Blob Data Contributor` – Allows the application to upload, download, list and delete documents in Azure Blob Storage.

This separation follows the **Principle of Least Privilege**. The application runtime does not need the deployment permissions granted to GitHub Actions, and GitHub Actions does not need the application's document-storage permissions.

## 6. Technologies Used

| Category | Technologies |
|---|---|
| Cloud Platform | Microsoft Azure |
| Infrastructure as Code | Terraform |
| Containerization | Docker |
| Container Registry | Azure Container Registry |
| Container Hosting | Azure Container Apps |
| Application | Python, Flask |
| Persistent Storage | Azure Blob Storage |
| CI/CD | GitHub Actions |
| Authentication | Microsoft Entra ID, OpenID Connect |
| Identity Management | User-assigned Managed Identity |
| Authorization | Azure RBAC |
| Monitoring and Logging | Azure Log Analytics |
| Version Control | Git, GitHub |

## 7. Repository Structure

The repository is organized into application code, CI/CD workflows, Terraform infrastructure and supporting documentation.

```text
azure-clouddocs-terraform/
│
├── app/
├── docker/
│
├── .github/
│   └── workflows/
│
├── iac-terraform/
│   │
│   ├── remote-backend/
│   │   ├── main.tf
│   │   ├── providers.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   ├── terraform.tfvars.example
│   │   └── terraform.tfvars (local, ignored)
│   │
│   ├── dev/
│   │   ├── providers.tf
│   │   ├── versions.tf
│   │   ├── variables.tf
│   │   ├── locals.tf
│   │   ├── outputs.tf
│   │   ├── terraform.tfvars.example
│   │   ├── terraform.tfvars (local, ignored)
│   │   ├── backend.hcl
│   │   └── .terraform.lock.hcl
│   │
│   └── modules/
│       ├── container-app/
│       ├── container-app-environment/
│       ├── container-registry/
│       ├── managed-identity/
│       ├── networking/
│       ├── resource-group/
│       ├── role-assignments/
│       └── storage-account/
│
├── documentation/
│   ├── architecture.md
│   ├── terraform-structure.md
│   ├── deployment-guide.md
│   ├── identity-and-security.md
│   └── screenshot/
│
├── .gitignore
└── README.md
```

**Terraform directory responsibilities:**

- `remote-backend/` – Bootstraps the Azure Storage resources used for Terraform remote state.
- `dev/` – Root configuration for the development environment. References the reusable Terraform modules.
- `modules/` – Contains reusable infrastructure modules for individual Azure resource groups and services.

Copy each `terraform.tfvars.example` to `terraform.tfvars` and adjust values before running Terraform. Actual `*.tfvars` files and generated Terraform state are excluded from GitHub; the example files contain configuration only. Configure the GitHub Actions `AZURE_CLIENT_ID`, `AZURE_TENANT_ID` and `AZURE_SUBSCRIPTION_ID` separately as repository secrets.

## 8. Deployment Responsibilities

The project maintains a clear separation between infrastructure provisioning and application deployment.

| Responsibility | Tool |
|---|---|
| Provision Azure infrastructure | Terraform |
| Manage Terraform state | Azure Blob Storage |
| Configure identities and RBAC | Terraform |
| Run application tests | GitHub Actions |
| Build Docker images | GitHub Actions |
| Publish images to ACR | GitHub Actions |
| Deploy application updates | GitHub Actions |
| Pull images and run containers | Azure Container Apps |
| Access application documents | Azure Blob Storage |

This separation allows infrastructure changes and application releases to be managed independently.

## 9. Supporting Documentation

The following documents provide additional technical details and implementation instructions:

- [Infrastructure Architecture](documentation/architecture.md) – Explains the infrastructure components and their relationships.
- [Terraform Structure and Implementation](documentation/terraform-structure.md) – Describes the Terraform root configuration, modules and remote backend.
- [Deployment Guide](documentation/deployment-guide.md) – Covers Terraform initialization, resource imports, planning and deployment.
- [Identity and Security](documentation/identity-and-security.md) – Explains OIDC authentication, Managed Identities and Azure RBAC.

## 10. Project Outcome

This project demonstrates how Terraform can be used to manage an existing cloud application infrastructure through a modular and reusable Infrastructure as Code approach.

It establishes a clear separation between infrastructure provisioning and application delivery while implementing identity-based authentication and authorization across Azure resources.

Implementation screenshots are available in the [screenshot folder](../documentation/screenshot/).

The resulting solution provides:

- Repeatable infrastructure provisioning.
- Reusable Terraform modules.
- Centralized remote state management.
- Secure identity and permission management.
- Separation between infrastructure and application deployment.
- Better infrastructure change tracking and maintainability.

**The final result is a more consistent, secure and maintainable approach to managing the Azure infrastructure behind the CloudDocs Document Management Portal.**