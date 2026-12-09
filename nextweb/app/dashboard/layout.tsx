import Link from "next/link";
import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import LogoutButton from "./components/LogoutButton";

export const instant = false;

export default async function DashboardLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  const cookieStore = await cookies();
  const token = cookieStore.get("token")?.value;

  if (!token) {
    redirect("/login");
  }

  return (
    <div className="flex h-screen bg-gray-100">
      {/* Sidebar Kiri */}
      <aside className="w-64 bg-[#0B132B] text-white flex flex-col">
        <div className="p-6 text-xl font-bold tracking-wider">
          Sistem Kampus
        </div>
        <nav className="flex-1 px-4 space-y-2 mt-2">
          <Link
            href="/dashboard"
            className="block px-4 py-2.5 rounded-md hover:bg-gray-800 text-sm font-medium"
          >
            Beranda
          </Link>
          <Link
            href="/dashboard/profil"
            className="block px-4 py-2.5 rounded-md hover:bg-gray-800 text-sm font-medium"
          >
            Profil Pengguna
          </Link>
          <Link
            href="/dashboard/mahasiswa"
            className="block px-4 py-2.5 rounded-md hover:bg-gray-800 text-sm font-medium"
          >
            Data Mahasiswa
          </Link>
          <Link
            href="/dashboard/dosen"
            className="block px-4 py-2.5 rounded-md hover:bg-gray-800 text-sm font-medium"
          >
            Data Dosen
          </Link>
        </nav>
      </aside>

      {/* Konten Utama */}
      <div className="flex-1 flex flex-col overflow-hidden">
        {/* Header Atas */}
        <header className="h-16 bg-white border-b border-gray-200 flex items-center justify-between px-6 shadow-sm">
          <span className="text-gray-600 text-sm">Panel Administrasi</span>
          <LogoutButton />
        </header>

        {/* Isi Halaman */}
        <main className="flex-1 overflow-y-auto p-6">
          {children}
        </main>
      </div>
    </div>
  );
}