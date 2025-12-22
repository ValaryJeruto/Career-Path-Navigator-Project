##################################################
# Career Path Navigator - FRONTEND (Jac-Client)
##################################################

cl import from react {
    useEffect,
    useState
}

# We DO NOT use @jac-client/utils (you were getting npm 404).
# We import local helpers instead.
cl import from "./src/jac_utils.js" {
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

cl {

    ################################
    # Navigation
    ################################
    def Navigation() -> any {
        navigate = useNavigate();

        def logout(e: any) -> None {
            e.preventDefault();
            jacLogout();
            navigate("/login");
        }

        return <div
            style={{
                "padding": "12px 16px",
                "background": "#0f172a",
                "color": "#ffffff",
                "display": "flex",
                "justifyContent": "space-between",
                "alignItems": "center"
            }}
        >
            <div style={{"fontWeight":"700"}}>
                Career Path Navigator
            </div>

            <div style={{"display":"flex","gap":"12px","alignItems":"center"}}>
                {(
                    <>
                        <Link to="/dashboard" style={{"color":"#fff","textDecoration":"none"}}>
                            Dashboard
                        </Link>
                        <button
                            onClick={logout}
                            style={{
                                "background":"#fff",
                                "color":"#0f172a",
                                "border":"none",
                                "padding":"6px 10px",
                                "borderRadius":"6px",
                                "cursor":"pointer",
                                "fontWeight":"600"
                            }}
                        >
                            Logout
                        </button>
                    </>
                ) if jacIsLoggedIn() else (
                    <>
                        <Link to="/login" style={{"color":"#fff","textDecoration":"none"}}>Login</Link>
                        <Link to="/signup" style={{"color":"#fff","textDecoration":"none"}}>Sign Up</Link>
                    </>
                )}
            </div>
        </div>;
    }

    ################################
    # Login
    ################################
    def LoginPage() -> any {
        [email, setEmail] = useState("");
        [password, setPassword] = useState("");
        [error, setError] = useState("");
        navigate = useNavigate();

        async def submit(e: any) -> None {
            e.preventDefault();
            setError("");
            if not email or not password {
                setError("Enter email and password");
                return;
            }
            ok = await jacLogin(email, password);
            if ok {
                navigate("/dashboard");
            } else {
                setError("Invalid credentials");
            }
        }

        return <div style={{"maxWidth":"420px","margin":"24px auto","padding":"16px"}}>
            <h2>Login</h2>
            {(<div style={{"color":"#dc2626","marginBottom":"8px"}}>{error}</div>) if error else None}
            <form onSubmit={submit} style={{"display":"grid","gap":"10px"}}>
                <input
                    value={email}
                    placeholder="Email"
                    onChange={lambda e: any -> None { setEmail(e.target.value); }}
                />
                <input
                    type="password"
                    value={password}
                    placeholder="Password"
                    onChange={lambda e: any -> None { setPassword(e.target.value); }}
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

        async def submit(e: any) -> None {
            e.preventDefault();
            setError("");
            if not email or not password {
                setError("Enter email and password");
                return;
            }
            res = await jacSignup(email, password);
            if res["success"] {
                navigate("/dashboard");
            } else {
                setError(res["error"] if res["error"] else "Signup failed");
            }
        }

        return <div style={{"maxWidth":"420px","margin":"24px auto","padding":"16px"}}>
            <h2>Sign Up</h2>
            {(<div style={{"color":"#dc2626","marginBottom":"8px"}}>{error}</div>) if error else None}
            <form onSubmit={submit} style={{"display":"grid","gap":"10px"}}>
                <input
                    value={email}
                    placeholder="Email"
                    onChange={lambda e: any -> None { setEmail(e.target.value); }}
                />
                <input
                    type="password"
                    value={password}
                    placeholder="Password"
                    onChange={lambda e: any -> None { setPassword(e.target.value); }}
                />
                <button type="submit">Create Account</button>
            </form>
        </div>;
    }

    ################################
    # Dashboard
    ################################
    def Dashboard() -> any {
        if not jacIsLoggedIn() {
            return <Navigate to="/login" />;
        }

        [skill, setSkill] = useState("");
        [level, setLevel] = useState(1);
        [role, setRole] = useState("");
        [profileData, setProfileData] = useState(None);
        [gapData, setGapData] = useState(None);
        [courseData, setCourseData] = useState(None);
        [notifData, setNotifData] = useState(None);
        [status, setStatus] = useState("Loading...");

        async def refreshAll() -> None {
            # Always ensure profile exists first
            root spawn ensure_profile(uid="me", name="User");
            p = root spawn read_profile(uid="me");
            setProfileData(p.reports[0]);

            ga = root spawn gap_analysis(uid="me");
            setGapData(ga.reports[0]);

            rc = root spawn recommend_courses(uid="me");
            setCourseData(rc.reports[0]);

            nf = root spawn notifications(uid="me");
            setNotifData(nf.reports[0]);

            setStatus("Ready");
        }

        useEffect(
            lambda -> None {
                async def boot() -> None { await refreshAll(); }
                boot();
            },
            []
        );

        async def addSkillNow() -> None {
            if not skill.trim() { return; }
            root spawn add_skill(uid="me", skill=skill.trim(), level=level);
            setSkill("");
            await refreshAll();
        }

        async def setRoleNow() -> None {
            if not role.trim() { return; }
            # seed requirements to make gap analysis meaningful (demo)
            root spawn set_target_role(uid="me", role=role.trim());
            root spawn seed_role_requirements(role=role.trim());
            setRole("");
            await refreshAll();
        }

        return <div style={{"maxWidth":"980px","margin":"18px auto","padding":"16px"}}>
            <h1>Dashboard</h1>
            <div style={{"color":"#475569","marginBottom":"12px"}}>Status: {status}</div>

            <div style={{"display":"grid","gridTemplateColumns":"1fr 1fr","gap":"16px"}}>
                <div style={{"padding":"12px","border":"1px solid #e5e7eb","borderRadius":"10px"}}>
                    <h3>Update Skills</h3>
                    <div style={{"display":"flex","gap":"8px","marginBottom":"8px"}}>
                        <input
                            value={skill}
                            placeholder="e.g. React"
                            onChange={lambda e: any -> None { setSkill(e.target.value); }}
                            style={{"flex":"1"}}
                        />
                        <select
                            value={level}
                            onChange={lambda e: any -> None { setLevel(int(e.target.value)); }}
                        >
                            <option value="1">Level 1</option>
                            <option value="2">Level 2</option>
                            <option value="3">Level 3</option>
                            <option value="4">Level 4</option>
                            <option value="5">Level 5</option>
                        </select>
                        <button onClick={addSkillNow}>Add</button>
                    </div>

                    <div style={{"fontSize":"13px","color":"#64748b"}}>
                        Skills saved to your OSP graph instantly.
                    </div>
                </div>

                <div style={{"padding":"12px","border":"1px solid #e5e7eb","borderRadius":"10px"}}>
                    <h3>Target Role</h3>
                    <div style={{"display":"flex","gap":"8px","marginBottom":"8px"}}>
                        <input
                            value={role}
                            placeholder="e.g. Frontend Developer"
                            onChange={lambda e: any -> None { setRole(e.target.value); }}
                            style={{"flex":"1"}}
                        />
                        <button onClick={setRoleNow}>Set</button>
                    </div>
                    <div style={{"fontSize":"13px","color":"#64748b"}}>
                        Sets role + seeds demo requirements (so gap analysis works).
                    </div>
                </div>
            </div>

            <div style={{"display":"grid","gridTemplateColumns":"1fr 1fr","gap":"16px","marginTop":"16px"}}>
                <div style={{"padding":"12px","border":"1px solid #e5e7eb","borderRadius":"10px"}}>
                    <h3>Skill Gaps</h3>
                    <pre style={{"whiteSpace":"pre-wrap"}}>{JSON.stringify(gapData, None, 2)}</pre>
                </div>

                <div style={{"padding":"12px","border":"1px solid #e5e7eb","borderRadius":"10px"}}>
                    <h3>Recommended Path (Courses)</h3>
                    <pre style={{"whiteSpace":"pre-wrap"}}>{JSON.stringify(courseData, None, 2)}</pre>
                </div>
            </div>

            <div style={{"marginTop":"16px","padding":"12px","border":"1px solid #e5e7eb","borderRadius":"10px"}}>
                <h3>Notifications</h3>
                <pre style={{"whiteSpace":"pre-wrap"}}>{JSON.stringify(notifData, None, 2)}</pre>
            </div>

            <div style={{"marginTop":"16px","padding":"12px","border":"1px solid #e5e7eb","borderRadius":"10px"}}>
                <h3>Raw Profile Snapshot</h3>
                <pre style={{"whiteSpace":"pre-wrap"}}>{JSON.stringify(profileData, None, 2)}</pre>
            </div>
        </div>;
    }

    ################################
    # Home
    ################################
    def Home() -> any {
        return <Navigate to="/dashboard" />;
    }

    ################################
    # App
    ################################
    def app() -> any {
        return <Router>
            <Navigation />
            <Routes>
                <Route path="/" element={<Home />} />
                <Route path="/login" element={<LoginPage />} />
                <Route path="/signup" element={<SignupPage />} />
                <Route path="/dashboard" element={<Dashboard />} />
            </Routes>
        </Router>;
    }
    
}
