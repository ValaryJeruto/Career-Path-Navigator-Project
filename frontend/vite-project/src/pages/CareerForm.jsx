import { useState } from "react";
import { sendCareerRequest } from "../services/careerApi";


export default function CareerForm() {
  const [form, setForm] = useState({
    name: "",
    email: "",
    headline: "",
    resume_text: "",
    skills_text: "",
    interests_text: "",
    goal_role: "",
  });

  const [loading, setLoading] = useState(false);
  const [result, setResult] = useState(null);

  function updateField(field, value) {
    setForm({ ...form, [field]: value });
  }

  async function onSubmit(e) {
    e.preventDefault();
    setLoading(true);

    try {
      const res = await sendCareerRequest(form);
      setResult(res);
    } catch (err) {
      alert("API request failed. Check console.");
    } finally {
      setLoading(false);
    }
  }

  return (
    <div style={{ padding: "2rem" }}>
      <h1>Career Path Navigator (JacClient)</h1>

      <form onSubmit={onSubmit}>
        <input
          type="text"
          placeholder="Full Name"
          value={form.name}
          onChange={(e) => updateField("name", e.target.value)}
        /><br /><br />

        <input
          type="email"
          placeholder="Email"
          value={form.email}
          onChange={(e) => updateField("email", e.target.value)}
        /><br /><br />

        <input
          type="text"
          placeholder="Headline (e.g. Aspiring Data Analyst)"
          value={form.headline}
          onChange={(e) => updateField("headline", e.target.value)}
        /><br /><br />

        <textarea
          placeholder="Paste Resume Text"
          value={form.resume_text}
          onChange={(e) => updateField("resume_text", e.target.value)}
        /><br /><br />

        <textarea
          placeholder="Skills (comma separated)"
          value={form.skills_text}
          onChange={(e) => updateField("skills_text", e.target.value)}
        /><br /><br />

        <textarea
          placeholder="Interests (comma separated)"
          value={form.interests_text}
          onChange={(e) => updateField("interests_text", e.target.value)}
        /><br /><br />

        <input
          type="text"
          placeholder="Goal Role (e.g. Software Engineer)"
          value={form.goal_role}
          onChange={(e) => updateField("goal_role", e.target.value)}
        /><br /><br />

        <button disabled={loading}>
          {loading ? "Processing..." : "Generate Career Path"}
        </button>
      </form>

      {/* ========== Display Results ========== */}
      {result && (
        <div style={{ marginTop: "2rem" }}>
          <h2>Results</h2>
          <pre style={{ background: "#eee", padding: "1rem" }}>
            {JSON.stringify(result, null, 2)}
          </pre>
        </div>
      )}
    </div>
  );
}
