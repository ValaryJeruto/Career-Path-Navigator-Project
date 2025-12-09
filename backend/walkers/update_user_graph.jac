cl import from ..nodes.user { User }
cl import from ..nodes.skill { Skill }
cl import from ..nodes.role { Role }
cl import from ..nodes.course { Course }

cl import from ..edges.has_skill { HasSkill }
cl import from ..edges.requires_skill { RequiresSkill }
cl import from ..edges.recommended_course { RecommendedCourse }

walker UpdateUserGraph {
    has name: str = "";
    has email: str = "";
    has headline: str = "";
    has skills: list[str] = [];
    has goal_role: str = "";

    can start with `root entry {
        user = here ++> User(name=self.name, email=self.email, headline=self.headline);

        for s in self.skills {
            sk = here ++> Skill(name=s);
            user ++> HasSkill(weight=1) ++> sk;
        }

        if self.goal_role {
            r = here ++> Role(title=self.goal_role);
            user ++> RequiresSkill() ++> r;
        }

        report {
            "status": "updated",
            "user": user.name
        };
    }
}
