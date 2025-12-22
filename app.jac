##################################################
# Smart Career Path Navigator (Full Stack)
# Backend (JacLang) + Frontend (Jac-Client) in ONE app.jac
##################################################

cl import from react {
    useState,
    useEffect
}

cl import from "@jac-client/utils" {
    Router,
    Routes,
    Route,
    Link,
    Navigate,
    useNavigate,
    jacSignup,
    jacLogin,
    jacLogout,
    jacIsLoggedIn
}

#########################
# Backend Graph Models
#########################

node UserProfile {
    has uid: str;
    has name: str;
}

node Skill {
    has name: str;
}

node Role {
    has title: str;
}

node Course {
    has title: str;
    has provider: str = "Open";
    has url: str = "";
}

node Certification {
    has title: str;
    has issuer: str = "Open";
}

node ProjectResource {
    has title: str;
    has url: str = "";
}

node JobPosting {
    has title: str;
    has company: str = "";
    has location: str = "";
    has url: str = "";
    has demand_score: int = 50;   # 0-100
    has summary: str = "";
}

#########################
# Edges
#########################

edge HasSkill {}                # UserProfile -> Skill
edge InterestedIn {}            # UserProfile -> Skill
edge TargetsRole {}             # UserProfile -> Role

edge RequiresSkill {}           # Role -> Skill
edge SkillToCourse {}           # Skill -> Course
edge CourseToRole {}            # Course -> Role
edge CourseToCert {}            # Course -> Certification

edge CompletedCourse {}         # UserProfile -> Course
edge EarnedCert {}              # UserProfile -> Certification

edge JobRequiresSkill {}        # JobPosting -> Skill

#########################
# Backend Seed Data
#########################

