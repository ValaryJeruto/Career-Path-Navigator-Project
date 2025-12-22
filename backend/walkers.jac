import from models { User, Skill, Role, Course, Certification, JobPosting,
                     HasSkill, TargetsRole, RequiresSkill, TeachesSkill, MentionsSkill, InterestedIn, LeadsToRole };
import from llm { llm_extract_skills, llm_rank_missing_skills, llm_build_roadmap, llm_summarize_job_signals };

# Utility: find-or-create a Skill node near root
can ensure_skill(skill_name: str) -> Skill {
    for s in [root -->] {
        if s is Skill and s.name.lower() == skill_name.lower() {
            return s;
        }
    }
    new_s = Skill(name=skill_name, level=0, evidence=[]);
    root ++> new_s;
    return new_s;
}

# Seed the graph with a few roles + skills + courses
walker SeedCatalog {
    can start with `root entry {
        # Roles
        r1 = Role(title="Frontend Developer", level="junior");
        r2 = Role(title="Data Analyst", level="junior");
        r3 = Role(title="Cybersecurity Analyst", level="junior");
        root ++> [r1, r2, r3];

        # Skills
        js = Skill(name="JavaScript"); react = Skill(name="React"); html = Skill(name="HTML"); css = Skill(name="CSS");
        py = Skill(name="Python"); sql = Skill(name="SQL"); excel = Skill(name="Excel");
        sec = Skill(name="Security Fundamentals"); net = Skill(name="Networking"); linux = Skill(name="Linux");
        root ++> [js, react, html, css, py, sql, excel, sec, net, linux];

        # Role requirements
        r1 +>: RequiresSkill(weight=8) :+> [js, react, html, css];
        r2 +>: RequiresSkill(weight=8) :+> [sql, excel, py];
        r3 +>: RequiresSkill(weight=8) :+> [sec, net, linux];

        # Courses
        c1 = Course(title="React Basics", provider="Coursera", url="https://example.com/react", duration_weeks=4);
        c2 = Course(title="SQL for Analysts", provider="DataCamp", url="https://example.com/sql", duration_weeks=3);
        c3 = Course(title="Intro to Networking", provider="Cisco", url="https://example.com/net", duration_weeks=4);
        root ++> [c1, c2, c3];

        c1 +>: TeachesSkill(strength=8) :+> react;
        c2 +>: TeachesSkill(strength=8) :+> sql;
        c3 +>: TeachesSkill(strength=8) :+> net;

        print("Catalog seeded.");
    }
}

# Ensure a demo user exists
walker EnsureUser {
    has uid: str;
    has name: str;

    can start with `root entry {
        for n in [root -->] {
            if n is User and n.uid == self.uid {
                print("User exists.");
                return;
            }
        }
        u = User(uid=self.uid, name=self.name);
        root ++> u;
        print("User created.");
    }
}

# Parse resume text -> extract skills -> connect User->Skill
walker ParseResume {
    has uid: str;
    has resume_text: str;

    can start with `root entry {
        u: User = null;
        for n in [root -->] { if n is User and n.uid == self.uid { u = n; } }
        if u is null { print("No user found."); return; }

        skills = llm_extract_skills(self.resume_text);

        for sk in skills {
            s = ensure_skill(sk);
            # add/update edge User->Skill
            u +>: HasSkill(level=3) :+> s;
        }
        print("Resume parsed & skills updated.");
    }
}

# Set user's target role (User -> Role)
walker SetTargetRole {
    has uid: str;
    has role_title: str;

    can start with `root entry {
        u: User = null;
        for n in [root -->] { if n is User and n.uid == self.uid { u = n; } }
        if u is null { print("No user found."); return; }

        # find role
        r: Role = null;
        for n in [root -->] { if n is Role and n.title == self.role_title { r = n; } }
        if r is null { print("Role not found. Seed catalog first."); return; }

        u +>: TargetsRole :+> r;
        print("Target role set.");
    }
}

# Gap analysis: compare user skills vs role required skills
walker GapAnalysis {
    has uid: str;

    can start with `root entry {
        u: User = null;
        for n in [root -->] { if n is User and n.uid == self.uid { u = n; } }
        if u is null { print("No user found."); return; }

        # find user's target role
        r: Role = null;
        for t in [u -->] {
            if t is Role { r = t; }
        }
        if r is null { print("No target role set."); return; }

        user_skills: list[str] = [];
        for s in [u -->] { if s is Skill { user_skills.append(s.name); } }

        role_skills: list[str] = [];
        for s in [r -->] { if s is Skill { role_skills.append(s.name); } }

        missing = llm_rank_missing_skills(r.title, user_skills, role_skills);
        roadmap = llm_build_roadmap(r.title, missing);

        report = {
            "user": u.name,
            "target_role": r.title,
            "have": user_skills,
            "required": role_skills,
            "missing_priority": missing,
            "roadmap": roadmap
        };

        # `jac serve` will return prints; we also print JSON for easy UI read.
        print(report);
    }
}

# Job market signals (mock job fetch + byLLM summary)
walker FetchJobSignals {
    has role_title: str;

    can start with `root entry {
        # Mock postings (later we plug real APIs)
        j1 = JobPosting(title=self.role_title, company="Acme", location="Remote", source="Mock", trend_score=0.82);
        j2 = JobPosting(title=self.role_title, company="NovaTech", location="Nairobi", source="Mock", trend_score=0.74);
        root ++> [j1, j2];

        titles = [j1.title, j2.title];
        summary = llm_summarize_job_signals(titles);

        result = {"role": self.role_title, "signals": summary, "postings": titles};
        print(result);
    }
}
