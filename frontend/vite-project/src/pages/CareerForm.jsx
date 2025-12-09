import { useState } from "react";
import { runCareerNavigator } from "../services/careerService";


export default function CareerForm() {
  const [name, setName] = useState("");
  const [email, setEmail] = useState("");
  const [skills, setSkills] = useState("");
  const [interests, setInterests] = useState("");
  const [goalRole, setGoalRole] = useState("");

  const [result, setResult] = useState(null);
  const [loading, setLoading] = useState(false);

  const onSubmit = async (e) => {
    e.preventDefault();
    setLoading(true);

    const payload = {
      name,
      email,
      skills_text: skills,
      interests_text: interests,
      goal_role: goalRole,
    };

    try {
      const data = await runCareerNavigator(payload);
      setResult(data);
    } catch (err) {
      alert("Something went wrong. Check console.");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div style={{ padding: "2rem" }}>
      <h1>Career Path Navigator</h1>

      <form onSubmit={onSubmit} style={{ marginBottom: "2rem" }}>
        <input
          type="text"
          placeholder="Full Name"
          value={name}
          onChange={(e) => setName(e.target.value)}
        /><br /><br />

        <input
          type="email"
          placeholder="Email Address"
          value={email}
          onChange={(e) => setEmail(e.target.value)}
        /><br /><br />

        <textarea
          placeholder="Skills (comma separated)"
          value={skills}
          onChange={(e) => setSkills(e.target.value)}
        /><br /><br />

        <textarea
          placeholder="Interests (comma separated)"
          value={interests}
          onChange={(e) => setInterests(e.target.value)}
        /><br /><br />

        <input
          type="text"
          placeholder="Goal Role (e.g. Data Analyst)"
          value={goalRole}
          onChange={(e) => setGoalRole(e.target.value)}
        /><br /><br />

        <button type="submit" disabled={loading}>
          {loading ? "Processing..." : "Generate Career Path"}
        </button>
      </form>

      {result && (
        <div>
          <h2>Career Navigation Results</h2>

          <h3>User Info</h3>
          <pre>{JSON.stringify(result.user, null, 2)}</pre>

          <h3>Suggested Roles</h3>
          <ul>
            {result.suggested_roles.map((r) => (
              <li key={r}>{r}</li>
            ))}
          </ul>

          <h3>Missing Skills</h3>
          <ul>
            {result.missing_skills.map((s) => (
              <li key={s}>{s}</li>
            ))}
          </ul>

          <h3>Recommended Courses</h3>
          {result.recommended_courses.map((c, index) => (
            <div key={index}>
              <strong>{c.title}</strong> — {c.provider}<br />
              <a href={c.url} target="_blank">View Course</a>
              <hr />
            </div>
          ))}

          <h3>Job Matches</h3>
          {result.matched_jobs.map((j, index) => (
            <div key={index}>
              <strong>{j.title}</strong> — {j.company}, {j.location}<br />
              <a href={j.url} target="_blank">Apply</a>
              <hr />
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
