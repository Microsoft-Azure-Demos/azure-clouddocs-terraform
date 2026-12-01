## 7. CI/CD Architecture – GitHub Actions

This project implements a Continuous Integration and Continuous Deployment (CI/CD) pipeline using **GitHub Actions**, **Azure Container Registry (ACR)** and **Azure Container Apps**.

The pipeline automates application testing, Docker image creation, image publishing and deployment.

The application uses **Azure Blob Storage** for persistent document storage, with Microsoft Entra ID and Managed Identity providing secure, passwordless authentication.

### 7.1 Deployment Workflow

The pipeline is triggered by:
- Pushes to the `main` branch.
- Pull requests targeting the `main` branch.

For pull requests, the pipeline runs tests and builds the Docker image. For pushes to `main`, it additionally authenticates to Azure, pushes the image to ACR and deploys the updated application to Azure Container Apps.

**Pipeline execution sequence:**

1. **Checkout:** Download the repository source code.
2. **Set up Python:** Configure Python 3.12 and install dependencies.
3. **Testing:** Execute automated application tests using pytest.
4. **Docker Build:** Build the application image using the Dockerfile.
5. **Azure Authentication:** Authenticate to Azure using GitHub OpenID Connect (OIDC).
6. **ACR Authentication:** Authenticate Docker to Azure Container Registry.
7. **Image Publishing:** Tag and push the Docker image to ACR using the Git commit SHA.
8. **Deployment:** Update the existing Azure Container App with the newly published image reference.
9. **Container Startup:** Azure Container Apps pulls the new image from ACR and starts the updated application.

### 7.2 Image Versioning

Docker images are tagged using the Git commit SHA rather than the mutable `latest` tag.

Example:

`awudi18acr.azurecr.io/clouddocs:<GITHUB_COMMIT_SHA>`

This provides traceability between application source code, Docker images and deployed versions.

### 7.3 CI/CD Authentication

GitHub Actions authenticates to Azure using **OpenID Connect (OIDC)**.

This approach avoids storing long-lived Azure client secrets in GitHub repository secrets. Instead, GitHub exchanges a short-lived OIDC token for an Azure access token using a federated credential configured in Microsoft Entra ID.

### 7.4 Identity Management and Role-Based Access Control (RBAC)

The deployment and application architecture uses two identities to authenticate to Azure and access Azure services.

This separation follows the **Principle of Least Privilege**, ensuring that each identity has only the permissions required for its responsibilities.

#### A. GitHub Actions Identity – `github-clouddocs-cicd`

**Identity type:** Microsoft Entra ID application / service principal

**Purpose:** Enables GitHub Actions to authenticate to Azure and perform CI/CD operations.

Authentication is implemented using OIDC with a federated credential. No client secret is required.

Assigned permissions:

| Azure Role | Scope | Purpose |
|---|---|---|
| AcrPush | Azure Container Registry (`awudi18acr`) | Allows GitHub Actions to push Docker images to ACR. |
| Container Apps Contributor | Container App (`clouddocs-app`) | Allows GitHub Actions to update the Container App configuration and deploy new image versions. |

#### B. Container App Identity – `clouddocs-acr-identity`

**Identity type:** User-assigned managed identity

**Purpose:** Enables Azure Container Apps to authenticate to ACR and Azure Blob Storage without storing credentials in the application.

Assigned permissions:

| Azure Role | Scope | Purpose |
|---|---|---|
| AcrPull | Azure Container Registry (`awudi18acr`) | Allows Azure Container Apps to pull Docker images from ACR. |
| Storage Blob Data Contributor | Storage Account (`gamorcicd`) | Allows the application to list, upload, download and delete documents in Blob Storage. |

This identity is attached to the Container App and selected through the `AZURE_CLIENT_ID` environment variable.

#### C. Separation of Responsibilities

The two identities have distinct responsibilities:

| Operation | Identity Used |
|---|---|
| GitHub Actions authenticates to Azure | `github-clouddocs-cicd` |
| Push Docker image to ACR | `github-clouddocs-cicd` |
| Update Azure Container App image reference | `github-clouddocs-cicd` |
| Pull Docker image from ACR | `clouddocs-acr-identity` |
| Access Azure Blob Storage | `clouddocs-acr-identity` |
| Run the container | Azure Container Apps platform |

**Important distinction:**

GitHub Actions tells Azure Container Apps which image version to deploy. Azure Container Apps uses its managed identity to authenticate to ACR, pull that image and run the updated container.

The Flask application also uses the managed identity to access Azure Blob Storage at runtime.

### 7.5 Application Storage Architecture – Azure Blob Storage

