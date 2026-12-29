import Link from "next/link";

export default function NotFound() {
  return (
    <main>
      <h1>404 — Not Found</h1>
      <p>The scenario you requested does not exist or has been removed.</p>
      <Link href="/">← Back to catalogue</Link>
    </main>
  );
}
