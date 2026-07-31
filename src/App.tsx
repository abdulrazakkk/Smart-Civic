import { useState } from "react";

type Analysis = {
  category: string;
  priority: string;
  summary: string;
  recommendedAction: string;
};

function App() {
  const [issue, setIssue] = useState("");
  const [analysis, setAnalysis] = useState<Analysis | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");

  const analyzeIssue = async () => {
    if (!issue.trim()) {
      setError("Please describe your civic issue first.");
      return;
    }

    setLoading(true);
    setError("");
    setAnalysis(null);

    try {
      const response = await fetch(`${import.meta.env.VITE_API_URL}/api/analyze`, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          issue,
        }),
      });

      const data = await response.json();

      if (!response.ok) {
        throw new Error(data.error || "Failed to analyze issue.");
      }

      let result = data.analysis;

      // Gemma may return JSON wrapped inside ```json ... ```
      result = result
        .replace(/```json/g, "")
        .replace(/```/g, "")
        .trim();

      const parsed: Analysis = JSON.parse(result);

      setAnalysis(parsed);
    } catch (err) {
      console.error(err);
      setError(
        "Something went wrong while analyzing the issue. Make sure the AI server is running."
      );
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-slate-100 px-6 py-10">
      <div className="mx-auto max-w-3xl">
        <div className="mb-8 text-center">
          <h1 className="text-4xl font-bold text-slate-900">
            GEMMA TEST UI
          </h1>

          <p className="mt-2 text-slate-600">
            Report civic issues and let AI analyze them.
          </p>
        </div>

        <div className="rounded-2xl bg-white p-6 shadow-lg">
          <label className="mb-2 block text-lg font-semibold text-slate-800">
            Report a Civic Issue
          </label>

          <textarea
            value={issue}
            onChange={(e) => setIssue(e.target.value)}
            placeholder="Example: There is a huge pothole near my college..."
            rows={6}
            className="w-full rounded-xl border border-slate-300 p-4 outline-none transition focus:border-slate-500"
          />

          {error && (
            <p className="mt-3 text-sm text-red-600">
              {error}
            </p>
          )}

          <button
            onClick={analyzeIssue}
            disabled={loading}
            className="mt-4 w-full rounded-xl bg-slate-900 px-6 py-3 font-semibold text-white transition hover:bg-slate-700 disabled:cursor-not-allowed disabled:opacity-50"
          >
            {loading ? "Analyzing with Gemma..." : "Analyze with Gemma 🤖"}
          </button>
        </div>

        {analysis && (
          <div className="mt-6 rounded-2xl bg-white p-6 shadow-lg">
            <h2 className="mb-5 text-2xl font-bold text-slate-900">
              AI Analysis
            </h2>

            <div className="grid gap-4 sm:grid-cols-2">
              <div className="rounded-xl bg-slate-100 p-4">
                <p className="text-sm text-slate-500">
                  Category
                </p>
                <p className="mt-1 font-semibold text-slate-900">
                  {analysis.category}
                </p>
              </div>

              <div className="rounded-xl bg-slate-100 p-4">
                <p className="text-sm text-slate-500">
                  Priority
                </p>
                <p className="mt-1 font-semibold text-slate-900">
                  {analysis.priority}
                </p>
              </div>
            </div>

            <div className="mt-4 rounded-xl bg-slate-100 p-4">
              <p className="text-sm text-slate-500">
                Summary
              </p>

              <p className="mt-1 text-slate-900">
                {analysis.summary}
              </p>
            </div>

            <div className="mt-4 rounded-xl bg-slate-100 p-4">
              <p className="text-sm text-slate-500">
                Recommended Action
              </p>

              <p className="mt-1 text-slate-900">
                {analysis.recommendedAction}
              </p>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}

export default App;
