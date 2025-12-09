import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { runCareerApi } from "../services/careerApi";
import SkillInput from "../components/SkillInput";
import Header from "../components/Header";

export default function Assessment() {
  const navigate = useNavigate();

  const [name, setName] = useState("");
  const [email, setEmail] = useState("");
  const [skills, setSkills] = useState("");
  const [resume, setResume] = useState("");
  const [interests, setInterests] = useState("");
  const [goalRole, setGoalRole] = useState("");

  async function submitForm() {
    const payload = {
      name,
      email,
      skills_text: skills,
      resume_text: resume,
      interests_text: interests,
      goal_role: goalRole,
      headline: "",
    };

    const result = await runCareerApi(payload);
    navigate("/results", { state: result });
  }

  return (
    <div style={{ padding: "20px" }}>
      <Header />

      <h2>Assessment</h2>

      <input placeholder="Name" onChange={(e) => setName(e.target.value)} />
      <input placeholder="Email" onChange={(e) => setEmail(e.target.value)} />

      <SkillInput label="Skills (comma-separated)" value={skills} onChange={setSkills} />
      <SkillInput label="Resume Text" value={resume} onChange={setResume} />
      <SkillInput label="Interests (comma-separated)" value={interests} onChange={setInterests} />

      <input placeholder="Goal Role" onChange={(e) => setGoalRole(e.target.value)} />

      <button onClick={submitForm}>Generate Career Path</button>
    </div>
  );
}
