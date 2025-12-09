import { jac } from "./jacClient";

export async function runCareerApi(payload) {
  try {
    const response = await jac.spawn("careerApi", payload);
    console.log("Career API response:", response);

    // Jac returns structured reports
    return response?.reports?.[0] || {};
  } catch (err) {
    console.error("Career API Error:", err);
    throw err;
  }
}
