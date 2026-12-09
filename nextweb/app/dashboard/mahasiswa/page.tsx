import Link from "next/link";
import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { Suspense } from "react";
import DeleteButton from "./components/DeleteButton";

const PRODI_MAP: Record<string, string> = {
  "1": "IT",
  "2": "TRMM",
  "3": "TRKJ",
};

export interface Mahasiswa {
  id: number;
  nim: string;
  nama: string;
  program_studi_id?: number | string | null;
  prodi_id?: number | string | null;
  prodi?: string | { id?: number | string; nama?: string; nama_prodi?: string } | null;
  program_studi?: string | { id?: number | string; nama?: string; nama_prodi?: string } | null;
  email?: string;
  nomor_hp?: string;
  jenis_kelamin?: boolean | number;
  golongan_darah?: string | null;
  tempat_lahir?: string;
  tanggal_lahir?: string;
}

function formatProdi(mhs: Mahasiswa): string {
  if (typeof mhs.prodi === "string" && mhs.prodi.trim()) {
    return mhs.prodi.trim();
  }
  if (mhs.prodi && typeof mhs.prodi === "object") {
    const namaObj = mhs.prodi.nama || mhs.prodi.nama_prodi;
    if (namaObj) return String(namaObj);
  }

  if (typeof mhs.program_studi === "string" && mhs.program_studi.trim()) {
    return mhs.program_studi.trim();
  }
  if (mhs.program_studi && typeof mhs.program_studi === "object") {
    const namaObj = mhs.program_studi.nama || mhs.program_studi.nama_prodi;
    if (namaObj) return String(namaObj);
  }

  const rawId =
    mhs.program_studi_id ??
    mhs.prodi_id ??
    (typeof mhs.prodi === "object" ? mhs.prodi?.id : undefined) ??
    (typeof mhs.program_studi === "object" ? mhs.program_studi?.id : undefined);

  if (rawId === null || rawId === undefined || String(rawId).trim() === "") {
    return "-";
  }

  const key = String(rawId).trim();
  return PRODI_MAP[key] ? `${PRODI_MAP[key]} (ID: ${key})` : `ID: ${key}`;
}

async function getMahasiswas(): Promise<Mahasiswa[]> {
  const cookieStore = await cookies();
  const token = cookieStore.get("token")?.value;

  if (!token) {
    redirect("/login");
  }

  const baseUrl =
    process.env.NEXT_PUBLIC_API_URL ?? "https://laraweb.tik-pnl.my.id/api";

  const res = await fetch(`${baseUrl}/mahasiswa`, {
    headers: {
      Authorization: `Bearer ${token}`,
      Accept: "application/json",
    },
    cache: "no-store",
  });

  if (res.status === 401) {
    redirect("/login");
  }

  if (!res.ok) {
    const errText = await res.text().catch(() => "");
    throw new Error(
      `Gagal mengambil data mahasiswa (${res.status}): ${errText || res.statusText}`
    );
  }

  const json = await res.json();

  if (Array.isArray(json)) {
    return json;
  } else if (json.data && Array.isArray(json.data)) {
    return json.data;
  } else if (json.data?.data && Array.isArray(json.data.data)) {
    return json.data.data;
  }

  return [];
}

async function MahasiswaTableContent() {
  const mahasiswas = await getMahasiswas();

  return (
    <div className="overflow-x-auto">
      <table className="min-w-full divide-y divide-gray-200">
        <thead className="bg-gray-50">
          <tr>
            <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              NIM
            </th>
            <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              Nama
            </th>
            <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              Prodi
            </th>
            <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              Email
            </th>
            <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              No. HP
            </th>
            <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              JK
            </th>
            <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              Gol. Darah
            </th>
            <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              TTL
            </th>
            <th className="px-4 py-3 text-center text-xs font-medium text-gray-500 uppercase tracking-wider">
              Aksi
            </th>
          </tr>
        </thead>
        <tbody className="bg-white divide-y divide-gray-200">
          {mahasiswas.map((mhs) => (
            <tr key={mhs.id}>
              <td className="px-4 py-4 whitespace-nowrap text-sm text-gray-900">
                {mhs.nim}
              </td>
              <td className="px-4 py-4 whitespace-nowrap text-sm text-gray-900">
                {mhs.nama}
              </td>
              <td className="px-4 py-4 whitespace-nowrap text-sm text-gray-900">
                {formatProdi(mhs)}
              </td>
              <td className="px-4 py-4 whitespace-nowrap text-sm text-gray-900">
                {mhs.email || "-"}
              </td>
              <td className="px-4 py-4 whitespace-nowrap text-sm text-gray-900">
                {mhs.nomor_hp || "-"}
              </td>
              <td className="px-4 py-4 whitespace-nowrap text-sm text-gray-900">
                {mhs.jenis_kelamin === true || mhs.jenis_kelamin === 1
                  ? "Laki-laki"
                  : "Perempuan"}
              </td>
              <td className="px-4 py-4 whitespace-nowrap text-sm text-gray-900">
                {mhs.golongan_darah || "-"}
              </td>
              <td className="px-4 py-4 whitespace-nowrap text-sm text-gray-900">
                {mhs.tempat_lahir
                  ? `${mhs.tempat_lahir}, ${
                      mhs.tanggal_lahir ? mhs.tanggal_lahir.split("T")[0] : ""
                    }`
                  : "-"}
              </td>
              <td className="px-4 py-4 whitespace-nowrap text-sm font-medium text-center space-x-2">
                <Link
                  href={`/dashboard/mahasiswa/${mhs.id}/edit`}
                  className="text-indigo-600 hover:text-indigo-900"
                >
                  Edit
                </Link>
                <DeleteButton id={mhs.id} />
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

export default function MahasiswaPage() {
  return (
    <div className="bg-white p-6 rounded-lg shadow-sm border border-gray-200">
      <div className="flex justify-between items-center mb-6">
        <h1 className="text-2xl font-bold text-gray-800">Data Mahasiswa</h1>
        <Link
          href="/dashboard/mahasiswa/create"
          className="bg-blue-600 text-white px-4 py-2 rounded-md hover:bg-blue-700"
        >
          + Tambah Data
        </Link>
      </div>

      <Suspense
        fallback={
          <div className="text-center py-6 text-gray-500">
            Memuat data mahasiswa...
          </div>
        }
      >
        <MahasiswaTableContent />
      </Suspense>
    </div>
  );
}