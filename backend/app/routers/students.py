"""
students.py
Ye students (bachon) ke liye API banata hai:
 - GET  /students     -> sab bachay dekhna
 - POST /students     -> naya bacha add karna
"""
from fastapi import APIRouter, Depends
from sqlalchemy import text
from sqlalchemy.orm import Session
from pydantic import BaseModel

from app.database import get_db

router = APIRouter(prefix="/students", tags=["students"])


# Naya bacha add karne ke liye jo data chahiye:
class StudentCreate(BaseModel):
    name: str
    age_group: str   # jaise "4-5", "6-7"


@router.get("")
def list_students(db: Session = Depends(get_db)):
    """Sab bachon ki list deta hai."""
    rows = db.execute(
        text("SELECT id, name, age_group, current_level, total_xp FROM students ORDER BY created_at DESC")
    ).mappings().all()
    return {"students": [dict(r) for r in rows]}


@router.post("")
def create_student(student: StudentCreate, db: Session = Depends(get_db)):
    """Naya bacha database me daalta hai."""
    result = db.execute(
        text("INSERT INTO students (name, age_group) VALUES (:name, :age_group) RETURNING id"),
        {"name": student.name, "age_group": student.age_group},
    )
    db.commit()
    new_id = result.scalar()
    return {"message": "Bacha add ho gaya, MashaAllah!", "id": str(new_id)}
