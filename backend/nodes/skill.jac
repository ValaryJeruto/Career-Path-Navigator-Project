"""Skill node: represents a concrete skill like 'Python', 'React', etc."""

node Skill {
    has name: str;
    has category: str = "";         # e.g. 'programming', 'data', 'soft-skill'
    has level: str = "beginner";    # beginner / intermediate / advanced
}