walker seed_catalog {
    can start with `root entry {

        # Skills
        s_js   = here ++> Skill(name="JavaScript");
        s_react= here ++> Skill(name="React");
        s_git  = here ++> Skill(name="Git");
        s_api  = here ++> Skill(name="REST APIs");
        s_sql  = here ++> Skill(name="SQL");
        s_ds   = here ++> Skill(name="Data Structures");

        # Roles
        r_fe   = here ++> Role(title="Frontend Developer");
        r_fs   = here ++> Role(title="Full Stack Developer");
        r_de   = here ++> Role(title="Data Engineer");

        # Role requirements
        r_fe +>: RequiresSkill :+> [s_js, s_react, s_git];
        r_fs +>: RequiresSkill :+> [s_js, s_react, s_git, s_api, s_sql];
        r_de +>: RequiresSkill :+> [s_sql, s_api, s_ds];

        # Courses
        c_js = here ++> Course(
            title="JavaScript Fundamentals",
            provider="Open",
            url="https://developer.mozilla.org/"
        );
        c_react = here ++> Course(
            title="React Basics",
            provider="Open",
            url="https://react.dev/"
        );
        c_git = here ++> Course(
            title="Git & GitHub Essentials",
            provider="Open",
            url="https://git-scm.com/docs"
        );
        c_api = here ++> Course(
            title="REST API Basics",
            provider="Open",
            url="https://www.redhat.com/en/topics/api/what-is-a-rest-api"
        );
        c_sql = here ++> Course(
            title="SQL Basics",
            provider="Open",
            url="https://www.w3schools.com/sql/"
        );

        # Map skills -> courses
        s_js +>: SkillToCourse :+> c_js;
        s_react +>: SkillToCourse :+> c_react;
        s_git +>: SkillToCourse :+> c_git;
        s_api +>: SkillToCourse :+> c_api;
        s_sql +>: SkillToCourse :+> c_sql;

        # Courses -> roles (helps build a timeline)
        c_js +>: CourseToRole :+> [r_fe, r_fs];
        c_react +>: CourseToRole :+> [r_fe, r_fs];
        c_git +>: CourseToRole :+> [r_fe, r_fs];
        c_api +>: CourseToRole :+> [r_fs, r_de];
        c_sql +>: CourseToRole :+> [r_fs, r_de];

        # Sample jobs (mock)
        j1 = here ++> JobPosting(
            title="Junior Frontend Developer",
            company="Example Co",
            location="Remote",
            url="https://example.com/job/frontend",
            demand_score=72,
            summary="React + JS fundamentals. Git required."
        );
        j1 +>: JobRequiresSkill :+> [s_js, s_react, s_git];

        j2 = here ++> JobPosting(
            title="Full Stack Developer",
            company="Example Tech",
            location="Nairobi",
            url="https://example.com/job/fullstack",
            demand_score=80,
            summary="React, APIs, SQL, Git."
        );
        j2 +>: JobRequiresSkill :+> [s_js, s_react, s_api, s_sql, s_git];

        report {"ok": true, "seeded": true};
    }
}

#########################
# Backend Walkers (Core)
#########################

walker ensure_profile {
    has uid: str;
    has name: str;

    can start with `root entry {
        profiles = [-->(`?UserProfile(uid==self.uid))];
        if len(profiles) > 0 {
            report profiles[0];
        } else {
            p = here ++> UserProfile(uid=self.uid, name=self.name);
            report p;
        }
    }
}

walker add_skill {
    has uid: str;
    has skill: str;

    can start with `root entry {
        profiles = [-->(`?UserProfile(uid==self.uid))];
        if len(profiles) == 0 {
            report {"error": "Profile not found"};
            return;
        }
        p = profiles[0];

        skills = [-->(`?Skill(name==self.skill))];
        if len(skills) > 0 { s = skills[0]; }
        else { s = here ++> Skill(name=self.skill); }

        p +>: HasSkill :+> s;
        report {"ok": true, "skill": s};
    }
}

walker set_target_role {
    has uid: str;
    has role: str;

    can start with `root entry {
        profiles = [-->(`?UserProfile(uid==self.uid))];
        if len(profiles) == 0 {
            report {"error": "Profile not found"};
            return;
        }
        p = profiles[0];

        roles = [-->(`?Role(title==self.role))];
        if len(roles) > 0 { r = roles[0]; }
        else { r = here ++> Role(title=self.role); }

        # (Optional) could clear previous targets, but keep simple
        p +>: TargetsRole :+> r;
        report {"ok": true, "role": r};
    }
}

walker add_interest {
    has uid: str;
    has skill: str;

    can start with `root entry {
        profiles = [-->(`?UserProfile(uid==self.uid))];
        if len(profiles) == 0 {
            report {"error": "Profile not found"};
            return;
        }
        p = profiles[0];

        skills = [-->(`?Skill(name==self.skill))];
        if len(skills) > 0 { s = skills[0]; }
        else { s = here ++> Skill(name=self.skill); }

        p +>: InterestedIn :+> s;
        report {"ok": true, "interest": s};
    }
}

walker mark_course_complete {
    has uid: str;
    has course_title: str;

    can start with `root entry {
        profiles = [-->(`?UserProfile(uid==self.uid))];
        if len(profiles) == 0 {
            report {"error": "Profile not found"};
            return;
        }
        p = profiles[0];

        courses = [-->(`?Course(title==self.course_title))];
        if len(courses) == 0 {
            report {"error": "Course not found"};
            return;
        }
        c = courses[0];
        p +>: CompletedCourse :+> c;
        report {"ok": true, "course": c};
    }
}

#########################
# Backend Walkers (Analysis)
#########################

walker gap_analysis {
    has uid: str;

    can start with `root entry {
        profiles = [-->(`?UserProfile(uid==self.uid))];
        if len(profiles) == 0 {
            report {"error": "Profile not found"};
            return;
        }
        p = profiles[0];

        # Collect user skills
        user_skills = [p -->(`?Skill)];
        user_skill_names = [];
        for s in user_skills {
            user_skill_names.append(s.name);
        }

        # Pick the latest target role if many (simple: take last)
        targets = [p -->(`?Role)];
        if len(targets) == 0 {
            report {"error": "No target role set"};
            return;
        }
        target_role = targets[len(targets) - 1];

        required = [target_role -->(`?Skill)];
        missing = [];
        for rs in required {
            if rs.name not in user_skill_names {
                missing.append(rs);
            }
        }

        report {
            "target_role": target_role,
            "user_skills": user_skills,
            "missing_skills": missing
        };
    }
}

walker generate_roadmap {
    has uid: str;

    can start with `root entry {
        # Reuse gap analysis results
        profiles = [-->(`?UserProfile(uid==self.uid))];
        if len(profiles) == 0 {
            report {"error": "Profile not found"};
            return;
        }
        p = profiles[0];

        targets = [p -->(`?Role)];
        if len(targets) == 0 {
            report {"error": "No target role set"};
            return;
        }
        target_role = targets[len(targets) - 1];

        user_skills = [p -->(`?Skill)];
        user_skill_names = [];
        for s in user_skills { user_skill_names.append(s.name); }

        required = [target_role -->(`?Skill)];
        missing = [];
        for rs in required {
            if rs.name not in user_skill_names {
                missing.append(rs);
            }
        }

        # Build a simple step plan:
        # For each missing skill, suggest courses connected to that skill
        steps = [];
        for ms in missing {
            cs = [ms -->(`?Course)];
            step = {
                "skill": ms.name,
                "recommended_courses": cs
            };
            steps.append(step);
        }

        report {
            "target_role": target_role,
            "missing_skills": missing,
            "steps": steps
        };
    }
}

