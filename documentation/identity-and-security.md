# Identity and Security

## 1. Overview

The CloudDocs project uses Microsoft Entra ID, OpenID Connect (OIDC), Managed Identities, and Azure Role-Based Access Control (RBAC) to secure access to Azure resources.

Two separate identities are used for different purposes:

1. **GitHub Actions Identity:** Allows GitHub Actions to authenticate to Azure and deploy application updates.
2. **Container App Managed Identity:** Allows the running application to access Azure resources securely.

Separating these identities follows the principle of least privilege: each identity receives only the permissions required for its responsibilities.

## 2. GitHub Actions Identity

GitHub Actions needs permission to authenticate to Azure, publish Docker images, and deploy application updates.

For this purpose, the project uses a Microsoft Entra ID application registration with a federated identity credential.

### Authentication with OpenID Connect

Instead of storing a client secret in GitHub, the workflow uses OpenID Connect to authenticate to Azure.

The authentication process works as follows:

1. A developer pushes code to the GitHub repository.
2. GitHub Actions starts the deployment workflow.
3. GitHub provides a short-lived identity token.
4. Azure validates the token using the configured federated identity credential.
5. Azure grants an access token to the GitHub Actions identity.
6. The workflow can access the Azure resources permitted by its role assignments.

### GitHub Actions Permissions

The GitHub Actions identity receives the following roles:

| Azure Role | Scope | Purpose |
|---|---|---|
| AcrPush | Azure Container Registry | Allows GitHub Actions to push Docker images to the registry. |
| Container Apps Contributor | CloudDocs Container App | Allows GitHub Actions to update the application deployment. |

The permissions are assigned at the relevant resource scopes rather than granting unnecessary access across the entire subscription.

## 3. Container App Managed Identity

The CloudDocs application needs access to Azure resources while running inside Azure Container Apps.

A user-assigned Managed Identity called `clouddocs-acr-identity` is used for this purpose.

Unlike the GitHub Actions identity, this identity belongs to the application runtime.

It allows the application platform to authenticate to Azure services without storing credentials in the application configuration.

### Managed Identity Permissions

| Azure Role | Scope | Purpose |
|---|---|---|
| AcrPull | Azure Container Registry | Allows Azure Container Apps to pull Docker images from the registry. |
| Storage Blob Data Contributor | Azure Storage Account | Allows the application to upload, list, download, and delete documents in Blob Storage. |

The Managed Identity is attached to the CloudDocs Container App.

It is also used to authenticate when the Container Apps platform retrieves private container images from Azure Container Registry.

## 4. How the Two Identities Work Together

Although both identities access Azure resources, their responsibilities are different.

```text
                         Developer
                             |
                             | Pushes code changes
                             v
                     GitHub Repository
                             |
              ---------------+---------------
              |                             |
              |                             |
              v                             v
          Terraform                  GitHub Actions
              |                             |
              |                             | Triggers workflow
              |                             v
              |                       Run Application Tests
              |                             |
              |                             | If tests pass
              |                             v
              |                       Build Docker Image
              |                             |
              |                             | Authenticate to Azure
              |                             | using OpenID Connect
              |                             v
              |                       Push Docker Image
              |                             |
              |                             v
              |                    Azure Container Registry
              |                             |
              |                             | Stores versioned image
              |                             |
              |                             | GitHub Actions updates
              |                             | the image reference
              |                             v
              |                     CloudDocs Container App
              |                             ^
              |                             |
              |                     Pulls image using
              |                     Managed Identity
              |                             |
              |                             |
              v                             |
      Azure Infrastructure                  |
              |                             |
      -------------------------             |
      |           |           |             |
      v           v           v             |
 Resource     Networking   Log Analytics    |
   Group                                    |
      |                                     |
      |                                     |
      v                                     |
 Container Apps Environment                 |
      |                                     |
      | Hosts                               |
      v                                     |
 CloudDocs Container App -------------------
      |
      | Uses Managed Identity
      v
 User-Assigned Managed Identity
      |
      |---------------------------|
      |                           |
      | AcrPull                   | Storage Blob Data Contributor
      v                           v
 Azure Container Registry    Azure Storage Account
                                  |
                                  | Stores uploaded documents
                                  v
                           Private Documents Container


                  TERRAFORM REMOTE STATE
                           |
                           | Terraform reads and writes
                           | infrastructure state
                           v
                    Azure Blob Storage
                           |
                           v
                     State File
```

### Example deployment

Suppose a developer changes the CloudDocs application and pushes the changes to GitHub.

1. GitHub Actions builds a new Docker image.
2. The GitHub Actions identity authenticates to Azure using OpenID Connect.
3. GitHub Actions pushes the image to Azure Container Registry.
4. GitHub Actions updates the CloudDocs Container App with the new image version.
5. The Container App uses its Managed Identity to authenticate to Azure Container Registry and pull the image.
6. The application starts with the updated image.
7. The application uses the same Managed Identity to access document storage.

## 5. Principle of Least Privilege

The project separates deployment permissions from application runtime permissions.

| Identity | Responsibility | Main Permissions |
|---|---|---|
| GitHub Actions Identity | Builds, publishes, and deploys application updates | AcrPush, Container Apps Contributor |
| Container App Managed Identity | Pulls images and accesses application documents | AcrPull, Storage Blob Data Contributor |

This separation provides several security benefits:

- No long-lived Azure client secret is required in GitHub Actions.
- The application does not need GitHub deployment credentials.
- Each identity receives only the permissions it needs.
- Access is controlled through Azure Role-Based Access Control.
- Authentication and authorization are managed through Microsoft Entra ID and Azure.

## 6. Security Summary

The project uses separate identities for infrastructure deployment, application delivery, and application runtime access.

GitHub Actions authenticates to Azure through OpenID Connect, while the CloudDocs application uses a user-assigned Managed Identity to access Azure resources.

This approach reduces credential management, limits unnecessary access, and provides a more secure deployment architecture.