export default function JobsSection({ jobs }) {
  if (!jobs || jobs.length === 0) return null;

  return (
    <div className="section">
      <h3>Job Matches</h3>
      {jobs.map((j, i) => (
        <div key={i} className="card">
          <strong>{j.title}</strong>
          <p>{j.company} — {j.location}</p>
          <a href={j.url} target="_blank">View Job</a>
        </div>
      ))}
    </div>
  );
}
