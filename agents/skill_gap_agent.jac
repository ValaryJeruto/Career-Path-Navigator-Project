import from models.graph_types {
    UserProfile,
    Role,
    Skill,
    RequiresSkill
}

walker skill_gap_agent {
    has user_id: str;
    has target_role: str;

    can compute_gap with `root entry {

        user = [-->(`?UserProfile)](?email == self.user_id);
        role = [-->(`?Role)](?title == self.target_role);

        if not role {
            report "Role not found";
            return;
        }

        owned = [];
        if user {
            owned = user[0].skills;
        }

        required_skills = [role[0] <-[RequiresSkill]- Skill];
        missing = [];

        for s in required_skills {
            if s.name not in owned {
                missing.append(s.name);
            }
        }

        report missing;
    }
}
