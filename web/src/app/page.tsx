import { Suspense } from "react";
import { ScenarioList } from "@/components/ScenarioList";
import { ScenarioListSkeleton } from "@/components/ScenarioListSkeleton";

export default function Home() {
  return (
    <main>
      <h1>SorobanLab</h1>
      <p>Browse reproducible Soroban contract experiments.</p>
      <Suspense fallback={<ScenarioListSkeleton />}>
        <ScenarioList />
      </Suspense>
    </main>
  );
}
