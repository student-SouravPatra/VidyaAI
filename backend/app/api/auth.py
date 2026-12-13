from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from pydantic import BaseModel
from app.database import get_db
from app.models.models import Student
from app.passwords import hash_password, verify_password

router = APIRouter()

class LoginData(BaseModel):
    name: str
    password: str


@router.post("/login")
def login(data: LoginData, db: Session = Depends(get_db)):
    matches = db.query(Student).filter(Student.name == data.name)
    student = next((s for s in matches if verify_password(data.password, s.password)), None)
    if not student:
        raise HTTPException(status_code=401, detail="Invalid credentials")
    if not student.password.startswith("scrypt$"):
        student.password = hash_password(data.password)
        db.commit()
    return {"student_id": student.id, "name": student.name,
            "language": student.language, "class": student.student_class}
