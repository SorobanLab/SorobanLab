import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "SorobanLab",
  description: "Browse and verify reproducible Soroban contract experiments",
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
