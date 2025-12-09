// src/pages/HomePage.jsx
import { useNavigate } from "react-router-dom";

export default function HomePage() {
  const navigate = useNavigate();

  return (
    <div className="min-h-screen flex flex-col items-center justify-center bg-slate-950 text-white px-4">
      <h1 className="text-4xl font-bold mb-4">Career Path Navigator</h1>
      <p className="max-w-xl text-center text-slate-300 mb-6">
        Link your skills and interests to real roles, courses, and job ideas.
        Get an AI-generated roadmap for your next step.
      </p>
      <button
        onClick={() => navigate("/assessment")}
        className="px-6 py-3 rounded-xl bg-emerald-500 hover:bg-emerald-400 font-semibold"
      >
        Start Skill Assessment
      </button>
    </div>
  );
}
