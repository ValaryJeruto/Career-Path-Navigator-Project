"""Course node: recommended learning resources."""

node Course {
    has title: str;
    has provider: str = "";         # e.g. 'Coursera', 'Udemy'
    has url: str = "";
    has level: str = "";            # e.g. 'beginner', 'intermediate'
}
