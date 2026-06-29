"""
load_curriculum.py
Ye CSV file ko parh kar curriculum_lessons table me daal deta hai.
App ke shuru hote hi khud chalta hai (agar table khali ho).
"""
import csv
import os
from sqlalchemy import text
from app.database import engine

# Bilingual Qurani Qaida CSV (Docker ke andar backend/data/ folder)
CSV_PATH = os.path.join(os.path.dirname(__file__), "..", "data", "qurani_qaida_bilingual.csv")


def _to_int(value):
    """Text ko number me badalta hai, agar na ho sake to None."""
    try:
        return int(str(value).strip())
    except (ValueError, AttributeError):
        return None


def load_curriculum():
    """CSV se curriculum load karta hai (sirf agar table khali ho)."""
    with engine.begin() as conn:
        count = conn.execute(text("SELECT COUNT(*) FROM curriculum_lessons")).scalar()
        if count and count > 0:
            print(f"[curriculum] Pehle se {count} sabaq mojood hain, dobara load nahi kiya.")
            return

        if not os.path.exists(CSV_PATH):
            print(f"[curriculum] CSV file nahi mili: {CSV_PATH}")
            return

        with open(CSV_PATH, encoding="utf-8") as f:
            reader = csv.DictReader(f)
            rows = list(reader)

        insert_sql = text("""
            INSERT INTO curriculum_lessons (
                lesson_id, lesson_number, lesson_title, lesson_title_en,
                lesson_type, hidayat, hidayat_en, takhti_letters
            ) VALUES (
                :lesson_id, :lesson_number, :lesson_title, :lesson_title_en,
                :lesson_type, :hidayat, :hidayat_en, :takhti_letters
            )
            ON CONFLICT (lesson_id) DO NOTHING
        """)

        for r in rows:
            conn.execute(insert_sql, {
                "lesson_id":      r["lesson_id"].strip(),
                "lesson_number":  _to_int(r["lesson_number"]),
                "lesson_title":   r["lesson_title"].strip(),
                "lesson_title_en": r["lesson_title_en"].strip(),
                "lesson_type":    r["lesson_type"].strip(),
                "hidayat":        r["hidayat"].strip(),
                "hidayat_en":     r["hidayat_en"].strip(),
                "takhti_letters": r["takhti_letters"].strip(),
            })

        print(f"[curriculum] {len(rows)} sabaq database me load ho gaye, Alhamdulillah!")
