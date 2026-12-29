import { ScenarioDetail } from "@/components/ScenarioDetail";

interface Props {
  params: Promise<{ publisher: string; id: string }>;
}

export default async function ScenarioPage({ params }: Props) {
  const { publisher, id } = await params;
  return <ScenarioDetail publisher={publisher} scenarioId={id} />;
}
