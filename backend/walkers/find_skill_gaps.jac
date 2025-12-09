cl import from ..nodes.skill { Skill }
cl import from ..nodes.role { Role }
cl import from byllm.llm { Model }

glob llm = Model(model_name="gemini/gemini-2.0-flash");

def find_gaps(skills: list[str], role: str) -> dict by llm();

walker FindSkillGaps {
    has skills: list[str] = [];
    has goal_role: str = "";

    can start with `root entry {
        result = find_gaps(self.skills, self.goal_role);
        report result;
    }
}
