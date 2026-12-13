import React, { useCallback, useEffect, useState } from "react";
import axios from "axios";
import "./dashboard.css";

const api = axios.create({ baseURL: process.env.REACT_APP_API_URL || "http://localhost:8000" });

export default function App() {
  const [rows, setRows] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [seedMessage, setSeedMessage] = useState("");
  const [seeding, setSeeding] = useState(false);

  const refresh = useCallback(async () => {
    setLoading(true);
    setError("");
    try {
      const { data: students } = await api.get("/students/");
      const summaries = await Promise.all(students.map(async student => {
        const { data: summary } = await api.get(`/progress/${student.id}/summary`);
        return { ...student, ...summary };
      }));
      setRows(summaries);
    } catch {
      setError("Could not load student progress. Check that the API is running and refresh.");
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => { refresh(); }, [refresh]);

  async function seedQuestions() {
    setSeeding(true);
    try {
      const { data } = await api.get("/questions/seed");
      setSeedMessage(data.message);
    } catch {
      setSeedMessage("Could not load sample questions. Check the API connection.");
    } finally {
      setSeeding(false);
    }
  }

  const active = rows.filter(student => student.total_attempts > 0);
  const accuracy = active.length
    ? Math.round(active.reduce((sum, student) => sum + student.accuracy, 0) / active.length) + "%"
    : "—";
  const stats = [
    ["Enrolled students", rows.length],
    ["Average learner accuracy", accuracy],
    ["Learners below 40%", active.filter(student => student.accuracy < 40).length],
  ];

  return (
    <>
      <header><div className="shell nav"><strong>VidyaAI</strong><span>Teacher dashboard</span></div></header>
      <main className="shell">
        <div className="heading">
          <h1>Class overview</h1>
          <div className="actions">
            <button onClick={seedQuestions} disabled={seeding}>Load sample questions</button>
            <button className="primary" onClick={refresh} disabled={loading}>Refresh</button>
          </div>
        </div>
        {seedMessage && <p role="status">{seedMessage}</p>}
        {error && <p role="alert">{error}</p>}
        <section className="stats" aria-label="Class statistics">
          {stats.map(([label, value]) => <article key={label}><h2>{label}</h2><b>{loading || error ? "—" : value}</b></article>)}
        </section>
        <section className="roster">
          <h2>Student progress</h2>
          {loading ? <p role="status">Loading student progress…</p> : error ? null : !rows.length ?
            <p>Register a learner in the student app to see their progress here.</p> :
            <div className="scroll"><table><thead><tr>
              {["Student", "Class", "Language", "Attempts", "Accuracy", "Concepts studied"].map(col => <th key={col}>{col}</th>)}
            </tr></thead><tbody>{rows.map(s => <tr key={s.id}>
              <th scope="row">{s.name}</th><td>{s.student_class}</td><td>{s.language}</td>
              <td>{s.total_attempts}</td><td>{s.total_attempts ? s.accuracy + "%" : "—"}</td><td>{s.concepts_studied}</td>
            </tr>)}</tbody></table></div>}
        </section>
      </main>
    </>
  );
}
