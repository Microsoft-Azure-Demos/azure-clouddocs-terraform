
import os

from flask import Flask, render_template, request, send_file, jsonify, redirect, url_for

from werkzeug.utils import secure_filename

from azure.identity import DefaultAzureCredential
from azure.storage.blob import BlobServiceClient


app = Flask(__name__)

# --------------------------------------------------
# Azure Blob Storage configuration
# --------------------------------------------------

# Read the Storage Account name from environment variables
STORAGE_ACCOUNT_NAME = os.getenv("AZURE_STORAGE_ACCOUNT_NAME")

# Read the Blob container name from environment variables
STORAGE_CONTAINER_NAME = os.getenv("AZURE_STORAGE_CONTAINER_NAME", "documents")

# Application version
APP_VERSION = os.getenv("APP_VERSION", "1.0.0")

# --------------------------------------------------
# Azure authentication
# --------------------------------------------------

# Authenticate using Azure Managed Identity in Azure.
# DefaultAzureCredential also supports local development
# through Azure CLI authentication (az login).
credential = DefaultAzureCredential()

# Construct the Blob Storage service URL
blob_service_url = (
    f"https://{STORAGE_ACCOUNT_NAME}.blob.core.windows.net"
)

# Create the Blob Service Client
blob_service_client = BlobServiceClient(
    account_url=blob_service_url,
    credential=credential
)

# Get a client for the documents container
container_client = blob_service_client.get_container_client(
    STORAGE_CONTAINER_NAME
)


# --------------------------------------------------
# Homepage - list uploaded documents
# --------------------------------------------------

@app.route("/")
def index():
    # Retrieve document names from Azure Blob Storage
    documents = sorted(
        blob.name for blob in container_client.list_blobs()
    )

    # Render the document list in the HTML template
    return render_template(
        "index.html",
        documents=documents,
        app_version=APP_VERSION
    )


# --------------------------------------------------
# Upload document
# --------------------------------------------------

@app.route("/upload", methods=["POST"])
def upload():
    # Retrieve the uploaded file from the request
    file = request.files.get("file")

    # Reject requests without a selected file
    if not file or file.filename == "":
        return "No file selected", 400

    # Sanitize the filename to prevent unsafe paths
    filename = secure_filename(file.filename)

    # Reject invalid filenames
    if not filename:
        return "Invalid filename", 400

    # Get a Blob client for this document
    blob_client = container_client.get_blob_client(filename)

    # Upload the file to Azure Blob Storage
    blob_client.upload_blob(file, overwrite=True)

    # Redirect back to the document list
    return redirect(url_for("index"))


# --------------------------------------------------
# Download document
# --------------------------------------------------

@app.route("/download/<filename>")
def download(filename):
    # Sanitize the filename
    safe_name = secure_filename(filename)

    # Reject invalid filenames
    if not safe_name:
        return "Invalid filename", 400

    # Get the Blob client for the requested document
    blob_client = container_client.get_blob_client(safe_name)

    # Check whether the document exists
    if not blob_client.exists():
        return "Document not found", 404

    # Download the blob content
    blob_data = blob_client.download_blob().readall()

    # Return the file to the user as an attachment
    return send_file_from_bytes(
        blob_data,
        safe_name
    )


# --------------------------------------------------
# Delete document
# --------------------------------------------------

@app.route("/delete/<filename>", methods=["POST"])
def delete(filename):
    # Sanitize the filename
    safe_name = secure_filename(filename)

    # Reject invalid filenames
    if not safe_name:
        return "Invalid filename", 400

    # Get the Blob client for the requested document
    blob_client = container_client.get_blob_client(safe_name)

    # Check whether the document exists
    if not blob_client.exists():
        return "Document not found", 404

    # Delete the blob from Azure Storage
    blob_client.delete_blob()

    # Redirect back to the document list
    return redirect(url_for("index"))


# --------------------------------------------------
# Health check
# --------------------------------------------------

@app.route("/health")
def health():
    return jsonify(status="healthy"), 200


# --------------------------------------------------
# Version endpoint
# --------------------------------------------------

@app.route("/version")
def version():
    return jsonify(version=APP_VERSION), 200


# --------------------------------------------------
# Helper function - return uploaded file as a download
# --------------------------------------------------

def send_file_from_bytes(data, filename):
    from io import BytesIO

    # Wrap binary data in a stream
    file_stream = BytesIO(data)

    # Send the file as an attachment
    return send_file(
        file_stream,
        as_attachment=True,
        download_name=filename
    )


# --------------------------------------------------
# Local development entry point
# --------------------------------------------------

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
