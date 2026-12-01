
1. we register the github repo

Great! ✅ The GitHub Organization ID is now configured.
app registrations: to register apps that will access azure resources. the process will grant them client id and process id.

Application (client) ID: 1ba6c0b1-692e-440d-bedc-1d2fb095c00b


Object ID: 5cf90ddf-8d6e-48c9-b07d-35feaa3f2078


2. we give it credentials 

3. we can then assign role to the acr that allows the github repo to push to it.

-----------------------------

Phase 4.2 — Create a User-Assigned Managed Identity
Before creating the Container App, we'll create an identity that allows it to pull the private Docker image from ACR.

We'll use a User-Assigned Managed Identity because it is created independently and can be reused across resources. Microsoft recommends this approach where possible for image pulls.


Why AcrPull?
- AcrPull: allows the Container App to download Docker images.
- AcrPush: allows uploading and downloading images.
Our Container App only needs AcrPull. GitHub Actions already has AcrPush.


-------------------



Phase 4.4 — Create the Container Apps Environment
The Container Apps Environment is the hosting boundary for your Container Apps. It provides shared networking, logging, and infrastructure for the applications running inside it.

We'll create the environment before creating the actual CloudDocs application.



-------------------------------------

Yes, that's correct. Your understanding is almost perfect. The two identities have separate responsibilities:

1\. `github-clouddocs-cicd`**&#x20;— CI/CD identity**

- GitHub Actions authenticates to Azure using OIDC.
- Has `AcrPush` permission on ACR.
- Pushes new Docker images to `awudi18acr.azurecr.io`.
- Will also need permission to update the Azure Container App during the CD stage.

2\. `clouddocs-acr-identity`**&#x20;— Container App runtime identity**

- Has `AcrPull` permission on ACR.
- Allows Azure Container Apps to pull the Docker image from ACR.
- Is attached to the Container App and used for image-pull authentication.

**The workflow looks like this:**

**GitHub Actions**

Builds and tests the application

github-clouddocs-cicd

AcrPush

**Azure Container Registry (ACR)**

Stores Docker images

AcrPull

**Azure Container Apps**

clouddocs-acr-identity

Pulls the image and runs the container

One additional responsibility: `github-clouddocs-cicd` will use its Container Apps Contributor permission to tell Azure Container Apps which new image to deploy.

**In short:** GitHub Actions builds and publishes; Azure Container Apps pulls and runs. The identities keep those responsibilities separate.

-------------------------------



## **Project 05 – CloudDocs: Identity and Deployment Workflow**



### **2. Why do we need two identities?**

`github-clouddocs-cicd`

- Used by GitHub Actions, which runs outside Azure.
- Authenticates using OpenID Connect (OIDC).
- Does not require a stored client secret.
- Has permission to push images and update the Container App configuration.

`clouddocs-acr-identity`

- Attached to the Azure Container App.
- Used by Azure Container Apps for image-pull authentication.
- Allows the platform to pull images from ACR.
- Does not need deployment permissions.

We separate them following the **principle of least privilege**.

### **How GitHub Actions updates Azure Container Apps**

1. GitHub Actions builds a new Docker image and pushes it to Azure Container Registry (ACR).
2. GitHub Actions tells Azure Container Apps:

   **"I have pushed a new image to ACR. Here is the exact image name and tag. Please deploy this version."**
3. For example, it provides this image reference:
   ```
   awudi18acr.azurecr.io/clouddocs:def456
   ```
4. Azure Container Apps updates its image configuration and uses `clouddocs-acr-identity` (with `AcrPull` permission) to pull the specified image from ACR.
5. Azure Container Apps starts the updated container using the new image.

**In short:**

- GitHub Actions tells Azure *which image to deploy*.
- Azure Container Apps pulls and runs that image.

### **Interview explanation**

You can explain the architecture like this:

> I implemented a CI/CD pipeline using GitHub Actions and Azure Container Apps. GitHub Actions authenticates to Azure through OIDC using a dedicated service principal. It builds and pushes Docker images to Azure Container Registry and updates the Container App with the new image tag. The Container App uses a separate user-assigned managed identity with AcrPull permission to authenticate to ACR and retrieve the new image. This separation follows the principle of least privilege and avoids sharing deployment credentials with the application runtime.

**Our next step:** Assign `Container Apps Contributor` to `github-clouddocs-cicd` at the `clouddocs-app` resource scope, then update the GitHub Actions workflow to implement continuous deployment.



------------------------------------------------------
Great. Let's continue with **Phase 5 – Continuous Deployment (CD)**.

### **Step 5.1 – Assign deployment permissions to GitHub Actions**

We need to give `github-clouddocs-cicd` permission to update `clouddocs-app`.

1. Open the Azure Portal.
2. Navigate to **Container Apps → clouddocs-app**.
3. Select **Access control (IAM)**.
4. Click **Add → Add role assignment**.
5. Search for and select **Container Apps Contributor**.
6. Click **Next**.
7. Under **Members**, choose **User, group, or service principal**.
8. Click **Select members**.
9. Search for `github-clouddocs-cicd` and select it.
10. Click **Review + assign**.

Scope: the individual Container App, not the entire subscription.

**Important:** Select `github-clouddocs-cicd`, not `clouddocs-acr-identity`.

Let me know when the role assignment is complete. Then we'll update the GitHub Actions workflow.





------------------------------------------------------------

https://youtube.com/shorts/RtatF6DAsFs?si=L_tOC6HdaHJqk1GK



