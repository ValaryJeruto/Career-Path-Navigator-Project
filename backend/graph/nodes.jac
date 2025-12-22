node User {
    has uid: str,
        name: str = "",
        target_role: str = "",
        interests: list[str] = [];
}

node Skill {
    has name: str,
        level: int,
        evidence: str = "profile";
}

node Role {
    has title: str,
        summary: str = "";
}

node Course {
    has title: str,
        provider: str,
        url: str = "";
}

node Certification {
    has title: str,
        issuer: str;
}

node JobPosting {
    has title: str,
        company: str,
        demand_score: float;
}
