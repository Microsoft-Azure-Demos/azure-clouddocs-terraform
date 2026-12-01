# Terraform Structure

## 1. Overview

The project uses Terraform to provision and manage the Azure infrastructure required by the CloudDocs Document Management Portal.

The Terraform configuration is organized into three main parts:

- **Remote Backend:** Creates and manages the Azure Storage infrastructure used for Terraform state storage.
- **Development Environment:** The root Terraform configuration that orchestrates the infrastructure deployment.
- **Modules:** Reusable Terraform configurations responsible for individual infrastructure components.

This structure keeps the infrastructure code organized, reusable, and easier to maintain.

## 2. Terraform Directory Structure

```text
iac-terraform/
│
├── remote-backend/
│   ├── main.tf
│   ├── providers.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── terraform.tfvars
│
├── dev/
│   ├── main.tf
│   ├── providers.tf
│   ├── versions.tf
│   ├── variables.tf
│   ├── locals.tf
│   ├── outputs.tf
│   ├── terraform.tfvars
│   └── backend.hcl
│
└── modules/
    ├── container-app/
    ├── container-app-environment/
    ├── container-registry/
    ├── managed-identity/
    ├── networking/
    ├── resource-group/
    ├── role-assignments/
    └── storage-account/
```

## 3. Root Module – Development Environment

The `dev` directory is the root module of the main infrastructure deployment.

It calls the child modules and passes the required configuration values to them.

The root module is responsible for:

- Defining the overall infrastructure configuration.
- Calling the reusable child modules.
- Passing variables between modules.
- Connecting infrastructure components together.
- Defining provider configurations.
- Managing Terraform outputs.
- Using the remote backend for state storage.

Instead of defining all Azure resources in one large configuration, the root module delegates the work to smaller modules.

## 4. Terraform Child Modules

Each child module manages a specific infrastructure component.

| Module | Responsibility |
|---|---|
| `resource-group` | Creates and manages the Azure Resource Group. |
| `container-registry` | Manages the Azure Container Registry used to store application images. |
| `storage-account` | Creates and configures Azure Storage for persistent document storage. |
| `networking` | Manages the networking resources defined for the project. |
| `managed-identity` | Creates the user-assigned Managed Identity. |
| `role-assignments` | Assigns permissions to identities at the required resource scopes. |
| `container-app-environment` | Creates the hosting environment for Azure Container Apps. |
| `container-app` | Deploys and configures the CloudDocs application. |

Each module contains its own Terraform configuration, variables, and outputs where required.

## 5. How the Modules Work Together

The root module coordinates the deployment of the infrastructure.

The general deployment relationship is:

1. Create or reference the Resource Group.
2. Configure networking resources.
3. Create or manage Azure Container Registry.
4. Create Azure Storage Account and document storage.
5. Create Log Analytics integration and Container Apps Environment.
6. Create the Managed Identity.
7. Assign the required permissions.
8. Deploy the CloudDocs Container App.

Terraform uses resource dependencies and module references to determine the appropriate deployment order.

## 6. Remote Backend

Terraform state is stored remotely in Azure Blob Storage.

The remote backend allows Terraform state to persist independently of the local workstation and provides a centralized location for infrastructure state management.

The backend infrastructure is managed separately through the `remote-backend` directory.

This separation is important because the storage resources required to hold Terraform state must exist before the main infrastructure deployment can use them.

### Backend Components

| Component | Purpose |
|---|---|
| Resource Group | Contains the backend storage infrastructure. |
| Storage Account | Provides Azure Blob Storage for state storage. |
| Blob Container | Stores the Terraform state file. |

## 7. Infrastructure as Code Benefits

This Terraform structure provides several benefits:

- **Modularity:** Infrastructure is divided into smaller components.
- **Reusability:** Modules can be reused in other environments or projects.
- **Maintainability:** Changes can be made to individual modules without managing one large configuration.
- **Consistency:** Terraform deploys infrastructure based on version-controlled configuration.
- **Repeatability:** Infrastructure can be provisioned again using the same configuration.
- **State management:** Remote state helps track the resources Terraform manages.
- **Separation of concerns:** Infrastructure provisioning is separate from application build and deployment.

## 8. Infrastructure and Application Deployment Separation

Terraform manages the Azure infrastructure, while GitHub Actions manages application releases.

Terraform is responsible for infrastructure resources, configuration, identity, networking, storage, and permissions.

GitHub Actions is responsible for testing the application, building Docker images, pushing images to Azure Container Registry, and deploying updated versions to Azure Container Apps.

This separation avoids using Terraform for routine application image releases and allows both workflows to operate independently.