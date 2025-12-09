import PageContainer from "../layout/PageContainer";
import SectionTitle from "../components/ui/SectionTitle";
import Card from "../components/ui/Card";

export default function Dashboard() {
  return (
    <PageContainer>
      <SectionTitle title="Dashboard Overview" />

      <div className="dashboard-grid">
        <Card>
          <h3>Your Skills</h3>
          <p>Once you generate a report, skills will appear here.</p>
        </Card>

        <Card>
          <h3>Recommended Courses</h3>
          <p>AI-powered recommendations will show here.</p>
        </Card>

        <Card>
          <h3>Job Matches</h3>
          <p>Job market insights appear instantly.</p>
        </Card>
      </div>
    </PageContainer>
  );
}
