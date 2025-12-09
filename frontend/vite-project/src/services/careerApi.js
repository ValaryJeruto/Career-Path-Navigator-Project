import { jac } from "./jacClient";

export async function runCareerApi(payload) {
  const res = await jac.spawn("careerApi", payload);
  console.log("Spawn result:", res);
  return res?.reports?.[0];
}
