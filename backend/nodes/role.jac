"""Role node: target or recommended roles."""

node Role {
    has title: str;
    has description: str = "";
    has seniority: str = "";        # e.g. 'junior', 'mid', 'senior'
}
