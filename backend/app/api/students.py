from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from pydantic import BaseModel, ConfigDict
from app.database import get_db
from app.models.models import Student, KnowledgeState
import uuid
from app.passwords import hash_password

router = APIRouter()

class StudentCreate(BaseModel):
    name: str
    language: str = "hindi"
    student_class: int = 6
    school: str = ""
    password: str

class StudentOut(BaseModel):
    id: str
    name: str
    language: str
    student_class: int
    school: str
    model_config = ConfigDict(from_attributes=True)


@router.post("/register", response_model=StudentOut)
def register(data: StudentCreate, db: Session = Depends(get_db)):
    student = Student(
        id=str(uuid.uuid4()),
        name=data.name,
        language=data.language,
        student_class=data.student_class,
        school=data.school,
        password=hash_password(data.password)
    )
    db.add(student); db.commit(); db.refresh(student)
    return student

@router.get("/{student_id}", response_model=StudentOut)
def get_student(student_id: str, db: Session = Depends(get_db)):
    s = db.query(Student).filter(Student.id == student_id).first()
    if not s:
        raise HTTPException(status_code=404, detail="Student not found")
    return s

@router.get("/{student_id}/mastery")
def get_mastery(student_id: str, db: Session = Depends(get_db)):
    states = db.query(KnowledgeState).filter(
        KnowledgeState.student_id == student_id).all()
    return [{"concept_id": s.concept_id,
             "mastery": s.mastery_score,
             "attempts": s.attempts} for s in states]

@router.get("/", response_model=list[StudentOut])
def list_students(db: Session = Depends(get_db)):
    return db.query(Student).all()
