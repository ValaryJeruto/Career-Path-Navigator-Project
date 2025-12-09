"""Frontend for Career Path Navigator — built with Jac CL"""

import from @cl.web {
    Page,
    Text,
    Input,
    Button,
    VStack,
    HStack,
    Card,
    Divider,
    Spacer
}

# Import JacClient for frontend → backend communication
import from @cl.jacclient {
    SpawnClient
}

# Create a client pointing to backend running on 8000
glob api_client = SpawnClient(
    base_url="http://localhost:8000"
)

# ============================================================
#  MAIN PAGE COMPONENT
# ============================================================

cl component App {
    has name: str = "";
    has email: str = "";
    has headline: str = "";
    has resume_text: str = "";
    has skills_text: str = "";

    has result: dict = {};

    # Call backend walker: careerApi
    async def run_api(self) {
        data = {
            "name": self.name,
            "email": self.email,
            "headline": self.headline,
            "resume_text": self.resume_text,
            "skills_text": self.skills_text,
            "interests_text": "",
            "goal_role": "Software Engineer"
        };

        self.result = await api_client.spawn(
            walker="careerApi",
            data=data
        );
    }

    render {
        Page(
            title="Career Path Navigator",
            body=VStack([
                Card(
                    VStack([
                        Text("Career Path Navigator", size="xl", bold=True),
                        Divider(),

                        VStack([
                            Text("Full Name"),
                            Input(value=self.name, on_input={self.name = @event}),
                            
                            Text("Email"),
                            Input(value=self.email, on_input={self.email = @event}),

                            Text("Headline / Summary"),
                            Input(value=self.headline, on_input={self.headline = @event}),

                            Text("Resume Text"),
                            Input(type="textarea", rows=5, 
                                  value=self.resume_text, 
                                  on_input={self.resume_text = @event}),

                            Text("Skills (comma-separated)"),
                            Input(value=self.skills_text, on_input={self.skills_text = @event}),

                            Spacer(height=10),
                            Button(
                                label="Generate Career Path",
                                on_click={ self.run_api() }
                            )
                        ])
                    ])
                ),

                Divider(),
                self.render_result()
            ])
        )
    }

    cl component render_result {
        render {
            if not self.result {
                Text("Fill the form and click Generate.", size="sm")
            }
            else:
                VStack([
                    Text("Career Path Result", size="lg", bold=True),
                    Divider(),

                    Text("Suggested Roles:", bold=True),
                    Text(str(self.result.get("graph", {}).get("roles", []))),

                    Divider(),

                    Text("Missing Skills:", bold=True),
                    Text(str(self.result.get("missing_skills", []))),

                    Divider(),

                    Text("Recommended Courses:", bold=True),
                    Text(str(self.result.get("recommended_courses", []))),

                    Divider(),

                    Text("Job Market Summary:", bold=True),
                    Text(str(self.result.get("job_market_summary", {})))
                ])
        }
    }
}
