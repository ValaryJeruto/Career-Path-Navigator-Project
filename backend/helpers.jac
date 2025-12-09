"""Graph-building helper functions for OSP"""

import User, Skill, Role, Course, Certification, JobPosting,
         HasSkill, InterestedIn, RecommendedCourse,
         RecommendedCertification, MatchedJob from models.jac;


# -----------------------
# Create a user node
# -----------------------
def create_user(name: str, email: str, headline: str) -> User {
    user = here ++> User(name=name, email=email, headline=headline);
    return user;
}

# -----------------------
# Attach skills
# -----------------------
def attach_skills(user: User, skills: list[str]) -> list[Skill] {
    let output: list[Skill] = [];

    for s in skills {
        if not s { continue; }

        sk = here ++> Skill(name=s);
        user ++> HasSkill(weight=1) ++> sk;
        output.append(sk);
    }

    return output;
}

# -----------------------
# Attach goal roles
# -----------------------
def attach_roles(user: User, role_name: str) -> list[Role] {
    let items: list[Role] = [];

    if role_name {
        r = here ++> Role(title=role_name);
        user ++> InterestedIn() ++> r;
        items.append(r);
    }

    return items;
}

# -----------------------
# Attach courses
# -----------------------
def attach_courses(user: User, items: list[dict]) -> list[Course] {
    let output: list[Course] = [];

    for entry in items {
        if not entry.get("title") { continue; }

        c = here ++> Course(
            title=entry.get("title"),
            provider=entry.get("provider", ""),
            url=entry.get("url", "")
        );

        user ++> RecommendedCourse() ++> c;
        output.append(c);
    }

    return output;
}

# -----------------------
# Attach certifications
# -----------------------
def attach_certifications(user: User, items: list[dict]) -> list[Certification] {
    let output: list[Certification] = [];

    for entry in items {
        if not entry.get("title") { continue; }

        cert = here ++> Certification(
            title=entry.get("title"),
            provider=entry.get("provider", ""),
            url=entry.get("url", "")
        );

        user ++> RecommendedCertification() ++> cert;
        output.append(cert);
    }

    return output;
}

# -----------------------
# Attach jobs
# -----------------------
def attach_jobs(user: User, items: list[dict]) -> list[JobPosting] {
    let output: list[JobPosting] = [];

    for entry in items {
        if not entry.get("title") { continue; }

        job = here ++> JobPosting(
            title=entry.get("title"),
            company=entry.get("company", ""),
            location=entry.get("location", ""),
            url=entry.get("url", "")
        );

        user ++> MatchedJob(score=80) ++> job;
        output.append(job);
    }

    return output;
}
