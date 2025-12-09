import { useState } from "react";
import { runCareerApi } from "../services/careerApi";

export default function useCareerApi() {
  const [loading, setLoading] = useState(false);
  const [result, setResult] = useState(null);

  const generate = async (form) => {
    setLoading(true);
    const res = await runCareerApi(form);
    setResult(res);
    setLoading(false);
  };

  return { loading, result, generate };
}
