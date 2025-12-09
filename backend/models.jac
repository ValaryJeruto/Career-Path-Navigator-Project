"""Models: Users, Skills, Roles, Courses, Certifications, Jobs"""

# ============================
#  USER + SKILL GRAPH MODELS
# ============================

node User {
    has name: str;
    has email: str;
    has headline: str = "";
}

node Skill {
    has name: str;
    has category: str = "";
    has level: str = "beginner";  # beginner | intermediate | advanced
}

node Role {
    has title: str;
    has description: str = "";
}

node Course {
    has title: str;
    has provider: str = "";
    has url: str = "";
}

node Certification {
    has title: str;
    has provider: str = "";
    has url: str = "";
}

node JobPosting {
    has title: str;
    has company: str = "";
    has location: str = "";
    has url: str = "";
}

# ============================
#  EDGES
# ============================

edge HasSkill { has weight: int = 1; }

edge InterestedIn { }              # User → Role
edge RequiresSkill { }             # Role → Skill
edge RecommendedCourse { }         # User → Course
edge RecommendedCertification { }  # User → Certification

edge MatchedJob { has score: int = 0; }
