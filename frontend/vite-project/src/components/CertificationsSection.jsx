export default function CertificationsSection({ certifications }) {
  if (!certifications || certifications.length === 0) return null;

  return (
    <div className="section">
      <h3>Recommended Certifications</h3>
      {certifications.map((c, i) => (
        <div key={i} className="card">
          <strong>{c.title}</strong>
          <p>{c.provider}</p>
          <a href={c.url} target="_blank">Open</a>
        </div>
      ))}
    </div>
  );
}
