from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from pydantic import BaseModel
from app.database import get_db
from app.models.models import Student, Question, KnowledgeState, AnswerLog
from app.ml.dkt_engine import dkt
from datetime import datetime
import uuid

router = APIRouter()

class AnswerSubmit(BaseModel):
    student_id: str
    question_id: str
    selected_answer: str
    time_taken: int = 0
    hint_used: bool = False

@router.post("/submit")
def submit_answer(data: AnswerSubmit, db: Session = Depends(get_db)):
    # Validate student and question
    student = db.query(Student).filter(Student.id == data.student_id).first()
    question = db.query(Question).filter(Question.id == data.question_id).first()
    if not student: raise HTTPException(404, "Student not found")
    if not question: raise HTTPException(404, "Question not found")

    is_correct = (data.selected_answer.strip().lower() ==
                  question.correct_ans.strip().lower())

    # Log answer
    log = AnswerLog(
        id=str(uuid.uuid4()),
        student_id=data.student_id,
        question_id=data.question_id,
        is_correct=is_correct,
        time_taken=data.time_taken,
        hint_used=data.hint_used,
        timestamp=datetime.utcnow()
    )
    db.add(log)

    # Update knowledge state via DKT
    state = db.query(KnowledgeState).filter(
        KnowledgeState.student_id == data.student_id,
        KnowledgeState.concept_id == question.concept_id
    ).first()

    if not state:
        state = KnowledgeState(
            id=str(uuid.uuid4()),
            student_id=data.student_id,
            concept_id=question.concept_id,
            mastery_score=0.0,
            attempts=0
        )
        db.add(state)

    old_mastery = state.mastery_score
    state.mastery_score = dkt.update_mastery(old_mastery, is_correct, data.hint_used)
    state.attempts += 1
    state.last_updated = datetime.utcnow()

    db.flush()
    # Count consecutive wrongs
    recent = db.query(AnswerLog).filter(
        AnswerLog.student_id == data.student_id,
        AnswerLog.question_id == data.question_id
    ).order_by(AnswerLog.timestamp.desc()).limit(3).all()
    consec_wrong = sum(1 for r in recent if not r.is_correct)

    next_action = dkt.get_next_action(state.mastery_score, consec_wrong)
    db.commit()

    return {
        "is_correct": is_correct,
        "correct_answer": question.correct_ans,
        "old_mastery": round(old_mastery, 3),
        "new_mastery": round(state.mastery_score, 3),
        "next_action": next_action,
        "bloom_level": dkt.bloom_level(state.mastery_score),
        "next_difficulty": dkt.get_difficulty_level(state.mastery_score)
    }

@router.get("/{student_id}/summary")
def progress_summary(student_id: str, db: Session = Depends(get_db)):
    states = db.query(KnowledgeState).filter(
        KnowledgeState.student_id == student_id).all()
    logs = db.query(AnswerLog).filter(
        AnswerLog.student_id == student_id).all()
    total = len(logs)
    correct = sum(1 for l in logs if l.is_correct)
    return {
        "total_attempts": total,
        "correct_answers": correct,
        "accuracy": round((correct/total)*100, 1) if total > 0 else 0,
        "concepts_studied": len(states),
        "mastery_map": [
            {"concept": s.concept_id,
             "mastery": s.mastery_score,
             "bloom": dkt.bloom_level(s.mastery_score)}
            for s in states
        ]
    }
