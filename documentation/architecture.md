# Architecture – Azure CloudDocs Infrastructure

## 1. Overview

This project uses **Terraform** to provision and manage the Azure infrastructure required by the CloudDocs Document Management Portal.

The application was developed and deployed in Project 05. This project focuses on managing its underlying infrastructure through Infrastructure as Code (IaC).

The solution separates infrastructure provisioning from application deployment:

- **Terraform:** Provisions and manages Azure resources, identities, permissions and networking.
- **GitHub Actions:** Tests the application, builds Docker images, pushes them to Azure Container Registry and deploys updates to Azure Container Apps.
- **Azure Managed Identity:** Allows the running application to access Azure resources without storing credentials in the application.

## 2. High-Level Architecture

The following diagram illustrates the relationship between the developer, GitHub Actions, Terraform and Azure infrastructure.

```text
                    Developer
                        |
                        |
                 Pushes code changes
                        |
                        v
                 GitHub Repository
                        |
            ---------------------------
            |                         |
            |                         |
     Terraform Changes          Application Changes
            |                         |
            v                         v
      Terraform CLI              GitHub Actions
            |                         |
      Provisions and             Runs Python Tests
      manages Azure                    |
      infrastructure             Builds Docker Image
            |                         |
            |                    Authenticates to Azure
            |                    using OpenID Connect
            |                         |
            |                    Pushes Image to
            |                    Azure Container Registry
            |                         |
            |                    Updates Container App
            |                    with New Image Tag
            |                         |
            v                         v
       Azure Resources          Azure Container Apps
            |                         |
            |                  Pulls Image using
            |                  Managed Identity
            |                         |
            |                  Starts Application
            |                         |
            |                  Runs CloudDocs Portal
            |                         |
            |                  Accesses Documents in
            |                  Azure Blob Storage
            |
            v
   Azure Blob Storage
   (Terraform Remote State)
```

## 3. Azure Infrastructure Components

Terraform manages the following infrastructure components:

| Component | Purpose |
|---|---|
| Resource Group | Organizes the application resources. |
| Azure Container Registry | Stores Docker images used by the application. |
| Storage Account | Stores uploaded business documents in Blob Storage. |
| Networking | Defines the network infrastructure required by the application. |
| Container Apps Environment | Provides the hosting environment for containerized applications. |
| Container App | Runs the CloudDocs Document Management Portal. |
| Log Analytics | Provides a destination for application and environment logs. |
| User-assigned Managed Identity | Provides secure access to Azure resources. |
| Role Assignments | Grant identities the permissions required to perform specific operations. |
| Microsoft Entra ID Application | Provides the identity used by GitHub Actions to authenticate to Azure through OpenID Connect. |

The existing Azure Container Registry is adopted into Terraform management rather than recreated.

## 4. Application Deployment Flow

Application deployment is handled by GitHub Actions, independently of Terraform infrastructure provisioning.

The deployment process follows these steps:

1. A developer pushes application changes to the GitHub repository.
2. GitHub Actions starts the workflow.
3. Python tests are executed.
4. A Docker image is built.
5. GitHub Actions authenticates to Azure using OpenID Connect.
6. The Docker image is pushed to Azure Container Registry.
7. GitHub Actions updates the Container App with the new image version.
8. Azure Container Apps uses its managed identity to pull the image.
9. The updated container starts and serves the application.

Example image reference:

```text
awudi18acr.azurecr.io/clouddocs:<commit-sha>
```

Using the Git commit SHA as the image tag provides traceability between application code changes and deployed versions.

## 5. Identity and Access Architecture

The project uses two separate identities for different responsibilities.

### 5.1 GitHub Actions Identity

**Identity:** `github-clouddocs-cicd`

This identity is used by GitHub Actions to authenticate to Azure.

Authentication is configured using OpenID Connect (OIDC) and a federated identity credential in Microsoft Entra ID.

Permissions:

- `AcrPush` – Allows GitHub Actions to push Docker images to Azure Container Registry.
- `Container Apps Contributor` – Allows GitHub Actions to update the Container App.

### 5.2 Application Managed Identity

**Identity:** `clouddocs-acr-identity`

This user-assigned managed identity is attached to the Container App.

Permissions:

- `AcrPull` – Allows Azure Container Apps to pull Docker images from Azure Container Registry.
- `Storage Blob Data Contributor` – Allows the application to upload, download, list and delete documents in Azure Blob Storage.

Separating these identities ensures that the application runtime does not need the deployment permissions granted to GitHub Actions.

## 6. Storage Architecture

The project uses Azure Blob Storage for two separate purposes.

### 6.1 Terraform Remote State

Terraform state is stored in an Azure Storage Account and Blob container.

The remote backend allows Terraform to maintain infrastructure state centrally rather than relying on a local state file.

### 6.2 Application Document Storage

The CloudDocs application stores uploaded documents in a private Azure Blob Storage container.

The application accesses this storage through its user-assigned managed identity.

This ensures that uploaded documents remain available independently of application container restarts and deployments.

## 7. Terraform and GitHub Actions Responsibilities

The project separates infrastructure management from application delivery.

| Responsibility | Tool |
|---|---|
| Provision Azure infrastructure | Terraform |
| Manage infrastructure state | Terraform Remote Backend |
| Manage infrastructure modules | Terraform |
| Configure identity and permissions | Terraform |
| Run application tests | GitHub Actions |
| Build Docker images | GitHub Actions |
| Push images to Azure Container Registry | GitHub Actions |
| Update the Container App image | GitHub Actions |
| Pull images at runtime | Azure Container Apps using Managed Identity |
| Access application documents | CloudDocs using Managed Identity |

## 8. Architecture Benefits

- **Infrastructure as Code:** Azure infrastructure is defined and managed through version-controlled Terraform configuration.
- **Repeatability:** Infrastructure can be provisioned consistently across environments.
- **Modularity:** Reusable Terraform modules make infrastructure easier to maintain.
- **Security:** OpenID Connect and Managed Identities avoid storing long-lived Azure credentials in the application or GitHub repository.
- **Least Privilege:** Separate identities receive only the permissions required for their responsibilities.
- **Separation of Responsibilities:** Terraform manages infrastructure, while GitHub Actions manages application delivery.
- **Traceability:** Git commit-based Docker image tags help identify deployed application versions.
- **Persistent Storage:** Application documents are stored independently of the application container.
