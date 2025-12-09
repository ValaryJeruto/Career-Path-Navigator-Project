"""Career Path Navigator – Backend (JacLang)"""

# -------------------------------
# Imports
# -------------------------------
import from byllm.llm { Model }
import from std.json { json }

# -------------------------------
# Global Gemini Model
# -------------------------------
glob llm = Model(
    model_name="gemini/gemini-2.0-flash",
    verbose=False
)

# ============================================================
#                    NODE MODELS
# ============================================================

node User {
    has name: str;
    has email: str;
    has headline: str = "";
}

node Skill {
    has name: str;
    has level: str = "beginner";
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

node JobPosting {
    has title: str;
    has company: str = "";
    has location: str = "";
    has url: str = "";
}

node Certification {
    has title: str;
    has provider: str = "";
    has url: str = "";
}

# ============================================================
#                    EDGE MODELS
# ============================================================

edge HasSkill { has weight: int = 1; }
edge InterestedIn { }
edge RecommendedCourse { }
edge RecommendedCertification { }
edge MatchedJob { has score: int = 0; }

# ============================================================
#              LLM AGENT FUNCTIONS (byLLM)
# ============================================================

"""Extract skills from free-form resume text."""
def extract_skills(resume_text: str) -> dict by llm() {
    return {
        "skills": ["Python", "Analysis", "Communication"]
    };
}

"""Given skills + goal role → compute missing skills + roadmap."""
def learning_agent(skills: list[str], goal: str) -> dict by llm() {
    return {
        "missing_skills": ["React", "Docker"],
        "milestones": [
            "Learn React basics",
            "Build 3 sample projects",
            "Learn Docker deployment"
        ]
    };
}

"""Market info summarizer."""
def market_agent(role: str) -> dict by llm() {
    return {
        "summary": f"Strong demand for {role} roles globally.",
        "top_skills": ["APIs", "Cloud", "Microservices"],
        "hiring_trends": "Hiring is increasing in 2025"
    };
}

"""Recommend courses, certifications, and relevant jobs."""
def course_agent(missing: list[str], role: str) -> dict by llm() {
    return {
        "courses": [
            {"title": "React for Beginners", "provider": "Udemy", "url": "https://udemy.com/react"},
            {"title": "Docker Essentials", "provider": "Coursera", "url": "https://coursera.org/docker"}
        ],
        "certifications": [
            {"title": "AWS Cloud Practitioner", "provider": "AWS", "url": "https://aws.amazon.com"}
        ],
        "jobs": [
            {"title": "Junior Software Engineer", "company": "TechCorp", "location": "Remote", "url": "#"}
        ]
    };
}

# ============================================================
#           HELPER FUNCTIONS FOR NODE CREATION
# ============================================================

def create_user(name: str, email: str, headline: str) -> User {
    return here ++> User(name=name, email=email, headline=headline);
}

def attach_skills(user: User, skills: list[str]) -> list[Skill] {
    let out: list[Skill] = [];
    for s in skills {
        if not s { continue; }
        sk = here ++> Skill(name=s);
        user ++> HasSkill(weight=1) ++> sk;
        out.append(sk);
    }
    return out;
}

def attach_interest_role(user: User, role: str) -> Role {
    r = here ++> Role(title=role);
    user ++> InterestedIn() ++> r;
    return r;
}

def attach_courses(user: User, items: list[dict]) -> list[Course] {
    let out: list[Course] = [];
    for c in items {
        if not c.get("title") { continue; }
        cc = here ++> Course(
            title=c.get("title"),
            provider=c.get("provider", ""),
            url=c.get("url", "")
        );
        user ++> RecommendedCourse() ++> cc;
        out.append(cc);
    }
    return out;
}

def attach_certifications(user: User, items: list[dict]) -> list[Certification] {
    let out: list[Certification] = [];
    for c in items {
        if not c.get("title") { continue; }
        cert = here ++> Certification(
            title=c.get("title"),
            provider=c.get("provider", ""),
            url=c.get("url", "")
        );
        user ++> RecommendedCertification() ++> cert;
        out.append(cert);
    }
    return out;
}

def attach_jobs(user: User, items: list[dict]) -> list[JobPosting] {
    let out: list[JobPosting] = [];
    for j in items {
        if not j.get("title") { continue; }
        job = here ++> JobPosting(
            title=j.get("title"),
            company=j.get("company", ""),
            location=j.get("location", ""),
            url=j.get("url", "")
        );
        user ++> MatchedJob(score=80) ++> job;
        out.append(job);
    }
    return out;
}

# ============================================================
#                 MAIN API WALKER
# ============================================================

walker careerApi {
    has name: str = "";
    has email: str = "";
    has headline: str = "";
    has resume_text: str = "";
    has skills_text: str = "";
    has interests_text: str = "";
    has goal_role: str = "";

    obj __specs__ {
        static has methods: list = ["post"];
        static has auth: bool = False;
    }

    can start with `root entry {
        print("careerApi: Request received.");

        manual_skills = [s.strip() for s in self.skills_text.split(",") if s.strip()];

        # 1. Create user
        user = create_user(self.name, self.email, self.headline);

        # 2. Extract skills
        skill_result = extract_skills(self.resume_text);
        resume_skills = skill_result.get("skills") if skill_result else [];
        all_skills = manual_skills + resume_skills;

        skill_nodes = attach_skills(user, all_skills);

        # 3. Role interest
        role_node = None;
        if self.goal_role:
            role_node = attach_interest_role(user, self.goal_role);

        # 4. Missing skills → roadmap
        roadmap = learning_agent(all_skills, self.goal_role);
        missing = roadmap.get("missing_skills") if roadmap else [];

        # 5. Courses / certs / jobs
        course_results = course_agent(missing, self.goal_role);
        courses = attach_courses(user, course_results.get("courses", []));
        certs = attach_certifications(user, course_results.get("certifications", []));
        jobs = attach_jobs(user, course_results.get("jobs", []));

        # 6. Market summary
        market = market_agent(self.goal_role);

        # 7. Send JSON back to frontend
        report {
            "user": {
                "name": user.name,
                "email": user.email,
                "headline": user.headline
            },
            "skills": all_skills,
            "missing_skills": missing,
            "milestones": roadmap.get("milestones", []),
            "recommended_courses": [
                {"title": c.title, "provider": c.provider, "url": c.url}
                for c in courses
            ],
            "certifications": [
                {"title": c.title, "provider": c.provider, "url": c.url}
                for c in certs
            ],
            "jobs": [
                {"title": j.title, "company": j.company, "location": j.location, "url": j.url}
                for j in jobs
            ],
            "job_market_summary": market
        };
    }
}

# ============================================================
#                  LOCAL TESTING
# ============================================================

with entry:__main__ {
    print("Career Path Navigator backend loaded.");
    print("Run server with: jac serve app.jac --port 8000");
}
