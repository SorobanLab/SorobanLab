"use client";

import { useEffect, useState, useCallback } from "react";
import Link from "next/link";
import { fetchScenarios, Scenario } from "@/lib/api";

const PAGE_LIMIT = 20;

type LoadState =
  | { status: "loading" }
  | { status: "error"; message: string }
  | { status: "ok"; scenarios: Scenario[]; hasNext: boolean };

export function ScenarioList() {
  const [page, setPage] = useState(1);
  const [state, setState] = useState<LoadState>({ status: "loading" });

  const load = useCallback((targetPage: number) => {
    setState({ status: "loading" });
    fetchScenarios(targetPage, PAGE_LIMIT)
      .then((res) => {
        setState({
          status: "ok",
          scenarios: res.data,
          hasNext: res.data.length === PAGE_LIMIT,
        });
      })
      .catch((err: unknown) => {
        const message =
          err instanceof Error ? err.message : "Could not reach the indexer API.";
        setState({ status: "error", message });
      });
  }, []);

  useEffect(() => {
    load(page);
  }, [page, load]);

  const goTo = (next: number) => {
    setPage(next);
    // Scroll back to top of list on page change.
    window.scrollTo({ top: 0, behavior: "smooth" });
  };

  if (state.status === "loading") {
    return <p aria-live="polite">Loading scenarios…</p>;
  }

  if (state.status === "error") {
    return (
      <p role="alert" aria-live="assertive">
        ⚠️ {state.message}
      </p>
    );
  }

  const { scenarios, hasNext } = state;

  if (scenarios.length === 0 && page === 1) {
    return <p>No scenarios registered yet.</p>;
  }

  return (
    <section aria-label="Scenario catalogue">
      <table>
        <thead>
          <tr>
            <th scope="col">Scenario ID</th>
            <th scope="col">Publisher</th>
            <th scope="col">Version</th>
            <th scope="col">Status</th>
          </tr>
        </thead>
        <tbody>
          {scenarios.map((s) => (
            <tr key={`${s.publisher}-${s.scenario_id}`}>
              <td>
                <Link href={`/scenarios/${s.publisher}/${s.scenario_id}`}>
                  {s.scenario_id}
                </Link>
              </td>
              <td title={s.publisher}>
                {s.publisher.slice(0, 10)}…
              </td>
              <td>{s.version}</td>
              <td>{s.status}</td>
            </tr>
          ))}
        </tbody>
      </table>

      <nav aria-label="Pagination" style={{ display: "flex", gap: "1rem", marginTop: "1rem", alignItems: "center" }}>
        <button
          onClick={() => goTo(page - 1)}
          disabled={page === 1}
          aria-label="Previous page"
        >
          ← Previous
        </button>
        <span>Page {page}</span>
        <button
          onClick={() => goTo(page + 1)}
          disabled={!hasNext}
          aria-label="Next page"
        >
          Next →
        </button>
      </nav>
    </section>
  );
}
