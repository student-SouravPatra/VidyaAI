from contextlib import asynccontextmanager

from fastapi import FastAPI
from app.database import Base, engine
from fastapi.middleware.cors import CORSMiddleware
from app.api import students, questions, progress, auth

@asynccontextmanager
async def lifespan(app):
    Base.metadata.create_all(engine)
    yield


app = FastAPI(lifespan=lifespan, title="VidyaAI API", version="1.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:3000", "http://127.0.0.1:3000", "http://localhost:3001", "http://127.0.0.1:3001"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth.router,      prefix="/auth",      tags=["Auth"])
app.include_router(students.router,  prefix="/students",  tags=["Students"])
app.include_router(questions.router, prefix="/questions", tags=["Questions"])
app.include_router(progress.router,  prefix="/progress",  tags=["Progress"])

@app.get("/")
def root():
    return {"message": "VidyaAI API is running!", "version": "1.0.0"}
