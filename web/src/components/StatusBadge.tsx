interface StatusBadgeProps {
  status: string;
}

const STATUS_STYLES: Record<string, { background: string; color: string }> = {
  active:     { background: "#dcfce7", color: "#166534" },
  deprecated: { background: "#fee2e2", color: "#991b1b" },
  draft:      { background: "#fef9c3", color: "#854d0e" },
};

const FALLBACK_STYLE = { background: "#f3f4f6", color: "#374151" };

export function StatusBadge({ status }: StatusBadgeProps) {
  const { background, color } = STATUS_STYLES[status.toLowerCase()] ?? FALLBACK_STYLE;

  return (
    <span
      style={{
        display: "inline-block",
        padding: "0.125rem 0.5rem",
        borderRadius: "9999px",
        fontSize: "0.75rem",
        fontWeight: 600,
        lineHeight: "1.25rem",
        background,
        color,
      }}
    >
      {status}
    </span>
  );
}
