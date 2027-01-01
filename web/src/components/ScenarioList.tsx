"use client";

import { useEffect, useState, useCallback } from "react";
import Link from "next/link";
import { fetchScenarios, Scenario } from "@/lib/api";
import { StatusBadge } from "@/components/StatusBadge";
import { EmptyState } from "@/components/EmptyState";

const PAGE_LIMIT = 20;
const DEBOUNCE_MS = 300;

type LoadState =
  | { status: "loading" }
  | { status: "error"; message: string }
  | { status: "ok"; scenarios: Scenario[]; hasNext: boolean };

export function ScenarioList() {
  const [page, setPage] = useState(1);
  const [publisherInput, setPublisherInput] = useState("");
  const [debouncedPublisher, setDebouncedPublisher] = useState("");
  const [state, setState] = useState<LoadState>({ status: "loading" });

  // Debounce: update debouncedPublisher 300 ms after the user stops typing.
  useEffect(() => {
    const timer = setTimeout(() => {
      setDebouncedPublisher(publisherInput.trim());
      setPage(1); // reset to page 1 on every new filter value
    }, DEBOUNCE_MS);
    return () => clearTimeout(timer);
  }, [publisherInput]);

  const load = useCallback((targetPage: number, publisher: string) => {
    setState({ status: "loading" });
    fetchScenarios(targetPage, PAGE_LIMIT, publisher || undefined)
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
    load(page, debouncedPublisher);
  }, [page, debouncedPublisher, load]);

  const goTo = (next: number) => {
    setPage(next);
    window.scrollTo({ top: 0, behavior: "smooth" });
  };

  return (
    <section aria-label="Scenario catalogue">
      <div style={{ marginBottom: "1rem" }}>
        <label htmlFor="publisher-filter">Filter by publisher</label>
        <br />
        <input
          id="publisher-filter"
          type="text"
          value={publisherInput}
          onChange={(e) => setPublisherInput(e.target.value)}
          placeholder="Enter a publisher address…"
          aria-label="Filter by publisher"
          style={{ marginTop: "0.25rem", width: "100%", maxWidth: "36rem" }}
        />
      </div>

      {state.status === "error" && (
        <p role="alert" aria-live="assertive">
          ⚠️ {state.message}
        </p>
      )}

      {state.status === "ok" && state.scenarios.length === 0 && (
        debouncedPublisher
          ? <p>No scenarios found for publisher &ldquo;{debouncedPublisher}&rdquo;.</p>
          : <EmptyState />
      )}

      {state.status === "ok" && state.scenarios.length > 0 && (
        <>
          <table style={{ width: "100%", tableLayout: "fixed", borderCollapse: "collapse" }}>
            <colgroup>
              <col style={{ width: "30%" }} />
              <col style={{ width: "30%" }} />
              <col style={{ width: "15%" }} />
              <col style={{ width: "25%" }} />
            </colgroup>
            <thead>
              <tr>
                <th scope="col">Scenario ID</th>
                <th scope="col">Publisher</th>
                <th scope="col">Version</th>
                <th scope="col">Status</th>
              </tr>
            </thead>
            <tbody>
              {state.scenarios.map((s) => (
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
                  <td><StatusBadge status={s.status} /></td>
                </tr>
              ))}
            </tbody>
          </table>

          <nav
            aria-label="Pagination"
            style={{ display: "flex", gap: "1rem", marginTop: "1rem", alignItems: "center" }}
          >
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
              disabled={!state.hasNext}
              aria-label="Next page"
            >
              Next →
            </button>
          </nav>
        </>
      )}
    </section>
  );
}
