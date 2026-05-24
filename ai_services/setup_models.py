import os
import gdown

MODELS_DIR = "shared_models"
os.makedirs(MODELS_DIR, exist_ok=True)

# Define models to download
models = {
    "model.h5": "https://drive.google.com/uc?id=1GjDUWzrnpVsiCW9xEXg8AV3CxRgdGxxN",
    "facenet_vggface2.pth": "https://drive.google.com/uc?export=download&id=1PazvxYJBUtroAzDsTkPVv63GUnSI1VKX",
}

print(f"Checking for models in {MODELS_DIR}/...")

for filename, url in models.items():
    filepath = os.path.join(MODELS_DIR, filename)
    if not os.path.exists(filepath):
        print(f"Downloading {filename}...")
        gdown.download(url, filepath, quiet=False, fuzzy=True)
    else:
        print(f"✅ {filename} already exists.")

print("All models setup successfully!")
