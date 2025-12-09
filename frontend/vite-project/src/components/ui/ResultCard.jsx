export default function ResultCard({ title, items }) {
  if (!items || items.length === 0) return null;

  return (
    <div style={{ padding: "15px", border: "1px solid #ccc", margin: "10px 0" }}>
      <h3>{title}</h3>
      <ul>
        {items.map((item, idx) => (
          <li key={idx}>{JSON.stringify(item)}</li>
        ))}
      </ul>
    </div>
  );
}
