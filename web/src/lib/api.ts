const API_URL = process.env.NEXT_PUBLIC_API_URL ?? "http://localhost:3001";

export interface Scenario {
  id: number;
  publisher: string;
  scenario_id: string;
  version: number;
  manifest_hash: string;
  wasm_hash: string;
  status: string;
  registered_at: number;
  updated_at: number;
  ledger_sequence: number | null;
  tx_hash: string | null;
}

export async function fetchScenarios(page = 1, limit = 20): Promise<{ data: Scenario[]; page: number; limit: number }> {
  const res = await fetch(`${API_URL}/api/v1/scenarios?page=${page}&limit=${limit}`, {
    next: { revalidate: 30 },
  });
  if (!res.ok) throw new Error(`Failed to fetch scenarios: ${res.status}`);
  return res.json();
}

export async function fetchScenario(publisher: string, id: string): Promise<Scenario> {
  const res = await fetch(`${API_URL}/api/v1/scenarios/${publisher}/${id}`, {
    next: { revalidate: 30 },
  });
  if (!res.ok) throw new Error(`Scenario not found: ${res.status}`);
  return res.json();
}
