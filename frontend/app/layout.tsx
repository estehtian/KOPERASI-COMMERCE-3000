import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "FUTURE CORE 3000",
  description: "Pusat pengelolaan bisnis yang sederhana dan terpadu."
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="id"><body>{children}</body></html>;
}
