import { notFound } from "next/navigation";
import { fetchScenario } from "@/lib/api";
import { StatusBadge } from "@/components/StatusBadge";

interface Props {
  publisher: string;
  scenarioId: string;
}

const EXPLORER_BASE = "https://stellar.expert/explorer/testnet";

function formatTimestamp(seconds: number): string {
  return new Date(seconds * 1000).toUTCString();
}

export async function ScenarioDetail({ publisher, scenarioId }: Props) {
  let scenario;
  try {
    scenario = await fetchScenario(publisher, scenarioId);
  } catch {
    notFound();
  }

  return (
    <article>
      <h1>{scenario.scenario_id}</h1>

      <dl>
        <dt>Publisher</dt>
        <dd>
          <a
            href={`${EXPLORER_BASE}/account/${scenario.publisher}`}
            target="_blank"
            rel="noopener noreferrer"
          >
            {scenario.publisher}
          </a>
        </dd>

        <dt>Version</dt>
        <dd>{scenario.version}</dd>

        <dt>Status</dt>
        <dd><StatusBadge status={scenario.status} /></dd>

        <dt>Manifest hash (SHA-256)</dt>
        <dd>
          <code>{scenario.manifest_hash}</code>
        </dd>

        <dt>WASM hash (SHA-256)</dt>
        <dd>
          <code>{scenario.wasm_hash}</code>
        </dd>

        {scenario.tx_hash && (
          <>
            <dt>Registration transaction</dt>
            <dd>
              <a
                href={`${EXPLORER_BASE}/tx/${scenario.tx_hash}`}
                target="_blank"
                rel="noopener noreferrer"
              >
                <code>{scenario.tx_hash}</code>
              </a>
            </dd>
          </>
        )}

        {scenario.ledger_sequence !== null && (
          <>
            <dt>Ledger sequence</dt>
            <dd>{scenario.ledger_sequence}</dd>
          </>
        )}

        <dt>Registered at</dt>
        <dd>
          <time dateTime={new Date(scenario.registered_at * 1000).toISOString()}>
            {formatTimestamp(scenario.registered_at)}
          </time>
        </dd>

        <dt>Last updated</dt>
        <dd>
          <time dateTime={new Date(scenario.updated_at * 1000).toISOString()}>
            {formatTimestamp(scenario.updated_at)}
          </time>
        </dd>
      </dl>
    </article>
  );
}
