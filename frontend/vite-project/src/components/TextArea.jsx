export default function TextArea({ label, value, onChange, placeholder }) {
  return (
    <div className="form-group">
      <label>{label}</label>
      <textarea
        rows={5}
        value={value}
        onChange={onChange}
        placeholder={placeholder}
      />
    </div>
  );
}
