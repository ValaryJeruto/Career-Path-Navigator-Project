node User {
    has uid: str;
    has name: str;
    has interests: list[str] = [];
    has target_roles: list[str] = [];
}

node Skill {
    has name: str;
    has level: int = 0;          # 0-10
    has evidence: list[str] = []; # e.g., "resume", "project", "course"
}

node Role {
    has title: str;
    has level: str = "junior";  # junior/mid/senior
}

node Course {
    has title: str;
    has provider: str;
    has url: str;
    has duration_weeks: int = 4;
}

node Certification {
    has title: str;
    has provider: str;
    has url: str;
}

node JobPosting {
    has title: str;
    has company: str;
    has location: str;
    has source: str;            # e.g. "LinkedIn", "Indeed"
    has trend_score: float = 0; # our computed demand signal
}

# Edges
edge HasSkill { has level: int = 0; }            # User -> Skill
edge InterestedIn {}                              # User -> Skill or Role
edge TargetsRole {}                               # User -> Role
edge RequiresSkill { has weight: int = 5; }       # Role -> Skill
edge LeadsToRole {}                               # Course/Cert -> Role
edge TeachesSkill { has strength: int = 5; }      # Course -> Skill
edge MentionsSkill { has strength: int = 3; }     # JobPosting -> Skill
