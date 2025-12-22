# backend/graph/models.jac

node User {
    has uid: str;
    has name: str;
    has interests: list[str] = [];
    has target_roles: list[str] = [];
}

node Skill {
    has name: str;
    has level: int = 1;          # 1..5 (simple scale)
    has evidence: list[str] = []; # e.g., "resume", "course", "project"
}

node Role {
    has title: str;
    has level: str = "Entry";    # Entry/Mid/Senior (simple)
    has summary: str = "";
}

node Course {
    has title: str;
    has provider: str = "";
    has url: str = "";
    has duration_weeks: int = 4;
}

node JobPosting {
    has title: str;
    has company: str = "";
    has location: str = "";
    has demand_score: float = 0.5;  # 0..1
    has signals: list[str] = [];    # "remote", "python", etc.
}

edge HasSkill {}          # User -> Skill
edge InterestedIn {}      # User -> Role
edge Targets {}           # User -> Role
edge RequiresSkill {}     # Role -> Skill
edge ImprovesSkill {}     # Course -> Skill
edge LeadsTo {}           # Course -> Role
edge RelatedTo {}         # Skill -> Skill (optional)
edge MentionsSkill {}     # JobPosting -> Skill
edge ForRole {}           # JobPosting -> Role
