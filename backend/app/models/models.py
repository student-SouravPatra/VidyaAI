from sqlalchemy import Column, String, Integer, Float, Boolean, DateTime, ForeignKey
from sqlalchemy.orm import relationship
from app.database import Base
from datetime import datetime
import uuid

def gen_uuid():
    return str(uuid.uuid4())

class Student(Base):
    __tablename__ = "students"
    id         = Column(String, primary_key=True, default=gen_uuid)
    name       = Column(String, nullable=False)
    language   = Column(String, default="hindi")
    student_class = Column(Integer, default=6)
    school     = Column(String, default="")
    password   = Column(String, nullable=False)
    created_at = Column(DateTime, default=datetime.utcnow)
    logs       = relationship("AnswerLog", back_populates="student")
    knowledge  = relationship("KnowledgeState", back_populates="student")

class Question(Base):
    __tablename__ = "questions"
    id           = Column(String, primary_key=True, default=gen_uuid)
    subject      = Column(String, nullable=False)
    topic        = Column(String, nullable=False)
    concept_id   = Column(String, nullable=False)
    question_text= Column(String, nullable=False)
    option_a     = Column(String)
    option_b     = Column(String)
    option_c     = Column(String)
    option_d     = Column(String)
    correct_ans  = Column(String, nullable=False)
    difficulty   = Column(Integer, default=1)
    hint         = Column(String, default="")
    student_class= Column(Integer, default=6)

class KnowledgeState(Base):
    __tablename__ = "knowledge_state"
    id           = Column(String, primary_key=True, default=gen_uuid)
    student_id   = Column(String, ForeignKey("students.id"))
    concept_id   = Column(String, nullable=False)
    mastery_score= Column(Float, default=0.0)
    attempts     = Column(Integer, default=0)
    last_updated = Column(DateTime, default=datetime.utcnow)
    student      = relationship("Student", back_populates="knowledge")

class AnswerLog(Base):
    __tablename__ = "answer_logs"
    id            = Column(String, primary_key=True, default=gen_uuid)
    student_id    = Column(String, ForeignKey("students.id"))
    question_id   = Column(String, ForeignKey("questions.id"))
    is_correct    = Column(Boolean, default=False)
    time_taken    = Column(Integer, default=0)
    hint_used     = Column(Boolean, default=False)
    timestamp     = Column(DateTime, default=datetime.utcnow)
    student       = relationship("Student", back_populates="logs")
