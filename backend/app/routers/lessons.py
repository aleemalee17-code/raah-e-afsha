"""
lessons.py
Curriculum ke sabaq dekhne ke liye API:
 - GET /lessons              -> sab sabaq ki chhoti list (lesson_id, lesson_number,
                                lesson_title, lesson_title_en, lesson_type)
 - GET /lessons?type=huroof  -> sirf wahi lesson_type wale sabaq
 - GET /lessons/{lesson_id}  -> ek sabaq ki poori tafseel (hidayat, hidayat_en,
                                takhti_letters as array)
"""
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import text
from sqlalchemy.orm import Session

from app.database import get_db

router = APIRouter(prefix="/lessons", tags=["lessons"])


@router.get("")
def list_lessons(type: str | None = None, db: Session = Depends(get_db)):
    """
    Sab sabaq ki chhoti list (lesson_id, lesson_number, lesson_title, lesson_type).
    Agar ?type=huroof/harakat/tajweed etc diya jaye to sirf wahi qisam aati hai.
    """
    if type:
        query = text("""
            SELECT lesson_id, lesson_number, lesson_title, lesson_title_en,
                   lesson_type, SPLIT_PART(takhti_letters, '|', 1) AS first_letter
            FROM curriculum_lessons
            WHERE lesson_type = :type
            ORDER BY lesson_number
        """)
        rows = db.execute(query, {"type": type}).mappings().all()
    else:
        query = text("""
            SELECT lesson_id, lesson_number, lesson_title, lesson_title_en,
                   lesson_type, SPLIT_PART(takhti_letters, '|', 1) AS first_letter
            FROM curriculum_lessons
            ORDER BY lesson_number
        """)
        rows = db.execute(query).mappings().all()

    return {"count": len(rows), "lessons": [dict(r) for r in rows]}


@router.get("/{lesson_id}")
def get_lesson(lesson_id: str, db: Session = Depends(get_db)):
    """
    Ek sabaq ki poori tafseel.
    takhti_letters ko | se split karke JSON array me deta hai.
    """
    row = db.execute(
        text("SELECT * FROM curriculum_lessons WHERE lesson_id = :lid"),
        {"lid": lesson_id},
    ).mappings().first()

    if not row:
        raise HTTPException(status_code=404, detail=f"Sabaq '{lesson_id}' nahi mila")

    result = dict(row)
    # "ا|ب|ت|ث" -> ["ا", "ب", "ت", "ث"]
    raw = result.get("takhti_letters") or ""
    result["takhti_letters"] = [letter.strip() for letter in raw.split("|") if letter.strip()]
    return result
