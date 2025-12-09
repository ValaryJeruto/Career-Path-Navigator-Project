import { useNavigate } from "react-router-dom";
import Header from "../components/Header";

export default function Home() {
  const navigate = useNavigate();

  return (
    <div style={{ padding: "20px" }}>
      <Header />

      <h2>Welcome</h2>
      <p>Your AI-powered career assistant.</p>

      <button onClick={() => navigate("/assessment")}>
        Start Assessment →
      </button>
    </div>
  );
}
