import { useEffect, useState } from "react";

export default function App() {
  const [status, setStatus] = useState("Connecting to backend...");

  useEffect(() => {
    fetch("http://127.0.0.1:8000/walker/read_profile", {
      method: "POST",
      headers: {
        "Content-Type": "application/json"
      },
      body: JSON.stringify({ uid: "me" })
    })
      .then(async (res) => {
        if (!res.ok) {
          throw new Error(`HTTP ${res.status}`);
        }
        return res.json();
      })
      .then((data) => {
        console.log("Backend response:", data);
        setStatus("Backend connected ✅");
      })
      .catch((err) => {
        console.error(err);
        setStatus("Backend not connected ❌");
      });
  }, []);

  return (
    <div style={{ padding: 24 }}>
      <h1>Career Path Navigator</h1>
      <p>{status}</p>
    </div>
  );
}
