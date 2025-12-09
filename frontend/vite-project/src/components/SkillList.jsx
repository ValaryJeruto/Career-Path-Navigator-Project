export default function SkillList({ title, items }) {
  if (!items || items.length === 0) return null;

  return (
    <div className="section">
      <h3>{title}</h3>
      <ul>
        {items.map((s, i) => <li key={i}>{s}</li>)}
      </ul>
    </div>
  );
}
