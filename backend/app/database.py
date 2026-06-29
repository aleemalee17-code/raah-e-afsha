"""
database.py
Ye file database se connection banati hai.
"""
import os
from sqlalchemy import create_engine, text
from sqlalchemy.orm import sessionmaker

# Database ka address .env / docker-compose se aata hai.
# Agar na mile to default local Postgres.
DATABASE_URL = os.getenv(
    "DATABASE_URL",
    "postgresql+psycopg2://raah_user:raah_pass@db:5432/raah_db",
)

engine = create_engine(DATABASE_URL, pool_pre_ping=True)
SessionLocal = sessionmaker(bind=engine, autoflush=False, autocommit=False)


def get_db():
    """Har request ke liye ek database session deta hai."""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