walker read_dashboard {
    has uid: str;

    can start with `root entry {
        profiles = [-->(`?UserProfile(uid==self.uid))];
        if len(profiles) == 0 {
            report {"error": "Profile not found"};
            return;
        }
        p = profiles[0];

        skills = [p -->(`?Skill)];
        interests = [p -->(`?Skill) <-:InterestedIn];
        targets = [p -->(`?Role)];
        completed = [p -->(`?Course)];

        # Latest target role
        target_role = None;
        if len(targets) > 0 {
            target_role = targets[len(targets) - 1];
        }

        # Jobs: show top 5 by demand_score (mock list is small)
        jobs = [-->(`?JobPosting)];
        # simple sort (bubble-ish for tiny lists)
        for i in range(0, len(jobs)) {
            for j in range(i + 1, len(jobs)) {
                if jobs[j].demand_score > jobs[i].demand_score {
                    tmp = jobs[i];
                    jobs[i] = jobs[j];
                    jobs[j] = tmp;
                }
            }
        }
        top_jobs = jobs[0:5];

        report {
            "profile": p,
            "skills": skills,
            "interests": interests,
            "target_role": target_role,
            "completed_courses": completed,
            "top_jobs": top_jobs
        };
    }
}

#########################
# Frontend (Jac-Client UI)
#########################

cl {

    ################################
    # Navigation
    ################################
    def Navigation() -> any {
        navigate = useNavigate();

        def handleLogout(e: any) -> None {
            e.preventDefault();
            jacLogout();
            navigate("/login");
        }

        return <nav
            style={{
                "padding": "12px 24px",
                "background": "#0f172a",
                "color": "#ffffff",
                "display": "flex",
                "justifyContent": "space-between"
            }}
        >
            <div style={{"fontWeight": "700"}}>
                Career Path Navigator
            </div>

            <div style={{"display": "flex", "gap": "16px"}}>
                {(
                    <>
                        <Link to="/dashboard" style={{"color": "#ffffff", "textDecoration": "none"}}>
                            Dashboard
                        </Link>
                        <Link to="/roadmap" style={{"color": "#ffffff", "textDecoration": "none"}}>
                            Roadmap
                        </Link>
                        <button
                            onClick={handleLogout}
                            style={{
                                "background": "none",
                                "color": "#ffffff",
                                "border": "1px solid #ffffff",
                                "padding": "2px 10px",
                                "borderRadius": "6px",
                                "cursor": "pointer"
                            }}
                        >
                            Logout
                        </button>
                    </>
                ) if jacIsLoggedIn() else (
                    <>
                        <Link to="/login" style={{"color": "#ffffff", "textDecoration": "none"}}>Login</Link>
                        <Link to="/signup" style={{"color": "#ffffff", "textDecoration": "none"}}>Sign Up</Link>
                    </>
                )}
            </div>
        </nav>;
    }

    ################################
    # Login
    ################################
    def LoginPage() -> any {
        [email, setEmail] = useState("");
        [password, setPassword] = useState("");
        [error, setError] = useState("");
        navigate = useNavigate();

        async def handleLogin(e: any) -> None {
            e.preventDefault();
            setError("");
            if not email or not password {
                setError("Please fill in all fields");
                return;
            }
            ok = await jacLogin(email, password);
            if ok {
                navigate("/dashboard");
            } else {
                setError("Invalid credentials");
            }
        }

        return <div style={{"padding": "24px"}}>
            <h2>Login</h2>
            {(<div style={{"color":"#dc2626"}}>{error}</div>) if error else None}
            <form onSubmit={handleLogin} style={{"display":"grid","gap":"10px","maxWidth":"320px"}}>
                <input
                    value={email}
                    onChange={lambda e: any -> None { setEmail(e.target.value); }}
                    placeholder="Email"
                />
                <input
                    type="password"
                    value={password}
                    onChange={lambda e: any -> None { setPassword(e.target.value); }}
                    placeholder="Password"
                />
                <button type="submit">Login</button>
            </form>
        </div>;
    }

    ################################
    # Signup
    ################################
    def SignupPage() -> any {
        [email, setEmail] = useState("");
        [password, setPassword] = useState("");
        [error, setError] = useState("");
        navigate = useNavigate();

        async def handleSignup(e: any) -> None {
            e.preventDefault();
            setError("");
            if not email or not password {
                setError("Please fill in all fields");
                return;
            }
            result = await jacSignup(email, password);
            if result["success"] {
                navigate("/dashboard");
            } else {
                setError(result["error"] if result["error"] else "Signup failed");
            }
        }

        return <div style={{"padding":"24px"}}>
            <h2>Create Account</h2>
            {(<div style={{"color":"#dc2626"}}>{error}</div>) if error else None}
            <form onSubmit={handleSignup} style={{"display":"grid","gap":"10px","maxWidth":"320px"}}>
                <input
                    value={email}
                    onChange={lambda e: any -> None { setEmail(e.target.value); }}
                    placeholder="Email"
                />
                <input
                    type="password"
                    value={password}
                    onChange={lambda e: any -> None { setPassword(e.target.value); }}
                    placeholder="Password"
                />
                <button type="submit">Sign Up</button>
            </form>
        </div>;
    }

    ################################
    # Dashboard (Profile + Forms + Notifications)
    ################################
    def Dashboard() -> any {
        if not jacIsLoggedIn() {
            return <Navigate to="/login" />;
        }

        [skill, setSkill] = useState("");
        [interest, setInterest] = useState("");
        [role, setRole] = useState("");
        [dash, setDash] = useState(null);
        [note, setNote] = useState("");

        async def loadAll() -> None {
            # IMPORTANT: use root spawn to avoid Spawn constructor errors
            root spawn ensure_profile(uid="me", name="User");
            result = root spawn read_dashboard(uid="me");
            if result.reports and len(result.reports) > 0 {
                setDash(result.reports[0]);
            }
        }

        useEffect(
            lambda -> None {
                async def boot() -> None {
                    # Seed once (safe to call multiple times; duplicates possible in this simple seed)
                    root spawn seed_catalog();
                    await loadAll();
                    setNote("Tip: Add skills + set a target role to see your gap analysis.");
                }
                boot();
            },
            []
        );

        async def addSkillNow() -> None {
            if not skill or not skill.trim() { return; }
            root spawn add_skill(uid="me", skill=skill.trim());
            setSkill("");
            setNote("Skill added ✅");
            await loadAll();
        }

        async def addInterestNow() -> None {
            if not interest or not interest.trim() { return; }
            root spawn add_interest(uid="me", skill=interest.trim());
            setInterest("");
            setNote("Interest saved ✅");
            await loadAll();
        }

        async def setRoleNow() -> None {
            if not role or not role.trim() { return; }
            root spawn set_target_role(uid="me", role=role.trim());
            setRole("");
            setNote("Target role updated ✅");
            await loadAll();
        }

        # Notification example: show top demand job skill hint
        notify = None;
        if dash and dash.top_jobs and len(dash.top_jobs) > 0 {
            topJob = dash.top_jobs[0];
            notify = <div style={{
                "marginTop":"12px",
                "padding":"10px",
                "background":"#fef9c3",
                "border":"1px solid #fde68a",
                "borderRadius":"8px"
            }}>
                <b>Market Alert:</b> High demand role trending: {topJob.title} (score {topJob.demand_score})
            </div>;
        }

        return <div style={{"padding":"24px","maxWidth":"1000px","margin":"0 auto"}}>
            <h1>Dashboard</h1>

            {(<div style={{"marginBottom":"10px","color":"#334155"}}>{note}</div>) if note else None}

            <div style={{"display":"grid","gridTemplateColumns":"1fr 1fr","gap":"16px"}}>
                <div style={{"padding":"14px","border":"1px solid #e5e7eb","borderRadius":"10px"}}>
                    <h3>Add Skill</h3>
                    <input
                        value={skill}
                        onChange={lambda e: any -> None { setSkill(e.target.value); }}
                        placeholder="e.g., React"
                        style={{"width":"100%","marginBottom":"8px"}}
                    />
                    <button onClick={addSkillNow}>Add</button>
                </div>

                <div style={{"padding":"14px","border":"1px solid #e5e7eb","borderRadius":"10px"}}>
                    <h3>Add Interest</h3>
                    <input
                        value={interest}
                        onChange={lambda e: any -> None { setInterest(e.target.value); }}
                        placeholder="e.g., Data Engineering"
                        style={{"width":"100%","marginBottom":"8px"}}
                    />
                    <button onClick={addInterestNow}>Save</button>
                </div>

                <div style={{"padding":"14px","border":"1px solid #e5e7eb","borderRadius":"10px"}}>
                    <h3>Set Target Role</h3>
                    <input
                        value={role}
                        onChange={lambda e: any -> None { setRole(e.target.value); }}
                        placeholder="e.g., Full Stack Developer"
                        style={{"width":"100%","marginBottom":"8px"}}
                    />
                    <button onClick={setRoleNow}>Set Role</button>
                </div>

                <div style={{"padding":"14px","border":"1px solid #e5e7eb","borderRadius":"10px"}}>
                    <h3>Quick View</h3>
                    <div style={{"fontSize":"14px","color":"#334155"}}>
                        Target role: {dash.target_role.title if dash and dash.target_role else "—"}
                    </div>
                    <div style={{"marginTop":"8px","fontSize":"14px","color":"#334155"}}>
                        Skills count: {dash.skills.length if dash and dash.skills else 0}
                    </div>
                </div>
            </div>

            {notify}

            <div style={{"marginTop":"18px","padding":"14px","border":"1px solid #e5e7eb","borderRadius":"10px"}}>
                <h3>Raw Profile Data</h3>
                <pre style={{"whiteSpace":"pre-wrap"}}>
                    {JSON.stringify(dash, null, 2)}
                </pre>
            </div>
        </div>;
    }

    ################################
    # Roadmap Page (Gap + Timeline)
    ################################
    def Roadmap() -> any {
        if not jacIsLoggedIn() {
            return <Navigate to="/login" />;
        }

        [plan, setPlan] = useState(null);
        [error, setError] = useState("");

        useEffect(
            lambda -> None {
                async def loadPlan() -> None {
                    setError("");
                    result = root spawn generate_roadmap(uid="me");
                    if result.reports and len(result.reports) > 0 {
                        if result.reports[0].error {
                            setError(result.reports[0].error);
                        } else {
                            setPlan(result.reports[0]);
                        }
                    }
                }
                loadPlan();
            },
            []
        );

        if error {
            return <div style={{"padding":"24px"}}>
                <h2>Roadmap</h2>
                <div style={{"color":"#dc2626"}}>{error}</div>
                <p>Go to Dashboard and set a target role first.</p>
            </div>;
        }

        return <div style={{"padding":"24px","maxWidth":"1000px","margin":"0 auto"}}>
            <h2>Roadmap</h2>

            <div style={{"marginBottom":"10px","color":"#334155"}}>
                This timeline is generated from your missing skills → recommended courses.
            </div>

            {(
                <div style={{"padding":"12px","color":"#64748b"}}>
                    No roadmap yet. Set a target role first.
                </div>
            ) if not plan else (
                <div style={{"display":"grid","gap":"12px"}}>
                    <div style={{"padding":"12px","border":"1px solid #e5e7eb","borderRadius":"10px"}}>
                        <b>Target Role:</b> {plan.target_role.title}
                    </div>

                    {plan.steps.map(lambda step: any -> any {
                        courses = step.recommended_courses;
                        return <div
                            key={step.skill}
                            style={{
                                "padding":"12px",
                                "border":"1px solid #e5e7eb",
                                "borderRadius":"10px"
                            }}
                        >
                            <div style={{"fontWeight":"700"}}>
                                Step: Learn {step.skill}
                            </div>

                            <div style={{"marginTop":"6px","color":"#334155"}}>
                                Recommended Courses:
                            </div>

                            <ul>
                                {(
                                    <li style={{"color":"#64748b"}}>No course mapped yet.</li>
                                ) if not courses or courses.length == 0 else (
                                    courses.map(lambda c: any -> any {
                                        return <li key={c._jac_id}>
                                            {c.title} — {c.provider}
                                            {(" ( " + c.url + " )") if c.url else ""}
                                        </li>;
                                    })
                                )}
                            </ul>
                        </div>;
                    })}
                </div>
            )}
        </div>;
    }

    ################################
    # Home
    ################################
    def Home() -> any {
        if jacIsLoggedIn() {
            return <Navigate to="/dashboard" />;
        }
        return <Navigate to="/login" />;
    }

    ################################
    # App Root
    ################################
    def app() -> any {
        return <Router>
            <div style={{"fontFamily":"system-ui, sans-serif"}}>
                <Navigation />
                <Routes>
                    <Route path="/" element={<Home />} />
                    <Route path="/login" element={<LoginPage />} />
                    <Route path="/signup" element={<SignupPage />} />
                    <Route path="/dashboard" element={<Dashboard />} />
                    <Route path="/roadmap" element={<Roadmap />} />
                </Routes>
            </div>
        </Router>;
    }
}

#########################
# Bootstrap
#########################

with entry {
    # You can keep this empty.
    # The frontend calls seed_catalog() on first load.
}
