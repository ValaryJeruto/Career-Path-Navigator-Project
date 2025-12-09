export default function CoursesSection({ courses }) {
  if (!courses || courses.length === 0) return null;

  return (
    <div className="section">
      <h3>Recommended Courses</h3>
      {courses.map((c, i) => (
        <div key={i} className="card">
          <strong>{c.title}</strong>
          <p>{c.provider}</p>
          <a href={c.url} target="_blank">Open</a>
        </div>
      ))}
    </div>
  );
}
