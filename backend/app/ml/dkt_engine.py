"""
Deep Knowledge Tracing (DKT) - Adaptive Learning Engine
Updates mastery score based on student answer history.
"""

class DKTEngine:
    """
    Simplified DKT: mastery score (0.0 to 1.0) per concept per student.
    Rules:
      - Correct answer  → score += 0.15 (max 1.0)
      - Wrong answer    → score -= 0.10 (min 0.0)
      - Hint used       → score += 0.05
    Decision:
      - score < 0.60  → give easier question
      - score > 0.85  → advance to next concept
      - 3 consecutive wrong → show video lesson
    """

    CORRECT_BOOST  = 0.15
    WRONG_PENALTY  = 0.10
    HINT_BOOST     = 0.05
    ADVANCE_THRESH = 0.85
    EASY_THRESH    = 0.60

    def update_mastery(self, current_score: float,
                       is_correct: bool, hint_used: bool) -> float:
        score = current_score
        if is_correct:
            score += self.CORRECT_BOOST
            if hint_used:
                score += self.HINT_BOOST
        else:
            score -= self.WRONG_PENALTY
        return round(max(0.0, min(1.0, score)), 4)

    def get_next_action(self, mastery: float,
                        consecutive_wrong: int) -> dict:
        if consecutive_wrong >= 3:
            return {"action": "show_video",
                    "message": "Watch a short video explanation"}
        if mastery >= self.ADVANCE_THRESH:
            return {"action": "advance",
                    "message": "Great! Moving to next concept"}
        if mastery < self.EASY_THRESH:
            return {"action": "easier",
                    "message": "Let us try an easier question"}
        return {"action": "continue",
                "message": "Keep going, you are doing well!"}

    def get_difficulty_level(self, mastery: float) -> int:
        """Returns question difficulty 1-5 based on mastery."""
        if mastery < 0.20: return 1
        if mastery < 0.40: return 2
        if mastery < 0.60: return 3
        if mastery < 0.80: return 4
        return 5

    def bloom_level(self, mastery: float) -> str:
        if mastery < 0.40: return "remember"
        if mastery < 0.70: return "understand"
        return "apply"

dkt = DKTEngine()
