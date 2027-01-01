const styles = {
  container: {
    display: "flex",
    flexDirection: "column" as const,
    alignItems: "center",
    justifyContent: "center",
    gap: "0.75rem",
    padding: "4rem 1.5rem",
    textAlign: "center" as const,
    border: "1px dashed #cbd5e1",
    borderRadius: "8px",
    marginTop: "2rem",
    color: "#475569",
  },
  icon: {
    fontSize: "2.5rem",
    lineHeight: 1,
  },
  heading: {
    margin: 0,
    fontSize: "1.125rem",
    fontWeight: 600,
    color: "#0f172a",
  },
  body: {
    margin: 0,
    fontSize: "0.9rem",
    maxWidth: "36rem",
    lineHeight: 1.6,
  },
  link: {
    color: "#6366f1",
    fontWeight: 500,
  },
} as const;

export function EmptyState() {
  return (
    <div style={styles.container} role="status" aria-label="No scenarios found">
      <span aria-hidden="true" style={styles.icon}>🧪</span>
      <h2 style={styles.heading}>No scenarios yet</h2>
      <p style={styles.body}>
        This registry has no published scenarios. Register your first Soroban
        contract experiment using the CLI and it will appear here.
      </p>
      <p style={styles.body}>
        See{" "}
        <a
          href="https://github.com/teegam99/SorobanLab/blob/main/CONTRIBUTING.md"
          style={styles.link}
          target="_blank"
          rel="noopener noreferrer"
        >
          CONTRIBUTING.md
        </a>{" "}
        for step-by-step instructions on publishing a scenario.
      </p>
    </div>
  );
}
