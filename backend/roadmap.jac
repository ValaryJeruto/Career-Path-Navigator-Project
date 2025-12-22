walker generate_roadmap {
    has missing_skills: list;

    can start with `root entry {
        steps = [
            f"Learn {s} (2 weeks)" for s in self.missing_skills
        ];

        report {
            "roadmap": steps
        };
    }
}
