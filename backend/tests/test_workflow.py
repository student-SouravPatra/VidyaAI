"""Exercise the demo workflow against an isolated, in-memory SQLite database."""
import os
import unittest
from uuid import uuid4

os.environ["DATABASE_URL"] = f"sqlite:///file:{uuid4().hex}?mode=memory&cache=shared&uri=true"

from fastapi.testclient import TestClient
from main import app


class LearningWorkflowTest(unittest.TestCase):
    def test_registration_quiz_and_teacher_summary(self):
        with TestClient(app) as client:
            credentials = {"name": "Demo learner", "password": "demo-only"}
            student = client.post("/students/register", json=credentials)
            self.assertEqual(student.status_code, 200, student.text)
            student_id = student.json()["id"]
            self.assertNotIn("password", client.get("/students/").json()[0])
            login = client.post("/auth/login", json=credentials)
            self.assertEqual(login.json()["student_id"], student_id)
            self.assertEqual(client.post("/auth/login", json={**credentials, "password": "wrong"}).status_code, 401)
            self.assertEqual(client.get("/questions/seed").status_code, 200)
            question = client.get("/questions/next", params={"concept_id": "fractions_basic"}).json()
            answer = {"question_id": question["id"], "student_id": student_id, "selected_answer": "d"}
            for _ in range(3):
                result = client.post("/progress/submit", json=answer)
                self.assertEqual(result.status_code, 200, result.text)
            self.assertEqual(result.json()["next_action"]["action"], "show_video")
            summary = client.get(f"/progress/{student_id}/summary").json()
            self.assertEqual(summary["total_attempts"], 3)
            self.assertEqual(summary["accuracy"], 0)
