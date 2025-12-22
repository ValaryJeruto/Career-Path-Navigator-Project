####################################
# FRONTEND IMPORTS (Todo-style)
####################################
cl import from react {
    useState,
    useEffect
}

cl import from "@jac-client/utils" {
    Router,
    Routes,
    Route,
    Navigate
}

####################################
# BACKEND GRAPH MODELS
####################################

node UserProfile {
    has email: str;
    has skills: list[str] = [];
}

node Role {
    has title: str;
}

node Skill {
    has name: str;
}

edge RequiresSkill {
    has level: str = "basic";
}

####################################
# SEED DATA (CORRECT with entry)
####################################
with entry {
    data_analyst = root ++> Role(
        title="Data Analyst"
    );

    data_analyst +>:RequiresSkill(
        level="intermediate"
    ):+> Skill(name="Python");

    data_analyst +>:RequiresSkill(
        level="intermediate"
    ):+> Skill(name="SQL");

    data_analyst +>:RequiresSkill(
        level="basic"
    ):+> Skill(name="Statistics");
}

####################################
# WALKERS (BACKEND LOGIC)
####################################

walker create_user {
    has email: str;

    can create with `root entry {
        existing = [-->(`?UserProfile)](?email == self.email);
        if not existing {
            user = UserProfile(email=self.email);
            here ++> user;
            report user;
        }
    }
}

walker add_user_skill {
    has email: str;
    has skill: str;

    can add with `root entry {
        user = [-->(`?UserProfile)](?email == self.email);
        if user {
            user[0].skills.append(self.skill);
            report user[0];
        }
    }
}

walker skill_gap_agent {
    has email: str;
    has role_title: str;

    can analyze with `root entry {
        user = [-->(`?UserProfile)](?email == self.email);
        role = [-->(`?Role)](?title == self.role_title);

        owned = [];
        if user {
            owned = user[0].skills;
        }

        required = [role[0] <-[RequiresSkill]- Skill];
        missing = [];

        for s in required {
            if s.name not in owned {
                missing.append(s.name);
            }
        }

        report missing;
    }
}

####################################
# FRONTEND UI (React-style, Todo pattern)
####################################
cl {

    def CareerPage() -> any {
        [email, setEmail] = useState("");
        [skill, setSkill] = useState("");
        [missing, setMissing] = useState([]);

        async def createProfile() -> None {
            root spawn create_user(email=email);
        }

        async def addSkill() -> None {
            if not skill {
                return;
            }
            root spawn add_user_skill(
                email=email,
                skill=skill
            );
            setSkill("");
        }

        async def checkGap() -> None {
            result = root spawn skill_gap_agent(
                email=email,
                role_title="Data Analyst"
            );
            if result.reports {
                setMissing(result.reports[0]);
            }
        }

        return <div
            style={{
                "maxWidth": "600px",
                "margin": "40px auto",
                "fontFamily": "system-ui"
            }}
        >
            <h1>Career Path Navigator</h1>

            <input
                placeholder="Email"
                value={email}
                onChange={lambda e: any -> None { setEmail(e.target.value); }}
                style={{"width": "100%", "marginBottom": "10px"}}
            />

            <button onClick={createProfile}>
                Create Profile
            </button>

            <hr />

            <input
                placeholder="Add a skill (e.g. Python)"
                value={skill}
                onChange={lambda e: any -> None { setSkill(e.target.value); }}
                style={{"width": "100%", "marginBottom": "10px"}}
            />

            <button onClick={addSkill}>
                Add Skill
            </button>

            <hr />

            <button onClick={checkGap}>
                Check Skill Gap (Data Analyst)
            </button>

            <ul>
                {missing.map(lambda s: any -> any {
                    return <li>{s}</li>;
                })}
            </ul>
        </div>;
    }

    def app() -> any {
        return <Router>
            <Routes>
                <Route
                    path="/"
                    element={<CareerPage />}
                />
                <Route
                    path="*"
                    element={<Navigate to="/" />}
                />
            </Routes>
        </Router>;
    }
}