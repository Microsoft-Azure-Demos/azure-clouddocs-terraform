# Deployment Guide

## 1. Overview

This guide explains how to initialize Terraform, configure the remote state backend, provision Azure infrastructure, and deploy the CloudDocs application.

The deployment process consists of two separate workflows:

1. **Infrastructure deployment:** Terraform provisions and manages the Azure resources.
2. **Application deployment:** GitHub Actions tests, builds, publishes, and deploys application updates.

## 2. Prerequisites

Before starting, make sure the following tools and accounts are available:

| Requirement | Purpose |
|---|---|
| Azure Subscription | Provides access to Azure resources. |
| Azure CLI | Authenticates with Azure and manages resources. |
| Terraform | Provisions and manages infrastructure. |
| Git | Manages source code and version control. |
| GitHub Repository | Hosts application code and deployment workflows. |
| Docker | Builds and tests container images locally. |
| Python | Runs the application and its automated tests. |
| Visual Studio Code | Development and Terraform configuration. |

## 3. Authenticate to Azure

Open PowerShell and authenticate using Azure CLI:

```powershell
az login
```

Check the active subscription:

```powershell
az account show
```

If necessary, select the correct subscription:

```powershell
az account set --subscription "<subscription-id>"
```

## 4. Configure the Terraform Remote Backend

The remote backend stores Terraform state in Azure Blob Storage.

The backend infrastructure is managed separately from the main application infrastructure.

Navigate to the backend directory:

```powershell
cd iac-terraform/remote-backend
```

Initialize Terraform:

```powershell
terraform init
```

Validate the configuration:

```powershell
terraform validate
```

Review the planned infrastructure changes:

```powershell
terraform plan -var-file="terraform.tfvars"
```

Apply the configuration when the plan is correct:

```powershell
terraform apply -var-file="terraform.tfvars"
```

If the backend resources already exist in Azure, import them into Terraform state instead of attempting to create duplicate resources.

## 5. Initialize the Main Terraform Configuration

Navigate to the development environment:

```powershell
cd ../dev
```

Initialize Terraform using the remote backend configuration:

```powershell
terraform init -backend-config="backend.hcl"
```

Validate the Terraform configuration:

```powershell
terraform validate
```

### 5.1 Configure GitHub Repository Identifiers

The Terraform configuration requires the GitHub owner ID and repository ID to configure the federated identity credential for GitHub Actions.

These identifiers can be retrieved using the GitHub REST API with PowerShell.

Replace the placeholders with your GitHub username or organization and repository name:

```powershell
$owner = "YOUR_GITHUB_USERNAME_OR_ORGANIZATION"
$repo  = "YOUR_REPOSITORY_NAME"

$repoInfo = Invoke-RestMethod -Uri "https://api.github.com/repos/$owner/$repo"

# Display the identifiers
Write-Host "Repository Owner ID: $($repoInfo.owner.id)"
Write-Host "Repository ID:       $($repoInfo.id)"
```

Use the returned values in `iac-terraform/dev/terraform.tfvars`:

```hcl
repository_owner_id = "YOUR_OWNER_ID"
repository_id       = "YOUR_REPOSITORY_ID"
```

**Purpose of each identifier:**

- `repository_owner_id`: Numeric ID of the GitHub user or organization that owns the repository.
- `repository_id`: Unique numeric ID of the GitHub repository.

These identifiers help bind the federated identity credential to the intended GitHub repository.

**Note:** Keep the actual `terraform.tfvars` file out of public version control if it contains sensitive configuration values.

Review the infrastructure deployment plan:

```powershell
terraform plan -var-file="terraform.tfvars"
```

## 6. Import Existing Azure Resources

Some Azure resources may already exist before Terraform starts managing them.

Instead of recreating existing resources, import them into the Terraform state.

For example, the existing Azure Container Registry can be imported using:

```powershell
terraform import module.container_registry.azurerm_container_registry.this "<azure-container-registry-resource-id>"
```

The resource ID can be retrieved using Azure CLI:

```powershell
az acr show --name "<registry-name>" --query id -o tsv
```

After importing, run another Terraform plan and review the differences between the existing Azure configuration and the Terraform configuration.

## 7. Provision Azure Infrastructure

Create a Terraform execution plan:

```powershell
terraform plan -var-file="terraform.tfvars" -out="tfplan"
```

Review the plan before applying it.

Apply the saved plan:

```powershell
terraform apply tfplan
```

Terraform provisions or updates the resources defined in the configuration.

## 8. Retrieve Deployment Outputs

After a successful deployment, retrieve the Terraform outputs:

```powershell
terraform output
```

For the GitHub Actions authentication configuration, retrieve the relevant outputs:

```powershell
terraform output github_actions_client_id
terraform output github_actions_tenant_id
terraform output azure_subscription_id
```

These values are used to configure GitHub repository secrets.

## 9. Configure GitHub Actions Secrets

Navigate to:

**GitHub Repository → Settings → Secrets and variables → Actions**

Configure the following repository secrets:

| Secret | Purpose |
|---|---|
| `AZURE_CLIENT_ID` | Identifies the GitHub Actions application registration. |
| `AZURE_TENANT_ID` | Identifies the Microsoft Entra ID tenant. |
| `AZURE_SUBSCRIPTION_ID` | Identifies the Azure subscription. |

The workflow uses these values to authenticate to Azure through OpenID Connect.

No long-lived Azure client secret is required.

The repository and branch must also match the federated identity credential configuration.

## 10. Application Deployment with GitHub Actions

Once the infrastructure and GitHub authentication are configured, application deployment is handled by GitHub Actions.

The workflow is triggered by:

- Pushes to the `main` branch.
- Pull requests targeting the `main` branch.

The deployment workflow performs the following operations:

1. Checks out the application source code.
2. Installs the required Python dependencies.
3. Runs automated application tests.
4. Builds the Docker image.
5. Authenticates to Azure using OpenID Connect.
6. Authenticates to Azure Container Registry.
7. Pushes the Docker image using a unique Git commit identifier.
8. Updates the Azure Container App with the new image version.

Example image reference:

```text
awudi18acr.azurecr.io/clouddocs:<git-commit-sha>
```

## 11. Verify the Deployment

After deployment, verify the following:

### GitHub Actions

Check that the workflow completed successfully in the GitHub Actions tab.

### Azure Container Registry

Verify that the new Docker image exists in the `clouddocs` repository.

### Azure Container Apps

Check that the CloudDocs Container App has started successfully with the updated image.

### Application

Open the application URL and verify that the document portal is accessible.

Test the following functionality:

- Upload a document.
- View the available documents.
- Download a document.
- Delete a document.
- Check the application health endpoint.

### Azure Blob Storage

Verify that uploaded documents appear in the private `documents` container.

## 12. Important Deployment Considerations

- Do not recreate existing resources without checking whether they contain important data.
- Import existing resources into Terraform state when appropriate.
- Review Terraform plans before applying changes.
- Protect Terraform state files and never commit them to GitHub.
- Keep the remote backend separate from the infrastructure it manages.
- Use GitHub OpenID Connect rather than storing long-lived Azure credentials.
- Keep infrastructure deployment separate from application image releases.

## 13. Cleanup and Resource Deletion

Terraform can also be used to remove resources that are no longer required.

Before destroying infrastructure:

```powershell
terraform plan -destroy -var-file="terraform.tfvars"
```

Review the proposed deletions carefully.

Only proceed if you have confirmed that the resources and their associated data are safe to remove.

**Warning:** Destroying storage accounts, registries, or other resources can result in permanent data loss. Protect persistent application documents and Terraform state.