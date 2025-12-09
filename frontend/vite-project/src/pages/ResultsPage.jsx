import { useLocation, useNavigate } from "react-router-dom";
import Header from "../components/Header";
import ResultCard from "../components/ResultCard";

export default function Results() {
  const navigate = useNavigate();
  const { state } = useLocation();

  if (!state) {
    return (
      <div>
        <Header />
        <p>No results found. Please try again.</p>
      </div>
    );
  }

  return (
    <div style={{ padding: "20px" }}>
      <Header />

      <h2>Career Recommendations</h2>

      <ResultCard title="Missing Skills" items={state.missing_skills} />
      <ResultCard title="Roadmap" items={state.learning_roadmap?.milestones} />
      <ResultCard title="Courses" items={state.recommended_courses} />
      <ResultCard title="Certifications" items={state.certifications} />
      <ResultCard title="Job Matches" items={state.job_matches} />

      <button onClick={() => navigate("/")}>Back Home</button>
    </div>
  );
}
