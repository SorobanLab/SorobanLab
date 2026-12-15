import { ScenarioDetail } from "@/components/ScenarioDetail";

interface Props {
  params: { publisher: string; id: string };
}

export default function ScenarioPage({ params }: Props) {
  return <ScenarioDetail publisher={params.publisher} scenarioId={params.id} />;
}
