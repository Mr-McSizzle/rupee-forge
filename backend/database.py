from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker, declarative_base
import os

# Using sqlite for boilerplate testing if postgres isn't running, but placeholder is for postgres
database_url = os.getenv("DATABASE_URL", "postgresql://user:password@localhost/rupeeforge")
# Fallback for easy mock testing
if database_url.startswith("postgresql") and os.getenv("USE_SQLITE_MOCK", "1") == "1":
    database_url = "sqlite:///./rupeeforge.db"
    engine = create_engine(database_url, connect_args={"check_same_thread": False})
else:
    engine = create_engine(database_url)

SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
Base = declarative_base()

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
