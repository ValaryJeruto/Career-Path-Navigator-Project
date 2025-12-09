export default function ResultSection({ result }) {
  if (!result) return null;

  return (
    <div className="result-section">
      <h2>Your Career Path Results</h2>
      <pre>{JSON.stringify(result, null, 2)}</pre>
    </div>
  );
}
