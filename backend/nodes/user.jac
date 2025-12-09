"""User node for the Career Path Navigator graph."""

node User {
    has name: str;
    has email: str;
    has headline: str = "";
    has location: str = "";
    has years_experience: int = 0;
}
