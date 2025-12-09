import datetime;

# ============================
# Data Models (Nodes)
# ============================

node User {
    has name: str = "";
    has email: str = "";
    has skills: list[str] = [];
    has interests: list[str] = [];
    has target_role: str = "";
    has experience_years: int = 0;

    can update with update_profile entry {
        self.name = visitor.name;
        self.email = visitor.email;
        self.skills = visitor.skills;
        self.interests = visitor.interests;
        self.target_role = visitor.target_role;
        self.experience_years = visitor.experience_years;
        report self;
    }

    can get with get_profile entry {
        report {
            "jid": jid(self),
            "name": self.name,
            "email": self.email,
            "skills": self.skills,
            "interests": self.interests,
            "target_role": self.target_role,
            "experience_years": self.experience_years
        };
    }
}


node Skill {
    has name: str;
    has level: int = 1;
}


node Role {
    has title: str;
    has description: str;
    has required_skills: list[str];
}


node Course {
    has title: str;
    has provider: str;
    has level: str;
    has skills_covered: list[str];
    has url: str;
}


node MarketSignal {
    has skill: str;
    has demand_score: int;
    has region: str;
}


# ============================
# Graph Connections (Edges)
# ============================

edge HasSkill {}
edge InterestedIn {}
edge RoleRequires {}
edge CourseTeaches {}
edge RelatedMarketSignal {}


# ============================================================
# WALKERS — backend logic
# ============================================================

walker init_user {
    has name: str;
    has email: str;

    can init with root entry {
        user = root ++> User(
            name=self.name,
            email=self.email,
            skills=[],
            interests=[],
            target_role="",
            experience_years=0
        );
        grant(user[0], level=ConnectPerm);
        report user[0];
    }
}


walker create_or_update_profile {
    has name: str;
    has email: str;
    has skills: list[str];
    has interests: list[str];
    has target_role: str;
    has experience_years: int;

    can exec with root entry {
        user = [root-->(` ? User)][0] if [root-->(` ? User)] else None;

        if user == None {
            new_user = root ++> User(
                name=self.name,
                email=self.email,
                skills=self.skills,
                interests=self.interests,
                target_role=self.target_role,
                experience_years=self.experience_years
            );
            grant(new_user[0], level=ConnectPerm);
            report new_user[0];
        }

        # Update existing user
        user.name = self.name;
        user.email = self.email;
        user.skills = self.skills;
        user.interests = self.interests;
        user.target_role = self.target_role;
        user.experience_years = self.experience_years;

        report user;
    }
}


walker seed_data {
    can seed with root entry {

        # -------- Seed Static Skills --------
        s1 = root ++> Skill(name="Python", level=1);
        s2 = root ++> Skill(name="SQL", level=1);
        s3 = root ++> Skill(name="Excel", level=1);
        s4 = root ++> Skill(name="Machine Learning", level=1);
        s5 = root ++> Skill(name="Data Visualization", level=1);

        # -------- Seed Roles --------
        r1 = root ++> Role(
            title="Data Analyst",
            description="Analyze data and produce insights.",
            required_skills=["Excel","SQL","Python","Data Visualization"]
        );
        r2 = root ++> Role(
            title="Data Scientist",
            description="Advanced modeling and machine learning.",
            required_skills=["Python","Machine Learning","Data Visualization"]
        );
        grant(r1[0], level=ConnectPerm);
        grant(r2[0], level=ConnectPerm);

        # -------- Seed Courses --------
        c1 = root ++> Course(
            title="Data Analysis with Python",
            provider="Coursera",
            level="Beginner",
            skills_covered=["Python","Data Visualization"],
            url="https://coursera.org/data"
        );

        c2 = root ++> Course(
            title="SQL Essentials",
            provider="Udemy",
            level="Beginner",
            skills_covered=["SQL"],
            url="https://udemy.com/sql"
        );

        grant(c1[0], level=ConnectPerm);
        grant(c2[0], level=ConnectPerm);

        # -------- Seed Market Signals --------
        m1 = root ++> MarketSignal(skill="Python", demand_score=95, region="Global");
        m2 = root ++> MarketSignal(skill="SQL", demand_score=87, region="Global");

        report "SEEDING COMPLETED";
    }
}


walker get_role_matches {
    has skills: list[str];

    can search with root entry {
        self.matches: list = [];

        for role in [root-->(` ? Role)] {
            req = role.required_skills;

            score = 0;
            for rs in req {
                if rs in self.skills {
                    score += 1;
                }
            }

            self.matches.append({
                "role": role.title,
                "description": role.description,
                "match_score": score,
                "required_skills_count": req.length
            });
        }
    }

    can report_results with exit {
        report self.matches;
    }
}


walker compute_skill_gap {
    has role_name: str;
    has skills: list[str];

    can check with root entry {
        role = None;

        for r in [root-->(` ? Role)] {
            if r.title == self.role_name {
                role = r;
            }
        }

        if role == None {
            report {"error": "Role not found"};
        }

        missing: list[str] = [];
        for req in role.required_skills {
            if req not in self.skills {
                missing.append(req);
            }
        }

        report {
            "role": role.title,
            "missing_skills": missing
        };
    }
}


walker recommend_courses {
    has missing_skills: list[str];

    can match with root entry {
        self.results: list = [];

        for course in [root-->(` ? Course)] {
            overlap = [];

            for s in course.skills_covered {
                if s in self.missing_skills {
                    overlap.append(s);
                }
            }

            if overlap.length > 0 {
                self.results.append({
                    "title": course.title,
                    "provider": course.provider,
                    "level": course.level,
                    "skills_covered": overlap,
                    "url": course.url
                });
            }
        }
    }

    can report_results with exit {
        report self.results;
    }
}


walker analyze_market_trends {
    has region: str = "Global";

    can analyze with root entry {
        self.signals: list = [];

        for ms in [root-->(` ? MarketSignal)] {
            if ms.region == self.region {
                self.signals.append({
                    "skill": ms.skill,
                    "demand_score": ms.demand_score,
                    "region": ms.region
                });
            }
        }
    }

    can finish with exit {
        report self.signals;
    }
}