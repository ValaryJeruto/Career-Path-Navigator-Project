
"""Career Path Navigator – Gemini + byLLM"""

import from byllm.llm { Model }

# =========================================================
#  GLOBAL LLM MODEL  (GEMINI via byLLM)
# =========================================================

glob career_llm = Model(
    model_name = "gemini/gemini-2.0-flash",
    verbose    = False
);


# =========================================================
#  NODE & EDGE MODELS
# =========================================================

node User {
    has name: str;
    has email: str;
    has headline: str = "";
}

node Skill {
    has name: str;
    has category: str = "";
    has level: str = "beginner";   # beginner / intermediate / advanced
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

# ---- Edges describing relationships in the career graph ----

edge HasSkill {
    has weight: int = 1;   # strength of skill for user
}

edge InterestedIn { }          # User -> Role (interest)
edge RequiresSkill { }         # Role -> Skill
edge RecommendedCourse { }     # User -> Course
edge RecommendedCertification { }  # User -> Certification

edge MatchedJob {
    has score: int = 0;    # match score between user and job
}


# =========================================================
#  AI AGENTS (DECLARATIONS ONLY, byLLM HANDLES BODY)
#  These are executed by Gemini via byLLM.
# =========================================================

"""
Given raw resume or profile text, extract a list of skills.

Expected JSON:
{
  "skills": ["Python", "SQL", "Data Analysis", ...]
}
"""
def extract_skills(
    resume_text: str
) -> dict by career_llm(method = "Reason");


"""
Given current skills and a goal role, compute:
- missing_skills
- milestones / steps

Expected JSON:
{
  "missing_skills": [...],
  "milestones": [
      "Step 1: ...",
      "Step 2: ..."
  ]
}
"""
def learning_agent(
    skills: list[str],
    goal: str
) -> dict by career_llm(method = "Reason");


"""
Summarize job-market context for a given role.

Expected JSON:
{
  "summary": "...",
  "top_skills": [...],
  "hiring_trends": "..."
}
"""
def market_agent(
    role: str
) -> dict by career_llm(method = "Reason");


"""
Recommend courses & certifications for missing skills and goal role.

Expected JSON:
{
  "courses": [
    {"title": "...", "provider": "...", "url": "..."},
    ...
  ],
  "certifications": [
    {"title": "...", "provider": "...", "url": "..."},
    ...
  ],
  "jobs": [
    {"title": "...", "company": "...", "location": "...", "url": "..."},
    ...
  ]
}
"""
def course_agent(
    missing: list[str],
    role: str
) -> dict by career_llm(method = "Reason");


# =========================================================
#  HELPER FUNCTIONS (GRAPH BUILDING)
# =========================================================

def create_user(name: str, email: str, headline: str) -> User {
    # For now, always create a fresh user node attached to root.
    user = here ++> User(name = name, email = email, headline = headline);
    return user;
}

def attach_skills(user: User, skills: list[str]) -> list[Skill] {
    let out: list[Skill] = [];

    for s in skills {
        skill_name = s.strip();
        if not skill_name {
            continue;
        }

        sk = here ++> Skill(name = skill_name);
        user ++> HasSkill(weight = 1) ++> sk;
        out.append(sk);
    }

    return out;
}

def attach_interest_roles(user: User, role_name: str) -> list[Role] {
    let out: list[Role] = [];

    if role_name {
        r = here ++> Role(title = role_name);
        user ++> InterestedIn() ++> r;
        out.append(r);
    }

    return out;
}

def attach_courses(user: User, items: list[dict]) -> list[Course] {
    let out: list[Course] = [];

    for c in items {
        title = c.get("title");
        if not title {
            continue;
        }

        course = here ++> Course(
            title    = title,
            provider = c.get("provider", ""),
            url      = c.get("url", "")
        );

        user ++> RecommendedCourse() ++> course;
        out.append(course);
    }

    return out;
}

def attach_certifications(user: User, items: list[dict]) -> list[Certification] {
    let out: list[Certification] = [];

    for c in items {
        title = c.get("title");
        if not title {
            continue;
        }

        cert = here ++> Certification(
            title    = title,
            provider = c.get("provider", ""),
            url      = c.get("url", "")
        );

        user ++> RecommendedCertification() ++> cert;
        out.append(cert);
    }

    return out;
}

def attach_jobs(user: User, items: list[dict]) -> list[JobPosting] {
    let out: list[JobPosting] = [];

    for j in items {
        title = j.get("title");
        if not title {
            continue;
        }

        job = here ++> JobPosting(
            title    = title,
            company  = j.get("company", ""),
            location = j.get("location", ""),
            url      = j.get("url", "")
        );

        # Example constant score; could later compute based on skills.
        user ++> MatchedJob(score = 80) ++> job;
        out.append(job);
    }

    return out;
}


# =========================================================
#  MAIN PUBLIC API WALKER (SINGLE ENDPOINT)
# =========================================================

walker careerApi {
    # Incoming fields from JSON body (POST)
    has name: str = "";
    has email: str = "";
    has headline: str = "";
    has resume_text: str = "";
    has skills_text: str = "";
    has interests_text: str = "";
    has goal_role: str = "";

    # Expose as HTTP POST endpoint: /careerApi
    obj __specs__ {
        static has methods: list = ["post"];
        static has auth: bool = False;
    }

    can start with `root entry {
        print("Career API: received request");

        # 1. Build simple lists from comma-separated text
        manual_skills = [s.strip() for s in self.skills_text.split(",") if s.strip()];
        interest_list = [i.strip() for i in self.interests_text.split(",") if i.strip()];

        # 2. Create a user node
        user = create_user(self.name, self.email, self.headline);

        # 3. Extract skills from resume/profile text using LLM
        skill_result = extract_skills(self.resume_text);
        resume_skills = skill_result.get("skills") if skill_result else [];

        # Merge manual + resume skills
        all_skills = manual_skills + resume_skills;

        # 4. Attach skills & interests into the OSP graph
        skills_nodes = attach_skills(user, all_skills);

        roles_nodes = [];
        if self.goal_role {
            roles_nodes = attach_interest_roles(user, self.goal_role);
        }

        # 5. Call learning agent to get roadmap & missing skills
        roadmap = learning_agent(
            skills = all_skills,
            goal   = self.goal_role
        );

        missing_skills = roadmap.get("missing_skills") if roadmap else [];

        # 6. Call course agent for courses / certs / jobs
        course_results = course_agent(
            missing = missing_skills,
            role    = self.goal_role
        );

        courses = [];
        certifications = [];
        jobs = [];

        if course_results {
            courses        = attach_courses(user,        course_results.get("courses", []));
            certifications = attach_certifications(user, course_results.get("certifications", []));
            jobs           = attach_jobs(user,           course_results.get("jobs", []));
        }

        # 7. Job-market context
        market_info = market_agent(self.goal_role);

        # 8. Build JSON response to frontend
        report {
            "user": {
                "name":     user.name,
                "email":    user.email,
                "headline": user.headline
            },
            "input": {
                "manual_skills": manual_skills,
                "resume_skills": resume_skills,
                "goal_role":     self.goal_role,
                "interests":     interest_list
            },
            "graph": {
                "skills": [s.name for s in skills_nodes],
                "roles":  [r.title for r in roles_nodes]
            },
            "learning_roadmap":   roadmap,
            "missing_skills":     missing_skills,
            "recommended_courses": [
                {
                    "title":    c.title,
                    "provider": c.provider,
                    "url":      c.url
                } for c in courses
            ],
            "certifications": [
                {
                    "title":    c.title,
                    "provider": c.provider,
                    "url":      c.url
                } for c in certifications
            ],
            "job_matches": [
                {
                    "title":    j.title,
                    "company":  j.company,
                    "location": j.location,
                    "url":      j.url
                } for j in jobs
            ],
            "job_market_summary": market_info
        };
    }
}


# =========================================================
#  LOCAL TEST ENTRY (CLI MODE)
# =========================================================

with entry:__main__ {
    print("Career Path Navigator backend (Gemini) loaded.");
    print("Start server with:  jac serve main.jac --port 8000");
}
