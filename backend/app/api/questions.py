from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from pydantic import BaseModel
from app.database import get_db
from app.models.models import Question
from app.ml.dkt_engine import dkt
import uuid, random

router = APIRouter()

class QuestionCreate(BaseModel):
    subject: str
    topic: str
    concept_id: str
    question_text: str
    option_a: str; option_b: str; option_c: str; option_d: str
    correct_ans: str
    difficulty: int = 1
    hint: str = ""
    student_class: int = 6

@router.post("/add")
def add_question(data: QuestionCreate, db: Session = Depends(get_db)):
    q = Question(id=str(uuid.uuid4()), **data.model_dump())
    db.add(q); db.commit(); db.refresh(q)
    return {"message": "Question added", "id": q.id}

@router.get("/next")
def next_question(
    concept_id: str,
    mastery: float = Query(0.0),
    student_class: int = Query(6),
    subject: str = Query("math"),
    db: Session = Depends(get_db)
):
    difficulty = dkt.get_difficulty_level(mastery)
    questions = db.query(Question).filter(
        Question.concept_id == concept_id,
        Question.difficulty == difficulty,
        Question.student_class == student_class,
        Question.subject == subject
    ).all()
    if not questions:
        # Fallback: any difficulty
        questions = db.query(Question).filter(
            Question.concept_id == concept_id,
            Question.student_class == student_class
        ).all()
    if not questions:
        return {"message": "No questions found for this concept"}
    q = random.choice(questions)
    return {
        "id": q.id, "question": q.question_text,
        "options": {"a": q.option_a, "b": q.option_b,
                    "c": q.option_c, "d": q.option_d},
        "difficulty": q.difficulty,
        "hint": q.hint, "topic": q.topic,
        "bloom_level": dkt.bloom_level(mastery)
    }

@router.get("/seed")
def seed_questions(db: Session = Depends(get_db)):
    """Seed sample math questions for demo."""
    samples = [
        {"subject":"math","topic":"Fractions","concept_id":"fractions_basic",
         "question_text":"What is 1/2 + 1/4?","option_a":"1/2","option_b":"3/4",
         "option_c":"1","option_d":"2/4","correct_ans":"b",
         "difficulty":1,"hint":"Find common denominator","student_class":6},
        {"subject":"math","topic":"Fractions","concept_id":"fractions_basic",
         "question_text":"Simplify 4/8","option_a":"1/4","option_b":"2/3",
         "option_c":"1/2","option_d":"3/4","correct_ans":"c",
         "difficulty":1,"hint":"Divide both by GCD","student_class":6},
        {"subject":"math","topic":"Algebra","concept_id":"algebra_linear",
         "question_text":"Solve: 2x + 3 = 11","option_a":"x=3","option_b":"x=4",
         "option_c":"x=5","option_d":"x=2","correct_ans":"b",
         "difficulty":3,"hint":"Subtract 3 from both sides","student_class":8},
        {"subject":"science","topic":"Photosynthesis","concept_id":"photo_basic",
         "question_text":"Which gas is released during photosynthesis?",
         "option_a":"CO2","option_b":"N2","option_c":"O2","option_d":"H2",
         "correct_ans":"c","difficulty":1,"hint":"Plants make food using sunlight",
         "student_class":6},
        {"subject":"science","topic":"Photosynthesis","concept_id":"photo_basic",
         "question_text":"What is the green pigment in plants called?",
         "option_a":"Hemoglobin","option_b":"Chlorophyll",
         "option_c":"Melanin","option_d":"Carotene",
         "correct_ans":"b","difficulty":2,"hint":"Starts with 'Chloro'","student_class":6},
    ]
    count = 0
    for s in samples:
        exists = db.query(Question).filter(
            Question.question_text == s["question_text"]).first()
        if not exists:
            db.add(Question(id=str(uuid.uuid4()), **s))
            count += 1
    db.commit()
    return {"message": f"Seeded {count} questions successfully!"}