The application uses **Azure Blob Storage** as its persistent document storage backend.

Originally, uploaded documents were stored in the container's local filesystem (`/tmp/documents`). This approach is unsuitable for persistent application data because container filesystems are ephemeral and can be lost when containers restart or new revisions are deployed.

The application was therefore updated to use Azure Blob Storage.

#### A. Storage Configuration

| Setting | Configuration |
|---|---|
| Storage Account | `gamorcicd` |
| Account kind | StorageV2 (General Purpose v2) |
| Performance | Standard |
| Replication | RA-GRS |
| Region | Germany West Central |
| Blob container | `documents` |
| Anonymous access | Private |

The private Blob container prevents anonymous public access to uploaded documents.

#### B. Application Integration

The Flask application uses the Azure Python SDK:

- `azure-storage-blob` – Provides Blob Storage operations.
- `azure-identity` – Provides authentication through `DefaultAzureCredential`.

The application uses the following environment variables:

| Environment Variable | Purpose |
|---|---|
| `AZURE_STORAGE_ACCOUNT_NAME` | Identifies the Azure Storage Account. |
| `AZURE_STORAGE_CONTAINER_NAME` | Identifies the Blob container (`documents`). |
| `AZURE_CLIENT_ID` | Selects the user-assigned managed identity in Azure Container Apps. |

The application uses `DefaultAzureCredential` to authenticate without storing storage account keys or passwords.

#### C. Document Operations

The Flask application performs the following operations against Azure Blob Storage:

| Application Feature | Azure Blob Storage Operation |
|---|---|
| Upload document | `upload_blob()` |
| List documents | `list_blobs()` |
| Download document | `download_blob()` |
| Delete document | `delete_blob()` |

The Blob container is the source of truth for the document list. Uploaded documents are stored independently of the application container's lifecycle.

#### D. Authentication in Different Environments

The application uses different authentication mechanisms depending on where it runs.

| Environment | Authentication Method | Identity |
|---|---|---|
| Local development | Azure CLI authentication | Developer's Azure account |
| Azure Container Apps | User-assigned Managed Identity | `clouddocs-acr-identity` |

For local development, `DefaultAzureCredential` uses the developer's Azure CLI login (`az login`). The developer's account requires the `Storage Blob Data Contributor` role.

In Azure Container Apps, the SDK uses the configured user-assigned managed identity to access Blob Storage.

This provides passwordless authentication in both environments without embedding storage account keys in application code.

#### E. End-to-End Document Storage Flow

1. A user uploads a document through the Flask web interface.
2. The Flask application receives the uploaded file.
3. The application authenticates to Azure using `DefaultAzureCredential`.
4. The user-assigned managed identity provides access to Azure Blob Storage.
5. The document is uploaded to the private `documents` container.
6. Subsequent list, download and delete operations are performed directly against Blob Storage.

Because documents are stored in Azure Blob Storage rather than the container's local filesystem, they remain available across application restarts and deployments.

### 7.6 Deployment Verification

After a successful GitHub Actions workflow execution, the deployment can be verified using GitHub Actions and the Azure Portal.

#### A. GitHub Actions

Navigate to the repository's **Actions** tab and inspect the latest workflow run.

The following steps should complete successfully:

- Python tests
- Docker image build
- Azure OIDC authentication
- ACR authentication
- Docker image push
- Azure Container Apps deployment

#### B. Azure Container Registry

Navigate to:

**Azure Portal → Container Registries → awudi18acr → Repositories → clouddocs**

Verify that the newly pushed image exists.

Each image is tagged with its corresponding Git commit SHA.

#### C. Azure Container Apps

Navigate to:

**Azure Portal → Container Apps → clouddocs-app**

Verify:

- Application status is Running.
- The latest deployment has created or updated the expected revision, depending on revision mode.
- The active revision is using the newly deployed image tag.
- The user-assigned managed identity `clouddocs-acr-identity` is attached.
- The application endpoint is accessible.

#### D. Azure Blob Storage

Navigate to:

**Azure Portal → Storage Accounts → gamorcicd → Containers → documents**

Verify that uploaded documents appear in the Blob container.

Test the following application operations:

- Upload a document.
- List available documents.
- Download an uploaded document.
- Delete a document.
- Restart or redeploy the application and verify that previously uploaded documents remain available.

#### E. Application Health Check

Open the health endpoint:

`https://clouddocs-app.whiterock-f5d6a3c6.germanywestcentral.azurecontainerapps.io/health`

Expected response:

```json
{
  "status": "healthy"
}
```

The application can also be accessed through its public endpoint:

`https://clouddocs-app.whiterock-f5d6a3c6.germanywestcentral.azurecontainerapps.io/`

