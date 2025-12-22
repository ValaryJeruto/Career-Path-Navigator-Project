import from models.graph_types {
    Role,
    Skill,
    RequiresSkill
}

with entry {

    # Create role and attach to root
    data_analyst = root ++> Role(
        title="Data Analyst"
    );

    # Create skills with RequiresSkill edges
    python = data_analyst +>:RequiresSkill(
        level="intermediate"
    ):+> Skill(
        name="Python"
    );

    sql = data_analyst +>:RequiresSkill(
        level="intermediate"
    ):+> Skill(
        name="SQL"
    );

    statistics = data_analyst +>:RequiresSkill(
        level="basic"
    ):+> Skill(
        name="Statistics"
    );
}
