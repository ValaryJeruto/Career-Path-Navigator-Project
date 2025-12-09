export default function RoadmapSection({ roadmap }) {
  if (!roadmap) return null;

  return (
    <div className="section">
      <h3>Learning Roadmap</h3>
      <ul>
        {roadmap?.milestones?.map((step, i) => <li key={i}>{step}</li>)}
      </ul>
    </div>
  );
}
