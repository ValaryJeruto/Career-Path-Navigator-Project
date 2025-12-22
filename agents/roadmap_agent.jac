walker generate_learning_plan {
    has user_id: str;
    has target_role: str;

    can generate with `root entry {

        roadmap = [
            "Learn Python fundamentals",
            "Practice SQL queries",
            "Study basic statistics"
        ];

        report roadmap;
    }
}
