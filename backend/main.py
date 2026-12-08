
from fastapi import FastAPI
from pydantic import BaseModel
from database import init_db, DB_PATH
import sqlite3

app = FastAPI(title="BossAi Tech API")

@app.on_event("startup")
def startup():
    init_db()

class Enquiry(BaseModel):
    full_name: str
    company: str
    work_email: str
    message: str

@app.get("/")
def home():
    return {"message": "BossAi Tech Backend is Running!"}

@app.post("/enquiries")
def submit_enquiry(enquiry: Enquiry):
    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()

    cursor.execute(
        """
        INSERT INTO enquiries (full_name, company, work_email, message)
        VALUES (?, ?, ?, ?)
        """,
        (
            enquiry.full_name,
            enquiry.company,
            enquiry.work_email,
            enquiry.message
        )
    )

    enquiry_id = cursor.lastrowid
    conn.commit()
    conn.close()

    return {
        "success": True,
        "message": "Enquiry submitted successfully!",
        "enquiry_id": enquiry_id
    }
