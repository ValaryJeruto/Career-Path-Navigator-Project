# backend/walkers/resume_parser.jac
import from .nodes{node}
import from .edges{edge}

walker resume_parser {
    has resume_text: str;
    has extracted: list[dict] = [];

    can start with `root entry {
        # Hackathon-safe extraction (no external APIs):
        # Simple keyword scan. You can expand this list anytime.
        known = [
            "Python","SQL","Git","Linux","Docker","Kubernetes","FastAPI",
            "Machine Learning","Data Science","Statistics","React","JavaScript",
            "Networking","Cybersecurity","Cloud","AWS","Azure","GCP"
        ];

        txt = self.resume_text.lower();

        for k in known {
            if k.lower() in txt {
                self.extracted.append({"name": k, "level": 2, "evidence": "resume"});
            }
        }

        report {"skills": self.extracted};
    }
}
