#!/bin/bash

# Define colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${BLUE}======================================================${NC}"
echo -e "${BLUE}  Starting Multi-Level Face Recognition System v2...  ${NC}"
echo -e "${BLUE}======================================================${NC}\n"

# Function to safely kill child processes on exit
cleanup() {
    echo -e "\n${YELLOW}Shutting down all services...${NC}"
    kill $(jobs -p) 2>/dev/null
    exit
}
trap cleanup SIGINT SIGTERM

# 1. Start Database API (Node.js)
echo -e "${GREEN}[1/6] Starting Node.js Database API (Port 4000)...${NC}"
cd database_api
npm install
node server.js &
cd ..

# Wait for MongoDB to connect
sleep 2

# 2. Setup Python Virtual Environment
echo -e "${YELLOW}Activating Python virtual environment...${NC}"
if [ -d "../backend/venv" ]; then
    source ../backend/venv/bin/activate
elif [ ! -d "ai_services/venv" ]; then
    python3 -m venv ai_services/venv
    source ai_services/venv/bin/activate
    pip install -r ai_services/requirements.txt
else
    source ai_services/venv/bin/activate
fi

# Ensure models are downloaded
echo -e "${GREEN}[2/6] Checking AI Models...${NC}"
cd ai_services
python setup_models.py
cd ..

# 3. Start Engine A (Single Face - Keras)
echo -e "${GREEN}[3/6] Starting Engine A (Siamese/Keras - Port 5003)...${NC}"
cd ai_services/engine_single_keras
python match.py &
cd ../..

# 4. Start Engine B (Single Face - PyTorch)
echo -e "${GREEN}[4/6] Starting Engine B (FaceNet/PyTorch - Port 5002)...${NC}"
cd ai_services/engine_single_torch
python model.py &
cd ../..

# 5. Start Engine C (Multi-Face Attendance)
echo -e "${GREEN}[5/6] Starting Engine C (MTCNN Attendance - Port 5000)...${NC}"
cd ai_services/engine_multiface
python face_recognition_and_attendance.py &
cd ../..

# 6. Start Engine D (Crowd Analysis - YOLO)
echo -e "${GREEN}[6/6] Starting Engine D (YOLO Crowd - Port 5001)...${NC}"
cd ai_services/engine_crowd
python a.py &
cd ../..

# 7. Start Frontend (Vite)
echo -e "${GREEN}[7/6] Starting React Frontend (Port 5173)...${NC}"
cd frontend
npm install
npm run dev
