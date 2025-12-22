import from models.graph_types {
    Role,
    Skill,
    RequiresSkill
}

with entry {

    # Create role
    data_analyst = root ++> Role(
        title="Data Analyst"
    );

    # Create skills + edges WITH properties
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

    stats = data_analyst +>:RequiresSkill(
        level="basic"
    ):+> Skill(
        name="Statistics"
    );
}
