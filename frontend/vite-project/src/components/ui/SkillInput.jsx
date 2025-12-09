export default function SkillInput({ label, value, onChange }) {
  return (
    <div style={{ marginBottom: "12px" }}>
      <label>{label}</label>
      <textarea
        value={value}
        onChange={(e) => onChange(e.target.value)}
        rows="3"
        style={{ width: "100%" }}
      />
    </div>
  );
}
