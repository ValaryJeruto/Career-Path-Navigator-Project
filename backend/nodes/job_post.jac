"""JobPosting node: external job opportunities."""

node JobPosting {
    has title: str;
    has company: str = "";
    has location: str = "";
    has url: str = "";
    has source: str = "";           # e.g. 'LinkedIn', 'Indeed'
}
