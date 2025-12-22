# User profile
node UserProfile {
    has email: str;
    has skills: list[str] = [];
}

# Career role
node Role {
    has title: str;
}

# Skill node
node Skill {
    has name: str;
}

# Edge: role requires skill
edge RequiresSkill {
    has level: str = "basic";
}
