# byLLM-backed helpers (you can later wire provider keys in env/config)
# We’ll keep these functions clean so the rest of the app doesn’t change.

can llm_extract_skills(resume_text: str) -> list[str] by llm {
    """
    Extract a deduplicated list of professional skills from the resume text.
    Return ONLY a JSON array of skill strings.
    """
}

can llm_rank_missing_skills(target_role: str, user_skills: list[str], role_skills: list[str]) -> list[str] by llm {
    """
    You are a career coach.
    Given:
    - target_role
    - user_skills
    - role_skills (required)
    Return a JSON array of the most important missing skills (highest priority first).
    """
}

can llm_build_roadmap(target_role: str, missing_skills: list[str]) -> dict by llm {
    """
    Build a learning roadmap for the target role using the missing skills.
    Return ONLY JSON in this schema:
    {
      "goal": "...",
      "weeks": [
        {"week": 1, "focus": ["skill1","skill2"], "actions": ["...","..."]},
        ...
      ]
    }
    """
}

can llm_summarize_job_signals(job_titles: list[str]) -> str by llm {
    """
    Summarize job-market signals in 3-5 bullet points based on job titles list.
    """
}
