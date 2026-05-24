# Multi-Level Face Recognition & Crowd Analysis System (v2)

This project is a microservice-based architecture that provides a complete suite of biometrics and computer vision tools for educational or corporate environments.

## ✨ Features

- **User Registration & Dataset Creation:** Register users (e.g. students/employees) with QR data and capture their face dataset.
- **Engine A (Siamese Net):** 1-to-1 face verification using a custom Keras Distance Layer.
- **Engine B (PyTorch FaceNet):** 1-to-1 face verification using a pretrained VGGFace2 model.
- **Engine C (Attendance):** Uses MTCNN and FaceNet to detect multiple faces in a crowd, checks them against the database encodings, and marks attendance.
- **Engine D (Crowd Analysis):** Uses YOLO object detection to count the total number of people in an image or area.

## 🧠 Technology Stack & Workflow

This system leverages a multi-engine microservice architecture designed to handle diverse computer vision workloads simultaneously. At its core, the workflow begins with the **Node.js/Express backend**, which handles secure data ingestion (QR codes, student/employee details) and orchestrates dataset preparation. Once a user's face images are uploaded to MongoDB, the Node API triggers a background Python script to generate secure facial embeddings. During real-time inference, the React frontend streams images or video feeds directly to the appropriate **Python/Flask AI engine**. The AI layer runs independently to ensure non-blocking performance: Engine A uses a custom **Keras Siamese Network** with a custom distance layer for high-precision 1-to-1 matching, while Engine B uses a robust **PyTorch FaceNet (VGGFace2)** implementation. For complex multi-person scenarios, Engine C utilizes **MTCNN (Multi-task Cascaded Convolutional Networks)** for precise facial landmark detection before generating embeddings, and Engine D deploys a fine-tuned **YOLO (You Only Look Once)** model to perform high-speed bounding-box regression for crowd density estimation. This decoupling ensures that heavy GPU/CPU tensor operations do not bottleneck the primary web server or the UI, enabling a seamless, distributed workflow.

## 🎯 Real-World Use Cases

By combining modular 1-to-1 verification, multi-face tracking, and spatial object detection, this system is highly adaptable for enterprise and institutional deployment:
- **Automated Smart Attendance Systems:** Educational institutions and corporate offices can replace manual roll calls or ID badges with Engine C. A single camera placed at the entrance can capture a crowd, identify multiple registered individuals simultaneously, and log their entry timestamps directly into the database.
- **Facial Recognition Security & Access Control:** High-security zones, server rooms, or VIP areas can utilize Engines A and B for two-factor biometrics. By scanning a QR code and presenting their face, the Siamese or FaceNet engine can grant or deny access in milliseconds based on real-time similarity scoring against their verified embeddings.
- **Crowd Counting & Density Analysis:** Stadiums, retail stores, and emergency management teams can leverage Engine D to monitor foot traffic. The YOLO engine can estimate the total number of people in a given frame, triggering automated alerts if maximum occupancy limits are breached or identifying peak hours for optimized resource allocation.


## 📋 Prerequisites

Before you begin, ensure you have the following installed on your machine:
- **Node.js** (v16 or higher)
- **Python** (v3.8 or higher)
- **MongoDB** (Local instance or MongoDB Atlas URL)

## 🚀 Getting Started

### 1. Clone the Repository
```bash
git clone <your-repo-url>
cd Multilevelface/v2
```

### 2. Setup Environment Variables
The Database API requires a MongoDB connection string. You must create a `.env` file in the `database_api` directory:

```bash
# Create the .env file
touch database_api/.env
```

Add your MongoDB URI to the `.env` file:
```env
MONGO_URI=mongodb://127.0.0.1:27017/multilevelface
# Or use your MongoDB Atlas URL if hosted in the cloud
```

### 3. Run the Orchestration Script (The Easy Way)
We have provided a single orchestration script that will:
- Boot up the Node.js server
- Create a Python virtual environment and install dependencies
- Automatically download the heavy AI model weights securely from Google Drive
- Start all 4 Flask engines on their respective ports
- Start the React frontend

Open your terminal in the `v2` directory and run:
```bash
chmod +x start_all.sh
./start_all.sh
```

Once the script finishes starting the services, simply open `http://localhost:5173` in your browser!

---

## 🏗️ Architecture Layer Breakdown

The project is cleanly separated into three main layers:

1. **Frontend (`/frontend`)**: A React (Vite) Single Page Application styled with TailwindCSS.
2. **Database API (`/database_api`)**: A Node.js + Express server that connects to MongoDB. It handles user registration (saving QR Data, Roll Numbers) and triggers the Python script to generate reference encodings for new users.
3. **AI Services (`/ai_services`)**: A unified Python ecosystem containing the four specialized Flask microservices (Engines A, B, C, D).

## 🔌 Port Mapping & Troubleshooting

If you need to debug a specific service or access its raw API, here are the assigned ports:
- `5173`: React Frontend
- `4000`: Node.js Database API
- `5000`: Multi-Face Attendance Engine (Engine C)
- `5001`: YOLO Crowd Analysis Engine (Engine D)
- `5002`: PyTorch FaceNet Engine (Engine B)
- `5003`: Custom Keras Face Engine (Engine A)

> **⚠️ MacOS Users (Port 5000 Issue):** 
> By default, macOS uses Port 5000 for the built-in "AirPlay Receiver". If you visit `http://localhost:5000` and see a **"403 Forbidden"** error, this is why. 
> **Fix:** Access the engine via `http://127.0.0.1:5000` instead of `localhost`, or disable the AirPlay Receiver in your Mac's System Settings > General > AirDrop & Handoff.

## 📦 Git & Heavy Models

Because deep learning weights (`.pt`, `.h5`, `.pth`) are too large for GitHub (which has a 100MB file limit), they are explicitly ignored in the `.gitignore` file.

When someone clones this repository, the `start_all.sh` script automatically runs `ai_services/setup_models.py`. This script downloads the heavy weights directly from Google Drive into the `ai_services/shared_models/` folder, ensuring the project works out-of-the-box on any machine without bloating the Git repository size!
