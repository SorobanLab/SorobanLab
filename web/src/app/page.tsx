import { Suspense } from "react";
import { ScenarioList } from "@/components/ScenarioList";

export default function Home() {
  return (
    <main>
      <h1>SorobanLab</h1>
      <p>Browse reproducible Soroban contract experiments.</p>
      <Suspense fallback={<p>Loading scenarios…</p>}>
        <ScenarioList />
      </Suspense>
    </main>
  );
}
