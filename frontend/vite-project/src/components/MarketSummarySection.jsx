export default function MarketSummarySection({ market }) {
  if (!market) return null;

  return (
    <div className="section">
      <h3>Job Market Summary</h3>
      <p>{market.summary}</p>

      {market.top_skills && (
        <>
          <h4>Top Skills</h4>
          <ul>
            {market.top_skills.map((s, i) => <li key={i}>{s}</li>)}
          </ul>
        </>
      )}

      <p><b>Trends:</b> {market.hiring_trends}</p>
    </div>
  );
}
