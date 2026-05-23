from fastapi import FastAPI, UploadFile, File, HTTPException
from fastapi.responses import JSONResponse
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from ultralytics import YOLO
from collections import Counter
import uuid
import shutil
import os
import cv2
import numpy as np
from supabase import create_client
from typing import List

# =========================
# CONFIG — แก้ตรงนี้ที่เดียว
# =========================
SUPABASE_URL = os.environ.get("SUPABASE_URL", "https://iufvmtyviivbbxnzewar.supabase.co")
SUPABASE_KEY = os.environ.get("SUPABASE_KEY", "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Iml1ZnZtdHl2aWl2YmJ4bnpld2FyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzgxNzU0MTgsImV4cCI6MjA5Mzc1MTQxOH0.qo1qT83vVZ8GMtFQezEtZSLN9yXmGYQAGfFsacGSkqg")
MODEL_PATH     = "best.pt"         # path ของ YOLO model

# =========================
# INIT
# =========================
supabase = create_client(SUPABASE_URL, SUPABASE_KEY)
app      = FastAPI(title="AquaMPx API")
model    = YOLO(MODEL_PATH)

UPLOAD_DIR = "uploads"
OUTPUT_DIR = "outputs"
os.makedirs(UPLOAD_DIR, exist_ok=True)
os.makedirs(OUTPUT_DIR, exist_ok=True)

# Static files (fallback เวลา dev บน localhost)
app.mount("/outputs", StaticFiles(directory=OUTPUT_DIR), name="outputs")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# =========================
# HELPER — อัปรูปขึ้น Supabase Storage
# แล้วคืน public URL
# =========================
def upload_to_supabase(local_path: str, remote_name: str) -> str:
    with open(local_path, "rb") as f:
        supabase.storage.from_(STORAGE_BUCKET).upload(
            f"detected/{remote_name}",
            f,
            file_options={"content-type": "image/jpeg", "upsert": "true"},
        )
    url = supabase.storage.from_(STORAGE_BUCKET).get_public_url(
        f"detected/{remote_name}"
    )
    return url

# =========================
# HELPER — run YOLO บนไฟล์เดียว
# คืน (annotated_image_bgr, class_names_list)
# =========================
def run_detection(image_path: str):
    results    = model(image_path)
    r          = results[0]
    annotated  = r.plot() if (r.boxes is not None and len(r.boxes) > 0) \
                 else cv2.imread(image_path)
    class_ids  = r.boxes.cls.tolist() if r.boxes is not None else []
    class_names = [r.names[int(i)] for i in class_ids]
    return annotated, class_names

# =========================
# ENDPOINT: Health check
# Flutter ใช้ ping ก่อน เพื่อให้ Railway wake up
# =========================
@app.get("/health")
async def health():
    return {"status": "ok"}

# =========================
# ENDPOINT: ตรวจ 1 รูป (เดิม — เก็บไว้ใช้ทดสอบ)
# =========================
@app.post("/detect")
async def detect_single(file: UploadFile = File(...)):
    file_id     = str(uuid.uuid4())
    input_path  = f"{UPLOAD_DIR}/{file_id}.jpg"
    output_path = f"{OUTPUT_DIR}/{file_id}.jpg"

    with open(input_path, "wb") as buf:
        shutil.copyfileobj(file.file, buf)

    annotated, class_names = run_detection(input_path)
    cv2.imwrite(output_path, annotated)
    counts = Counter(class_names)

    # อัปขึ้น Supabase Storage
    try:
        image_url = upload_to_supabase(output_path, f"{file_id}.jpg")
    except Exception as e:
        # ถ้า upload ไม่ได้ (เช่น dev mode) ใช้ local URL แทน
        image_url = f"https://setup-nissan-soldiers-refugees.trycloudflare.com/outputs/{file_id}.jpg"
        print(f"[WARN] Supabase upload failed: {e}")

    return {
        "image_url": image_url,
        "total":     len(class_names),
        "PET":       counts.get("PET", 0),
        "PP":        counts.get("PP", 0),
    }

# =========================
# ENDPOINT: ตรวจ 4 รูปพร้อมกัน (ใหม่)
# Flutter ส่งมาเป็น files[] สูงสุด 4 ไฟล์
# รูปแต่ละมุมจะถูก detect แยก แล้วรวม count
# รูปผลลัพธ์ทั้ง 4 ถูกเก็บ และส่งกลับ URL ทั้งหมด
# =========================
@app.post("/detect-multi")
async def detect_multi(files: List[UploadFile] = File(...)):
    if len(files) < 1 or len(files) > 4:
        raise HTTPException(status_code=400, detail="ส่งรูปได้ 1–4 ใบ")

    all_class_names: List[str] = []
    result_urls:    List[str]  = []
    per_image:      List[dict] = []   # รายละเอียดแต่ละรูป

    for idx, file in enumerate(files):
        file_id     = str(uuid.uuid4())
        input_path  = f"{UPLOAD_DIR}/{file_id}.jpg"
        output_path = f"{OUTPUT_DIR}/{file_id}.jpg"

        # บันทึกรูปที่รับมา
        with open(input_path, "wb") as buf:
            shutil.copyfileobj(file.file, buf)

        # detect
        annotated, class_names = run_detection(input_path)
        cv2.imwrite(output_path, annotated)
        counts = Counter(class_names)

        # อัปขึ้น Supabase Storage
        try:
            url = upload_to_supabase(output_path, f"{file_id}.jpg")
        except Exception as e:
            url = f"https://setup-nissan-soldiers-refugees.trycloudflare.com/outputs/{file_id}.jpg"
            print(f"[WARN] image {idx+1} upload failed: {e}")

        result_urls.append(url)
        all_class_names.extend(class_names)
        per_image.append({
            "image_index": idx,
            "image_url":   url,
            "PET":         counts.get("PET", 0),
            "PP":          counts.get("PP", 0),
            "subtotal":    len(class_names),
        })

    total_counts = Counter(all_class_names)

    return {
        # ผลรวมทุกรูป
        "total":      len(all_class_names),
        "PET":        total_counts.get("PET", 0),
        "PP":         total_counts.get("PP", 0),
        # รูปผลลัพธ์ทั้งหมด (URL list)
        "image_urls": result_urls,
        # รายละเอียดแยกแต่ละรูป (เผื่อ Flutter อยากแสดง)
        "per_image":  per_image,
    }