import express from "express";
import cors from "cors";
import { GoogleGenAI } from "@google/genai";

const app = express();
const PORT = process.env.PORT || 3001;

app.use(cors());
app.use(express.json());

const ai = new GoogleGenAI({
  apiKey: process.env.GEMINI_API_KEY,
});

app.get("/", (req, res) => {
  res.json({
    message: "Smart-Civic AI server is running",
  });
});

app.post("/api/analyze", async (req, res) => {
  try {
    const { issue } = req.body;

    if (!issue || !issue.trim()) {
      return res.status(400).json({
        error: "Issue description is required",
      });
    }

    const prompt = `
You are the AI assistant for Smart-Civic, a civic issue reporting application.

Analyze the following civic complaint:

"${issue}"

Return ONLY valid JSON in this exact format:

{
  "category": "one category",
  "priority": "Low | Medium | High | Critical",
  "summary": "short summary",
  "recommendedAction": "recommended action"
}

Choose a suitable category such as:
Road Damage, Garbage, Water Supply, Street Lighting,
Drainage, Traffic, Public Safety, Pollution, Other.
`;

    const response = await ai.models.generateContent({
      model: "gemma-4-26b-a4b-it",
      contents: prompt,
    });

    const text = response.text
      .replace(/```json/g, "")
      .replace(/```/g, "")
      .trim();

    let analysis;

    try {
      analysis = JSON.parse(text);
    } catch {
      analysis = {
        category: "Other",
        priority: "Medium",
        summary: text,
        recommendedAction: "Review the reported civic issue.",
      };
    }

    res.json({
      success: true,
      analysis,
    });
  } catch (error) {
    console.error("Gemma error:", error);

    res.status(500).json({
      success: false,
      error: "Failed to analyze the civic issue",
    });
  }
});

app.listen(PORT, () => {
  console.log(`Smart-Civic AI server running at http://localhost:${PORT}`);
});