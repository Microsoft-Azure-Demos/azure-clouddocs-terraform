## **Project 05 – Business Use Case**

# **Automated CI/CD for a Document Management Portal**

### **1. Business scenario**

A small company uses an internal Document Portal to manage and share business documents. Employees can upload, view, and download documents through a web application.

The application is maintained by a development team. Whenever developers introduce new features, fix bugs, or update the application, the changes must be tested and deployed.

Initially, deployments are performed manually. A developer tests the application, builds a Docker image, pushes it to a container registry, and deploys it to the Azure environment. This process is time-consuming, prone to human error, and difficult to reproduce consistently.

As the application evolves, the company wants a reliable and automated deployment process.

[Office Manager Guides Diverse Team Working Together](https://images.openai.com/static-rsc-4/wMnnD7cyCXyp1LCIk4ZpwulU3qU-Hr4yEO0S2wRArrJh2EmN435G0rgYN-41lgmdgTScNWhT1zlULfjBcuHWyXUYchwU_Pfp8IqygqARyxuL7OV1KnL9sB4eyEkaotjQRIDoyWygpQ1iAjk2eb-k7ek3vG_-55yrSTNFt8aFRsNe4KxkDglk2-Vr1ZyNF1Ub?purpose=inline)

[Woman And Colleague Discuss Secure Document System Using Laptop](https://images.openai.com/static-rsc-4/OhUYOR6B5j4olNr-N5lCvyQ9pIhZd5CFIrYUBnWgVkULxrehsQlTo9fvXbTFARQKHXp6gho048X1bCG8aMxJ8NU2TpKhZHNOjmvYI4rzsikZKnrnH0uc_R5mmZIokfljXvpb93XxOMEV1xcjgBrEgldQvN2p_kJdrYQuH4HE--30SsjgJqQOE1ZqWX2MPPhe?purpose=inline)

[Businessman using a computer to document management concept, online documentation database and digital file storage system software, records keeping, database technology, file access, doc sharing.](https://images.openai.com/static-rsc-4/fwun9gVb3XU9s9ZnPETq9LR6OFEXEr_9X4H7q0BrQ689SjqqjvaoEM9i7QL6DozEbB7x5v23BAahcNKiYiFR_yuK_E4oQCqaJE3KVmiXO6ZYCA7WogaI35-yLHDBzpdaRtDt8OS2IgieHxfTL6x0N4QtzIZKookBjxFacCbcSpFK1BG7r7psuJ2T3sRGPz5M?purpose=inline)

9

### **2. Business problem**

The existing manual deployment process presents several challenges:

- **Manual deployment steps:** Developers must execute multiple steps every time a new version is released.
- **Human error:** Incorrect commands, configuration mistakes, or wrong image versions can lead to failed deployments.
- **Inconsistent testing:** Application changes may be deployed without a consistent automated test process.
- **Slow release cycles:** Manual testing and deployment delay the delivery of new features and bug fixes.
- **Limited traceability:** It can be difficult to identify which source code version is currently running.
- **Deployment risk:** A faulty release can make the application unavailable or introduce bugs for users.

### **3. Proposed solution**

Implement an automated CI/CD pipeline using GitHub Actions to build, test, package, and deploy the Document Portal application to Microsoft Azure.

The infrastructure is provisioned using Terraform, and GitHub Actions authenticates securely to Azure using OpenID Connect (OIDC).

[Platform Engineering: Pengertian, Fungsi & Kegunaannya Untuk Developer Indonesia! - CODEPOLITAN](https://images.openai.com/static-rsc-4/VsXAnAz-met0shxJcwe9e3vfXOoIw9YGW1ZbKUU3oChUtcDW51CuqFydT3E7924LXWBq1NDErbHy5ef3WHQ-FE5DIq4_teIET1ix9Ko8s5nsdq8_1_l-Slfj3g14ov6D63JbnNhfvKvrtpvFGEABgIcTAGuD5DOA8POQjHxcXqE?purpose=inline)

[Quality Engineering: DevOps](https://images.openai.com/static-rsc-4/s97yMFvVIi-jpfn0HKh8xBZTQ61TF7Z-uw3A2R5oOF34jDITx_1_pvJjCWPeN_xk0qdRtLZfy3hlVhgpSu-uNVplpDzu86uRJ181QY8X5KfOfiGfmwkW8IFsz5twEoAKM7RHebbiGInDb11XqtFUdCn8IN5HPBmroB_JdrHWCUo?purpose=inline)

[How To Build A Web Application in AKS Using CI/CD? | by Asai Thambi | AZURE HUB | Medium](https://images.openai.com/static-rsc-4/m0Cbt2Ui-7KHn8aBBvwhenV9r_dVkccQozde0ppJDFg8L8vw5qBJ4PcaWjka9E3AD9cypxgmscRhL2E5Nik-XEjTrqScPisPYUDSPtB6DNSfGnUIjQU76eu3g4__JKTgm2fGcid7qNIqNBWu_LJXexDXMpEeB4wqlMTL-f7v4gQ?purpose=inline)

7

The automated workflow will:

1. Detect code changes pushed to the GitHub repository.
2. Run automated tests and code validation.
3. Build a Docker image of the application.
4. Tag the image with a unique version or Git commit SHA.
5. Push the image to Azure Container Registry.
6. Deploy the new version to Azure Container Apps.
7. Perform health checks to verify the deployment.
8. Provide the ability to roll back to a previous working version if deployment fails.

### **4. Business benefits**

| Business benefit        | Value to the company                                                    |
| ----------------------- | ----------------------------------------------------------------------- |
| Faster deployments      | New features and bug fixes can be delivered more quickly                |
| Automation              | Reduces repetitive manual deployment work                               |
| Improved quality        | Automated tests catch issues before deployment                          |
| Reliability             | Consistent and repeatable deployment process                            |
| Traceability            | Each deployment can be linked to a source code commit and image version |
| Reduced deployment risk | Health checks and revision rollback help recover from faulty releases   |
| Security                | OIDC avoids storing long-lived Azure credentials in GitHub              |
| Scalability             | Azure Container Apps can scale the application based on demand          |

### **5. End-to-end business workflow**

\#chatgpt-mermaid-\_r_pr\_{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;fill:rgb(13, 13, 13);}@keyframes edge-animation-frame{from{stroke-dashoffset:0;}}@keyframes dash{to{stroke-dashoffset:0;}}#chatgpt-mermaid-\_r_pr\_ .edge-animation-slow{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 50s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_pr\_ .edge-animation-fast{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 20s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_pr\_ .error-icon{fill:rgb(243, 243, 243);}#chatgpt-mermaid-\_r_pr\_ .error-text{fill:rgb(13, 13, 13);stroke:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_pr\_ .edge-thickness-normal{stroke-width:1px;}#chatgpt-mermaid-\_r_pr\_ .edge-thickness-thick{stroke-width:3.5px;}#chatgpt-mermaid-\_r_pr\_ .edge-pattern-solid{stroke-dasharray:0;}#chatgpt-mermaid-\_r_pr\_ .edge-thickness-invisible{stroke-width:0;fill:none;}#chatgpt-mermaid-\_r_pr\_ .edge-pattern-dashed{stroke-dasharray:3;}#chatgpt-mermaid-\_r_pr\_ .edge-pattern-dotted{stroke-dasharray:2;}#chatgpt-mermaid-\_r_pr\_ .marker{fill:rgb(143, 143, 143);stroke:rgb(143, 143, 143);}#chatgpt-mermaid-\_r_pr\_ .marker.cross{stroke:rgb(143, 143, 143);}#chatgpt-mermaid-\_r_pr\_ svg{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;}#chatgpt-mermaid-\_r_pr\_ p{margin:0;}#chatgpt-mermaid-\_r_pr\_ .label{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";color:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_pr\_ .cluster-label text{fill:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_pr\_ .cluster-label span{color:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_pr\_ .cluster-label span p{background-color:transparent;}#chatgpt-mermaid-\_r_pr\_ .label text,#chatgpt-mermaid-\_r_pr\_ span{fill:rgb(13, 13, 13);color:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_pr\_ .node rect,#chatgpt-mermaid-\_r_pr\_ .node circle,#chatgpt-mermaid-\_r_pr\_ .node ellipse,#chatgpt-mermaid-\_r_pr\_ .node polygon,#chatgpt-mermaid-\_r_pr\_ .node path{fill:rgb(222, 234, 251);stroke:rgb(83, 154, 248);stroke-width:1px;}#chatgpt-mermaid-\_r_pr\_ .rough-node .label text,#chatgpt-mermaid-\_r_pr\_ .node .label text,#chatgpt-mermaid-\_r_pr\_ .image-shape .label,#chatgpt-mermaid-\_r_pr\_ .icon-shape .label{text-anchor:middle;}#chatgpt-mermaid-\_r_pr\_ .node .katex path{fill:#000;stroke:#000;stroke-width:1px;}#chatgpt-mermaid-\_r_pr\_ .rough-node .label,#chatgpt-mermaid-\_r_pr\_ .node .label,#chatgpt-mermaid-\_r_pr\_ .image-shape .label,#chatgpt-mermaid-\_r_pr\_ .icon-shape .label{text-align:center;}#chatgpt-mermaid-\_r_pr\_ .node.clickable{cursor:pointer;}#chatgpt-mermaid-\_r_pr\_ .root .anchor path{fill:rgb(143, 143, 143)!important;stroke-width:0;stroke:rgb(143, 143, 143);}#chatgpt-mermaid-\_r_pr\_ .arrowheadPath{fill:rgb(143, 143, 143);}#chatgpt-mermaid-\_r_pr\_ .edgePath .path{stroke:rgb(143, 143, 143);stroke-width:1px;}#chatgpt-mermaid-\_r_pr\_ .flowchart-link{stroke:rgb(143, 143, 143);fill:none;}#chatgpt-mermaid-\_r_pr\_ .edgeLabel{background-color:rgb(252, 252, 252);text-align:center;}#chatgpt-mermaid-\_r_pr\_ .edgeLabel p{background-color:rgb(252, 252, 252);}#chatgpt-mermaid-\_r_pr\_ .edgeLabel rect{opacity:0.5;background-color:rgb(252, 252, 252);fill:rgb(252, 252, 252);}#chatgpt-mermaid-\_r_pr\_ .labelBkg{background-color:rgba(252, 252, 252, 0.5);}#chatgpt-mermaid-\_r_pr\_ .cluster rect{fill:rgb(243, 243, 243);stroke:rgba(0, 0, 0, 0.1);stroke-width:1px;}#chatgpt-mermaid-\_r_pr\_ .cluster text{fill:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_pr\_ .cluster span{color:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_pr\_ div.mermaidTooltip{position:absolute;text-align:center;max-width:200px;padding:2px;font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:12px;background:rgb(243, 243, 243);border:1px solid rgba(0, 0, 0, 0.1);border-radius:2px;pointer-events:none;z-index:100;}#chatgpt-mermaid-\_r_pr\_ .flowchartTitleText{text-anchor:middle;font-size:18px;fill:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_pr\_ rect.text{fill:none;stroke-width:0;}#chatgpt-mermaid-\_r_pr\_ .icon-shape,#chatgpt-mermaid-\_r_pr\_ .image-shape{background-color:rgb(252, 252, 252);text-align:center;}#chatgpt-mermaid-\_r_pr\_ .icon-shape p,#chatgpt-mermaid-\_r_pr\_ .image-shape p{background-color:rgb(252, 252, 252);padding:2px;}#chatgpt-mermaid-\_r_pr\_ .icon-shape .label rect,#chatgpt-mermaid-\_r_pr\_ .image-shape .label rect{opacity:0.5;background-color:rgb(252, 252, 252);fill:rgb(252, 252, 252);}#chatgpt-mermaid-\_r_pr\_ .label-icon{display:inline-block;height:1em;overflow:visible;vertical-align:-0.125em;}#chatgpt-mermaid-\_r_pr\_ .node .label-icon path{fill:currentColor;stroke:revert;stroke-width:revert;}#chatgpt-mermaid-\_r_pr\_ .node .neo-node{stroke:rgb(83, 154, 248);}#chatgpt-mermaid-\_r_pr\_ [data-look="neo"].node rect,#chatgpt-mermaid-\_r_pr\_ [data-look="neo"].cluster rect,#chatgpt-mermaid-\_r_pr\_ [data-look="neo"].node polygon{stroke:url(#chatgpt-mermaid-\_r_pr\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_pr\_ [data-look="neo"].swimlane.cluster rect{filter:none;}#chatgpt-mermaid-\_r_pr\_ [data-look="neo"].node path{stroke:url(#chatgpt-mermaid-\_r_pr\_-gradient);stroke-width:1px;}#chatgpt-mermaid-\_r_pr\_ [data-look="neo"].node .outer-path{filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_pr\_ [data-look="neo"].node .neo-line path{stroke:rgb(83, 154, 248);filter:none;}#chatgpt-mermaid-\_r_pr\_ [data-look="neo"].node circle{stroke:url(#chatgpt-mermaid-\_r_pr\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_pr\_ [data-look="neo"].node circle .state-start{fill:#000000;}#chatgpt-mermaid-\_r_pr\_ [data-look="neo"].icon-shape .icon{fill:url(#chatgpt-mermaid-\_r_pr\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_pr\_ [data-look="neo"].icon-shape .icon-neo path{stroke:url(#chatgpt-mermaid-\_r_pr\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_pr\_ .node text{font-size:14px;font-weight:600;letter-spacing:normal;fill:rgb(0, 79, 153);}#chatgpt-mermaid-\_r_pr\_ .edgeLabels text{font-size:13px;font-weight:600;letter-spacing:-0.08px;fill:rgb(0, 79, 153);}#chatgpt-mermaid-\_r_pr\_ .node tspan[font-weight="normal"],#chatgpt-mermaid-\_r_pr\_ .edgeLabels tspan[font-weight="normal"]{font-weight:600;}#chatgpt-mermaid-\_r_pr\_ .edgeLabel .label rect{opacity:1;rx:13px;ry:13px;fill:rgb(245, 250, 255);stroke:rgb(206, 219, 229);stroke-width:1px;}#chatgpt-mermaid-\_r_pr\_ .node rect,#chatgpt-mermaid-\_r_pr\_ .node circle,#chatgpt-mermaid-\_r_pr\_ .node ellipse,#chatgpt-mermaid-\_r_pr\_ .node polygon,#chatgpt-mermaid-\_r_pr\_ .node path{fill:rgb(229, 243, 255);stroke:rgba(0, 0, 0, 0.1);stroke-width:1px;}#chatgpt-mermaid-\_r_pr\_ .node rect{rx:16px;ry:16px;}#chatgpt-mermaid-\_r_pr\_ .mermaid-decision .label-container{fill:rgb(245, 250, 255);stroke:rgb(206, 219, 229);stroke-dasharray:2,2;}#chatgpt-mermaid-\_r_pr\_ .edgePaths .flowchart-link{stroke:rgb(143, 143, 143);stroke-width:1px;stroke-linecap:round;stroke-linejoin:round;}#chatgpt-mermaid-\_r_pr\_ .marker{fill:rgb(143, 143, 143);stroke:rgb(143, 143, 143);}#chatgpt-mermaid-\_r_pr\_ :root{--mermaid-font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";}Developer implements featureor bug fixPush code to GitHubAutomated CI pipelineTests pass?Notify developer - fix issuesBuild Docker imagePush image to Azure ContainerRegistryDeploy to Azure ContainerAppsHealth check successful?Rollback to previous revisionRelease available to employeesNoYesNoYes

### **6. Project scope**

The project will simulate a realistic software delivery workflow for an internal business application.

- Application development and version control using Git and GitHub.
- CI pipeline for automated testing.
- Docker container image creation.
- Image storage and versioning in Azure Container Registry.
- Infrastructure deployment using Terraform.
- Secure Azure authentication through GitHub OIDC.
- CD pipeline to Azure Container Apps.
- Application health verification.
- Release revisions and rollback.

**Business objective:** Reduce manual deployment effort, improve software delivery reliability, and establish a secure, repeatable, and traceable release process for the company's Document Portal.

This is a good business scenario for your project because it gives a clear reason for every technical component you will implement, rather than building a pipeline simply to demonstrate GitHub Actions.