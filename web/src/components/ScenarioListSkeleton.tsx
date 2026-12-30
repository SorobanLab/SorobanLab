const PULSE_KEYFRAMES = `
@keyframes skeleton-pulse {
  0%, 100% { opacity: 1; }
  50% { opacity: 0.4; }
}
`;

const shimmer: React.CSSProperties = {
  display: "inline-block",
  borderRadius: "0.25rem",
  background: "#e5e7eb",
  animation: "skeleton-pulse 1.5s ease-in-out infinite",
};

function SkeletonCell({ width }: { width: string }) {
  return (
    <td>
      <span style={{ ...shimmer, width, height: "0.875rem" }} aria-hidden="true" />
    </td>
  );
}

export function ScenarioListSkeleton() {
  return (
    <section aria-label="Scenario catalogue" aria-busy="true">
      <style>{PULSE_KEYFRAMES}</style>

      {/* Filter bar placeholder — matches the label + input layout */}
      <div style={{ marginBottom: "1rem" }}>
        <span style={{ ...shimmer, width: "9rem", height: "0.875rem", display: "block" }} aria-hidden="true" />
        <span
          style={{
            ...shimmer,
            display: "block",
            marginTop: "0.25rem",
            width: "100%",
            maxWidth: "36rem",
            height: "1.75rem",
            borderRadius: "0.375rem",
          }}
          aria-hidden="true"
        />
      </div>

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
          {Array.from({ length: 5 }, (_, i) => (
            <tr key={i}>
              <SkeletonCell width="70%" />
              <SkeletonCell width="60%" />
              <SkeletonCell width="30%" />
              <SkeletonCell width="50%" />
            </tr>
          ))}
        </tbody>
      </table>
    </section>
  );
}
