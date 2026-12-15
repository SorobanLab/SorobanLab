import { fetchScenarios, Scenario } from "@/lib/api";
import Link from "next/link";

export async function ScenarioList() {
  let scenarios: Scenario[] = [];

  try {
    const result = await fetchScenarios();
    scenarios = result.data;
  } catch {
    return <p>Could not load scenarios. Is the indexer running?</p>;
  }

  if (scenarios.length === 0) {
    return <p>No scenarios registered yet.</p>;
  }

  return (
    <ul>
      {scenarios.map((s) => (
        <li key={`${s.publisher}-${s.scenario_id}`}>
          <Link href={`/scenarios/${s.publisher}/${s.scenario_id}`}>
            {s.scenario_id}
          </Link>{" "}
          — v{s.version} — {s.status} — by {s.publisher.slice(0, 10)}…
        </li>
      ))}
    </ul>
  );
}