### 7.7 Troubleshooting

| Issue | Possible Cause | Resolution |
|---|---|---|
| Azure OIDC authentication fails | Incorrect federated credential configuration | Verify issuer, subject and audience in Microsoft Entra ID. |
| ACR authentication fails | Missing or incorrect AcrPush permission | Verify the GitHub Actions service principal's RBAC assignment on ACR. |
| Docker image push fails | Incorrect registry name or image tag | Verify the ACR login server and image reference. |
| Container App not found | Incorrect resource group, subscription or app name | Verify the Azure resource details and GitHub workflow parameters. |
| Container App deployment fails | Insufficient Azure permissions | Verify Container Apps Contributor assignment and any additional required read permissions. |
| Container fails to start | Image-pull failure or application configuration issue | Inspect Container App revision logs, registry authentication and container startup logs. |
| Blob Storage authentication fails | Incorrect Managed Identity configuration | Verify that `clouddocs-acr-identity` is attached and `AZURE_CLIENT_ID` contains its client ID. |
| Blob Storage authorization fails | Missing or incorrect data-plane RBAC permission | Verify Storage Blob Data Contributor assignment on the Storage Account. |
| Local Blob Storage access fails | Developer account lacks data-plane permissions | Assign Storage Blob Data Contributor to the Azure CLI account and refresh authentication. |
| Blob Storage request authentication fails | Local machine clock is not synchronized | Synchronize Windows date and time. |
| Application cannot find uploaded documents | Incorrect Storage Account or container configuration | Verify `AZURE_STORAGE_ACCOUNT_NAME` and `AZURE_STORAGE_CONTAINER_NAME`. |

**Note:** A successful GitHub Actions run confirms that the deployment command completed successfully. Application health and Blob Storage functionality should still be verified independently.

## 8. Terraform Infrastructure

The Terraform configuration under `iac-terraform/` creates all CloudDocs infrastructure: the resource group, private document storage, Azure Container Registry, Log Analytics, Container Apps Environment, user-assigned managed identity, Container App, and scoped RBAC assignments. It also creates the GitHub Actions Microsoft Entra application and federated OIDC credential. GitHub Actions remains responsible for publishing and deploying application image versions; Terraform ignores later image changes.

The existing ACR is in the separate `acr_rg` resource group. Terraform reads that resource group's location and manages the registry there rather than placing it in the application resource group.

### 8.1 Remote State Bootstrap

The `remote-backend/` configuration creates the dedicated state resource group, storage account, and private state container using the values in `remote-backend/terraform.tfvars`. It uses local state because it is responsible for creating the remote backend. If these Azure resources already exist, import them into this configuration before planning rather than trying to create duplicates.

From the repository root:

```powershell
Set-Location iac-terraform/remote-backend
terraform init
terraform validate
terraform plan -var-file=terraform.tfvars
```

If the backend resources already exist, import them before planning:

```powershell
$subscriptionId = "<subscription-id>"
terraform import azurerm_resource_group.this "/subscriptions/$subscriptionId/resourceGroups/remote-backend"
terraform import azurerm_storage_account.this "/subscriptions/$subscriptionId/resourceGroups/remote-backend/providers/Microsoft.Storage/storageAccounts/gamorremotebackend"
terraform import azurerm_storage_container.this "/subscriptions/$subscriptionId/resourceGroups/remote-backend/providers/Microsoft.Storage/storageAccounts/gamorremotebackend/blobServices/default/containers/project6-tfstate-container"
```

Review the plan before applying it. Keep the bootstrap state file secure and do not commit it.

### 8.2 Configure and Deploy CloudDocs

Initialize and validate the dev backend:

```powershell
Set-Location ../dev
terraform init -backend-config=backend.hcl
terraform validate
```

Import the existing registry before planning:

```powershell
$subscriptionId = "<subscription-id>"
terraform import module.container_registry.azurerm_container_registry.this "/subscriptions/$subscriptionId/resourceGroups/acr_rg/providers/Microsoft.ContainerRegistry/registries/awudi18acr"
```

Review and apply the infrastructure:

```powershell
terraform plan -var-file=terraform.tfvars -out=tfplan
terraform apply tfplan
terraform output github_actions_client_id
terraform output github_actions_tenant_id
terraform output azure_subscription_id
```

Create the three corresponding GitHub Actions repository secrets: `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, and `AZURE_SUBSCRIPTION_ID`. The repository name, immutable owner/repository IDs, and branch for the federated credential are configured in `dev/terraform.tfvars` to match GitHub's OIDC subject; no client secret is stored.

---

**End of CI/CD and Application Storage Architecture section.**