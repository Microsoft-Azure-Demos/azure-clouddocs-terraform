
import io
from types import SimpleNamespace

import app.app as portal


# --------------------------------------------------
# Mock Azure Blob Storage classes
# --------------------------------------------------

class FakeDownloader:
    """Simulates downloading content from an Azure Blob."""

    def __init__(self, content):
        self.content = content

    def readall(self):
        return self.content


class FakeBlob:
    """Simulates an individual Azure Blob."""

    def __init__(self, container, name):
        self.container = container
        self.name = name

    def exists(self):
        return self.name in self.container.blobs

    def upload_blob(self, data, overwrite=False):
        # Read uploaded file content and store it in the mock container
        content = data.read()

        if self.exists() and not overwrite:
            raise ValueError("Blob already exists")

        self.container.blobs[self.name] = content

    def download_blob(self):
        # Return a simulated Azure download object
        return FakeDownloader(self.container.blobs[self.name])

    def delete_blob(self):
        # Remove the blob from the mock container
        del self.container.blobs[self.name]


class FakeContainer:
    """Simulates an Azure Blob Storage container."""

    def __init__(self):
        # Store mock blobs as filename -> content
        self.blobs = {}

    def list_blobs(self):
        # Return objects containing blob names
        return [
            SimpleNamespace(name=name)
            for name in self.blobs
        ]

    def get_blob_client(self, name):
        # Return a client for the requested blob
        return FakeBlob(self, name)


# --------------------------------------------------
# Health and version endpoint tests
# --------------------------------------------------

def test_health_endpoint():
    response = portal.app.test_client().get("/health")

    assert response.status_code == 200
    assert response.json["status"] == "healthy"


def test_version_endpoint():
    response = portal.app.test_client().get("/version")

    assert response.status_code == 200
    assert "version" in response.json


# --------------------------------------------------
# Homepage test
# --------------------------------------------------

def test_homepage(monkeypatch):
    # Create a mock Blob Storage container
    fake_container = FakeContainer()
    fake_container.blobs["test.txt"] = b"test document"

    # Replace the real container client with the mock
    monkeypatch.setattr(portal, "container_client", fake_container)

    # Request the homepage
    response = portal.app.test_client().get("/")

    # Verify the response
    assert response.status_code == 200
    assert b"Document Management Portal" in response.data
    assert b"test.txt" in response.data


# --------------------------------------------------
# Upload test
# --------------------------------------------------

def test_upload_document(monkeypatch):
    # Create a mock Blob Storage container
    fake_container = FakeContainer()
    monkeypatch.setattr(portal, "container_client", fake_container)

    # Upload a test file
    response = portal.app.test_client().post(
        "/upload",
        data={
            "file": (
                io.BytesIO(b"test document"),
                "test.txt"
            )
        },
        content_type="multipart/form-data",
    )

    # Verify the upload redirects to the homepage
    assert response.status_code == 302

    # Verify the file was stored in the mock container
    assert "test.txt" in fake_container.blobs
    assert fake_container.blobs["test.txt"] == b"test document"


# --------------------------------------------------
# Download test
# --------------------------------------------------

def test_download_document(monkeypatch):
    # Create a mock Blob Storage container
    fake_container = FakeContainer()
    fake_container.blobs["test.txt"] = b"test document"

    monkeypatch.setattr(portal, "container_client", fake_container)

    # Request the document download
    response = portal.app.test_client().get("/download/test.txt")

    # Verify the download
    assert response.status_code == 200
    assert response.data == b"test document"


# --------------------------------------------------
# Delete test
# --------------------------------------------------

def test_delete_document(monkeypatch):
    # Create a mock Blob Storage container
    fake_container = FakeContainer()
    fake_container.blobs["test.txt"] = b"test document"

    monkeypatch.setattr(portal, "container_client", fake_container)

    # Send the delete request
    response = portal.app.test_client().post("/delete/test.txt")

    # Verify redirect
    assert response.status_code == 302

    # Verify the blob was deleted
    assert "test.txt" not in fake_container.blobs
