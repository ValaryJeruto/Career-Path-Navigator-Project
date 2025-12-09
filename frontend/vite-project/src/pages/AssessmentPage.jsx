// src/pages/AssessmentPage.jsx
import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { analyzeCareerPath } from "../../../services/careerApi";

export default function AssessmentPage() {
  const navigate = useNavigate();
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");

  const [form, setForm] = useState({
    name: "",
    email: "",
    skills: "",
    interests: "",
    goal: "",
  });

  function handleChange(e) {
    setForm({ ...form, [e.target.name]: e.target.value });
  }

  async function handleSubmit(e) {
    e.preventDefault();
    setError("");
    setLoading(true);
    try {
      const result = await analyzeCareerPath(form);
      navigate("/results", { state: { result } });
    } catch (err) {
      setError(err.message || "Something went wrong.");
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="min-h-screen bg-slate-950 text-white flex justify-center px-4 py-8">
      <div className="w-full max-w-2xl space-y-6">
        <h2 className="text-3xl font-bold text-center">
          Tell Us About Your Profile
        </h2>
        <p className="text-center text-slate-300 text-sm">
          Your answers are used to build a skill graph and generate a learning
          roadmap.
        </p>

        <form
          onSubmit={handleSubmit}
          className="bg-slate-900 rounded-2xl p-6 space-y-4"
        >
          <div className="grid md:grid-cols-2 gap-4">
            <div>
              <label className="block text-sm mb-1">Name</label>
              <input
                name="name"
                value={form.name}
                onChange={handleChange}
                required
                className="w-full px-3 py-2 rounded-md bg-slate-800 border border-slate-700 text-sm"
              />
            </div>
            <div>
              <label className="block text-sm mb-1">Email</label>
              <input
                type="email"
                name="email"
                value={form.email}
                onChange={handleChange}
                required
                className="w-full px-3 py-2 rounded-md bg-slate-800 border border-slate-700 text-sm"
              />
            </div>
          </div>

          <div>
            <label className="block text-sm mb-1">
              Current Skills{" "}
              <span className="text-xs text-slate-400">
                (comma separated, e.g. Python, Excel, Communication)
              </span>
            </label>
            <textarea
              name="skills"
              value={form.skills}
              onChange={handleChange}
              className="w-full px-3 py-2 rounded-md bg-slate-800 border border-slate-700 text-sm min-h-[70px]"
            />
          </div>

          <div>
            <label className="block text-sm mb-1">
              Interests / Domains{" "}
              <span className="text-xs text-slate-400">
                (e.g. Data, Education, Finance)
              </span>
            </label>
            <textarea
              name="interests"
              value={form.interests}
              onChange={handleChange}
              className="w-full px-3 py-2 rounded-md bg-slate-800 border border-slate-700 text-sm min-h-[70px]"
            />
          </div>

          <div>
            <label className="block text-sm mb-1">Target Role</label>
            <input
              name="goal"
              value={form.goal}
              onChange={handleChange}
              placeholder="e.g. Data Analyst, Backend Developer, Product Manager"
              className="w-full px-3 py-2 rounded-md bg-slate-800 border border-slate-700 text-sm"
            />
          </div>

          {error && (
            <p className="text-sm text-red-400">
              {error}
            </p>
          )}

          <button
            type="submit"
            disabled={loading}
            className="w-full px-4 py-2 rounded-xl bg-emerald-500 hover:bg-emerald-400 font-semibold disabled:opacity-60"
          >
            {loading ? "Analyzing..." : "Analyze My Profile"}
          </button>
        </form>
      </div>
    </div>
  );
}
