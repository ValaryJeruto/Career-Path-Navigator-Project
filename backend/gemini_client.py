import google.generativeai as genai
import os

# Configure using environment variable
genai.configure(api_key=os.environ.get("GEMINI_API_KEY"))

def ask_gemini(prompt: str):
    """
    Send a text prompt to Gemini and return model response text.
    """
    try:
        model = genai.GenerativeModel("gemini-pro")  # works on free tier
        response = model.generate_content(prompt)
        return response.text
    except Exception as e:
        return f"ERROR: {str(e)}"
