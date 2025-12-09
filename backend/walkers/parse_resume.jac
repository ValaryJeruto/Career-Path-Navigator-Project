cl import from ..nodes.skill { Skill }
cl import from byllm.llm { Model }

glob llm = Model(model_name="gemini/gemini-2.0-flash");

"""
LLM agent: Extract structured skills from raw resume text.
"""
def extract_skills(text: str) -> dict by llm();

walker ParseResume {
    has resume_text: str;

    can start with `root entry {
        result = extract_skills(self.resume_text);
        report result;
    }
}
