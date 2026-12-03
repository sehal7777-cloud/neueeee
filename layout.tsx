import "./globals.css";
import type { Metadata } from "next";
export const metadata: Metadata = {
  title: "Hauskreis 24",
  description: "Die digitale Plattform für Gemeinschaft und Wohnen."
};
export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="de"><body>{children}</body></html>;
}
