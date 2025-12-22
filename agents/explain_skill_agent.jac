import from byllm.llm { Model }

glob llm = Model(
    model_name="gemini/gemini-2.0-flash",
    verbose=false
);

walker explain_skill_agent {
    has skill_name: str;
    has role_name: str;

    can explain with `root entry {

        prompt = "Explain why the skill " + self.skill_name +
                 " is important for the role " + self.role_name + ".";

        text = llm.complete(prompt);

        result = {
            "skill": self.skill_name,
            "role": self.role_name,
            "explanation": text
        };

        report result;
    }
}
