// src/services/careerService.js
import axios from "axios";

const API_URL = "http://localhost:8000/career_api"; // 👈 important

export async function runCareerNavigator(data) {
  try {
    const response = await axios.post(API_URL, data, {
      headers: {
        "Content-Type": "application/json",
      },
    });

    console.log("Career API response:", response.data);
    return response.data;
  } catch (error) {
    console.error("Career Navigator API Error:", error);
    throw error;
  }
}
