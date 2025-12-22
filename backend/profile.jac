"""Profile walkers"""

import nodes;
import edges;

walker EnsureUser {
    has uid: str;
    has name: str = "Demo User";
    has target_role: str = "ML Engineer";
    has interests: list[str] = ["AI", "Backend"];

    can start with `root entry {
        existing = [root-->(`?User(uid=self.uid))];
        if not existing {
            u = User(
                uid=self.uid,
                name=self.name,
                target_role=self.target_role,
                interests=self.interests
            );
            root ++> u;
            grant(u, level=ConnectPerm);
        }
    }
}
