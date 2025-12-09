cl import from ..nodes.role { Role }
cl import from ..nodes.skill { Skill }
cl import from byllm.llm { Model }

glob llm = Model(model_name="gemini/gemini-2.0-flash");

def recommend_roles(skills: list[str]) -> dict by llm();

walker RecommendRoles {
    has skills: list[str] = [];

    can start with `root entry {
        roles = recommend_roles(self.skills);
        report roles;
    }
}
