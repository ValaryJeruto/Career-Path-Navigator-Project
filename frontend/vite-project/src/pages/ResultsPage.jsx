// src/pages/ResultsPage.jsx
import { useLocation, useNavigate } from "react-router-dom";

export default function ResultsPage() {
  const location = useLocation();
  const navigate = useNavigate();
  const result = location.state?.result;

  if (!result) {
    return (
      <div className="min-h-screen bg-slate-950 text-white flex flex-col items-center justify-center">
        <p className="mb-4">No results yet. Please run an assessment.</p>
        <button
          onClick={() => navigate("/assessment")}
          className="px-4 py-2 rounded-xl bg-emerald-500 hover:bg-emerald-400"
        >
          Go to Assessment
        </button>
      </div>
    );
  }

  const {
    user,
    goal_role,
    suggested_roles,
    missing_skills,
    recommended_courses,
    matched_jobs,
  } = result;

  return (
    <div className="min-h-screen bg-slate-950 text-white px-4 py-8 flex justify-center">
      <div className="w-full max-w-3xl space-y-6">
        <header className="space-y-1">
          <h2 className="text-3xl font-bold">Your Career Path Plan</h2>
          <p className="text-slate-300 text-sm">
            {user?.name} &middot; {user?.email} &mdash; Target role:{" "}
            <span className="font-semibold">{goal_role}</span>
          </p>
        </header>

        <section className="bg-slate-900 rounded-2xl p-4 space-y-2">
          <h3 className="text-xl font-semibold mb-1">Suggested Roles</h3>
          {suggested_roles?.length ? (
            <ul className="list-disc list-inside text-sm text-slate-200">
              {suggested_roles.map((r) => (
                <li key={r}>{r}</li>
              ))}
            </ul>
          ) : (
            <p className="text-sm text-slate-400">
              No specific roles suggested yet.
            </p>
          )}
        </section>

        <section className="bg-slate-900 rounded-2xl p-4 space-y-2">
          <h3 className="text-xl font-semibold mb-1">Skill Gaps</h3>
          {missing_skills?.length ? (
            <ul className="flex flex-wrap gap-2 text-xs">
              {missing_skills.map((s) => (
                <li
                  key={s}
                  className="px-3 py-1 rounded-full bg-amber-500/20 border border-amber-400/70"
                >
                  {s}
                </li>
              ))}
            </ul>
          ) : (
            <p className="text-sm text-emerald-400">
              No major missing skills identified.
            </p>
          )}
        </section>

        <section className="bg-slate-900 rounded-2xl p-4 space-y-2">
          <h3 className="text-xl font-semibold mb-1">Recommended Courses</h3>
          {recommended_courses?.length ? (
            <ul className="space-y-2 text-sm">
              {recommended_courses.map((c) => (
                <li
                  key={c.title + c.provider}
                  className="border border-slate-700 rounded-lg px-3 py-2"
                >
                  <p className="font-semibold">{c.title}</p>
                  {c.provider && (
                    <p className="text-xs text-slate-400">
                      Provider: {c.provider}
                    </p>
                  )}
                  {c.url && (
                    <a
                      href={c.url}
                      target="_blank"
                      rel="noreferrer"
                      className="text-xs text-emerald-400 underline"
                    >
                      View course
                    </a>
                  )}
                </li>
              ))}
            </ul>
          ) : (
            <p className="text-sm text-slate-400">
              No courses were suggested. Try refining your inputs.
            </p>
          )}
        </section>

        <section className="bg-slate-900 rounded-2xl p-4 space-y-2">
          <h3 className="text-xl font-semibold mb-1">Example Job Matches</h3>
          {matched_jobs?.length ? (
            <ul className="space-y-2 text-sm">
              {matched_jobs.map((j) => (
                <li
                  key={j.title + j.company}
                  className="border border-slate-700 rounded-lg px-3 py-2"
                >
                  <p className="font-semibold">
                    {j.title} &mdash; {j.company}
                  </p>
                  {j.location && (
                    <p className="text-xs text-slate-400">
                      Location: {j.location}
                    </p>
                  )}
                  {j.url && (
                    <a
                      href={j.url}
                      target="_blank"
                      rel="noreferrer"
                      className="text-xs text-emerald-400 underline"
                    >
                      View posting
                    </a>
                  )}
                </li>
              ))}
            </ul>
          ) : (
            <p className="text-sm text-slate-400">
              No example job matches yet.
            </p>
          )}
        </section>

        <div className="flex justify-between">
          <button
            onClick={() => navigate("/assessment")}
            className="px-4 py-2 rounded-xl bg-slate-800 hover:bg-slate-700 text-sm"
          >
            Edit Assessment
          </button>
          <button
            onClick={() => navigate("/")}
            className="px-4 py-2 rounded-xl bg-emerald-500 hover:bg-emerald-400 text-sm"
          >
            Start Over
          </button>
        </div>
      </div>
    </div>
  );
}
