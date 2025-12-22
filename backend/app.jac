##################################################
# Smart Career Path Navigator - BACKEND (JacLang)
##################################################

node UserProfile {
    has uid: str;
    has name: str;
    has headline: str = "";
}

node Skill {
    has name: str;
}

node Role {
    has title: str;
}

node Course {
    has title: str;
    has provider: str = "";
    has url: str = "";
}

node Certification {
    has title: str;
    has issuer: str = "";
}

node JobPosting {
    has title: str;
    has company: str = "";
    has location: str = "";
    has url: str = "";
    has trend_score: int = 0;  # simple "demand" indicator
}

edge HasSkill { has level: int = 1; }       # 1..5
edge TargetsRole {}
edge RequiresSkill { has level: int = 3; }  # required level
edge LeadsToRole {}
edge RecommendsCourse {}
edge RecommendsSkill {}
edge AlertsSkill {}

#########################
# Helpers (pure backend)
#########################

walker _get_profile {
    has uid: str;

    can start with `root entry {
        ps = [-->(`?UserProfile(uid==self.uid))];
        if len(ps) == 0 {
            report None;
        } else {
            report ps[0];
        }
    }
}

walker ensure_profile {
    has uid: str;
    has name: str;

    can start with `root entry {
        ps = [-->(`?UserProfile(uid==self.uid))];
        if len(ps) > 0 {
            report ps[0];
            return;
        }
        p = here ++> UserProfile(uid=self.uid, name=self.name);
        report p;
    }
}

walker add_skill {
    has uid: str;
    has skill: str;
    has level: int = 1;

    can start with `root entry {
        ps = [-->(`?UserProfile(uid==self.uid))];
        if len(ps) == 0 {
            report {"error": "Profile not found. Run ensure_profile first."};
            return;
        }
        p = ps[0];

        ss = [-->(`?Skill(name==self.skill))];
        if len(ss) > 0 { s = ss[0]; } else { s = here ++> Skill(name=self.skill); }

        # connect skill
        p +>: HasSkill(level=self.level) :+> s;
        report {"skill": s, "level": self.level};
    }
}

walker set_target_role {
    has uid: str;
    has role: str;

    can start with `root entry {
        ps = [-->(`?UserProfile(uid==self.uid))];
        if len(ps) == 0 {
            report {"error": "Profile not found. Run ensure_profile first."};
            return;
        }
        p = ps[0];

        rs = [-->(`?Role(title==self.role))];
        if len(rs) > 0 { r = rs[0]; } else { r = here ++> Role(title=self.role); }

        p +>: TargetsRole :+> r;
        report r;
    }
}

walker seed_role_requirements {
    # quick helper to attach required skills to a role (demo)
    has role: str;

    can start with `root entry {
        rs = [-->(`?Role(title==self.role))];
        if len(rs) == 0 {
            r = here ++> Role(title=self.role);
        } else { r = rs[0]; }

        # Demo requirements (edit anytime)
        if self.role == "Frontend Developer" {
            reqs = [
                {"name":"React", "level":3},
                {"name":"JavaScript", "level":4},
                {"name":"HTML", "level":3},
                {"name":"CSS", "level":3}
            ];
        } elif self.role == "Data Analyst" {
            reqs = [
                {"name":"SQL", "level":4},
                {"name":"Excel", "level":3},
                {"name":"Statistics", "level":3}
            ];
        } else {
            reqs = [
                {"name":"Communication", "level":3},
                {"name":"Problem Solving", "level":3}
            ];
        }

        for req in reqs {
            ss = [-->(`?Skill(name==req["name"]))];
            if len(ss) > 0 { s = ss[0]; } else { s = here ++> Skill(name=req["name"]); }
            r +>: RequiresSkill(level=req["level"]) :+> s;
        }

        report {"role": r, "seeded": True};
    }
}

walker read_profile {
    has uid: str;

    can start with `root entry {
        ps = [-->(`?UserProfile(uid==self.uid))];
        if len(ps) == 0 {
            report {"error": "Profile not found"};
            return;
        }

        p = ps[0];
        skills = [p -->(`?Skill)];
        roles  = [p -->(`?Role)];

        report {"profile": p, "skills": skills, "roles": roles};
    }
}

walker gap_analysis {
    # returns missing skills for the user's latest target role
    has uid: str;

    can start with `root entry {
        ps = [-->(`?UserProfile(uid==self.uid))];
        if len(ps) == 0 { report {"error":"Profile not found"}; return; }
        p = ps[0];

        roles = [p -->(`?Role)];
        if len(roles) == 0 {
            report {"error":"No target role set"};
            return;
        }

        # pick the most recent role in the list (simple)
        target = roles[-1];

        # user's skills
        user_skills = [p -->(`?Skill)];
        user_skill_names = [];
        for us in user_skills { user_skill_names.append(us.name); }

        # role required skills
        reqs = [target -->(`?Skill)];
        missing = [];
        for rs in reqs {
            if rs.name not in user_skill_names {
                missing.append(rs);
            }
        }

        report {
            "role": target,
            "user_skills": user_skills,
            "required_skills": reqs,
            "missing_skills": missing
        };
    }
}

walker recommend_courses {
    # very simple mapping (replace later with byLLM)
    has uid: str;

    can start with `root entry {
        ga = (root spawn gap_analysis(uid=self.uid)).reports[0];

        if "error" in ga {
            report ga;
            return;
        }

        missing = ga["missing_skills"];
        recs = [];

        for ms in missing {
            # create a basic course per missing skill
            c = here ++> Course(
                title=("Learn " + ms.name),
                provider="Demo Academy",
                url=("https://example.com/learn-" + ms.name.lower())
            );
            recs.append(c);
        }

        report {
            "role": ga["role"],
            "missing_skills": missing,
            "recommended_courses": recs
        };
    }
}

walker fetch_job_trends {
    # Placeholder (later you can connect real APIs + byLLM summaries)
    # For now: returns demo job postings with "trend_score"
    has role: str;

    can start with `root entry {
        jp1 = here ++> JobPosting(
            title=self.role,
            company="Demo Corp",
            location="Remote",
            url="https://example.com/jobs/demo",
            trend_score=85
        );

        jp2 = here ++> JobPosting(
            title=(self.role + " (Junior)"),
            company="Starter Ltd",
            location="Nairobi",
            url="https://example.com/jobs/starter",
            trend_score=72
        );

        report [jp1, jp2];
    }
}

walker notifications {
    # alerts if any missing skills exist
    has uid: str;

    can start with `root entry {
        ga = (root spawn gap_analysis(uid=self.uid)).reports[0];
        if "error" in ga { report ga; return; }

        missing = ga["missing_skills"];
        alerts = [];
        for ms in missing {
            alerts.append({
                "type": "MISSING_SKILL",
                "message": ("High-demand skill to add: " + ms.name),
                "skill": ms.name
            });
        }

        report {
            "role": ga["role"].title,
            "alerts": alerts
        };
    }
}

#########################
# Bootstrap
#########################
with entry {
    # no boot data required
}
