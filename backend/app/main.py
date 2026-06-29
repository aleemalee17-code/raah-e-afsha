"""
main.py  -  Raah-e-Afsha Backend
Ye app ka asal shuruaati point hai.
"""
from contextlib import asynccontextmanager
from fastapi import FastAPI
from sqlalchemy import text

from app.database import engine
from app.routers import students, lessons
from app.load_curriculum import load_curriculum


@asynccontextmanager
async def lifespan(app: FastAPI):
    # App shuru hote hi curriculum load karne ki koshish
    try:
        load_curriculum()
    except Exception as e:
        print(f"[startup] Curriculum load nahi ho saka: {e}")
    yield
    # (App band hone par yahan kuch karne ki zaroorat nahi)


app = FastAPI(
    title="Raah-e-Afsha API",
    description="AI Islamic Teacher for Children - Backend",
    version="0.2.0",
    lifespan=lifespan,
)

# Saari APIs ko app me jorein
app.include_router(students.router)
app.include_router(lessons.router)


@app.get("/")
def home():
    """Sirf ye check karne ke liye ke app chal rahi hai."""
    return {"message": "Bismillah! Raah-e-Afsha backend chal raha hai."}


@app.get("/health")
def health():
    """Database theek connect hua ya nahi, ye batata hai."""
    try:
        with engine.connect() as conn:
            conn.execute(text("SELECT 1"))
        return {"status": "ok", "database": "connected"}
    except Exception as e:
        return {"status": "error", "database": str(e)}
