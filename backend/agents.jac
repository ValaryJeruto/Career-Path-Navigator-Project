"""LLM agents powered by Gemini via byLLM"""

import from byllm.llm { Model }

glob llm = Model(
    model_name="gemini/gemini-2.0-flash",
    verbose=False
);

# ============================
#  SKILL EXTRACTION
# ============================

"""
Extract skills from resume text.

Expected:
{
  "skills": ["Python", "SQL", ...]
}
"""
def extract_skills(
    resume_text: str
) -> dict by llm();


# ============================
#  LEARNING ROADMAP AGENT
# ============================

"""
Compute missing skills + learning steps.

Expected:
{
  "missing_skills": [...],
  "milestones": ["Step 1", "Step 2", ...]
}
"""
def learning_agent(
    skills: list[str],
    goal: str
) -> dict by llm();


# ============================
#  MARKET INTELLIGENCE
# ============================

"""
Get job-market trends for a given role.

Expected:
{
  "summary": "...",
  "top_skills": [...],
  "hiring_trends": "..."
}
"""
def market_agent(
    role: str
) -> dict by llm();


# ============================
#  COURSE & JOB RECOMMENDER
# ============================

"""
Recommend courses, certifications, and job postings.

Expected:
{
  "courses": [...],
  "certifications": [...],
  "jobs": [...]
}
"""
def course_agent(
    missing: list[str],
    role: str
) -> dict by llm();
