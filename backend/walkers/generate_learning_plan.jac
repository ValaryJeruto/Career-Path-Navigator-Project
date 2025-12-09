cl import from ..nodes.skill { Skill }
cl import from ..nodes.course { Course }
cl import from byllm.llm { Model }

glob llm = Model(model_name="gemini/gemini-2.0-flash");

def generate_plan(missing: list[str], role: str) -> dict by llm();

walker GenerateLearningPlan {
    has missing_skills: list[str] = [];
    has goal_role: str = "";

    can start with `root entry {
        roadmap = generate_plan(self.missing_skills, self.goal_role);
        report roadmap;
    }
}
