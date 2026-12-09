import Link from "next/link";
import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { Suspense } from "react";
import DeleteButton from "./components/DeleteDosenButton";

const PRODI_MAP: Record<string, string> = {
  "1": "IT",
  "2": "TRMM",
  "3": "TRKJ",
};

type RelasiObj =
  | {
      id?: number | string | null;
      nama?: string | null;
      nama_prodi?: string | null;
      program_studi?: string | null;
    }
  | string
  | null
  | undefined;

export interface Dosen {
  id: number;
  nidn?: string | null;
  nip?: string | null;
  tmt?: string | null;
  nama?: string | null;
  nama_lengkap?: string | null;
  jenis_kelamin?: boolean | number | string | null;
  pangkat_id?: number | string | null;
  pangkat?: RelasiObj;
  kelompok_bidang_keahlian_id?: number | string | null;
  kbk_id?: number | string | null;
  kelompok_bidang_keahlian?: RelasiObj;
  kbk?: RelasiObj;
  program_studi_id?: number | string | null;
  prodi_id?: number | string | null;
  program_studi?: RelasiObj;
  prodi?: RelasiObj;
  bidang_keilmuan?: string | null;
  jabatan_fungsional?: string | null;
  jabatan?: string | null;
  status?: string | null;
  foto?: string | null;
  url_foto?: string | null;
}

async function getDosens(): Promise<Dosen[]> {
  const cookieStore = await cookies();
  const token = cookieStore.get("token")?.value;

  if (!token) {
    redirect("/login");
  }

  const baseUrl =
    process.env.NEXT_PUBLIC_API_URL ?? "https://laraweb.tik-pnl.my.id/api";

  const res = await fetch(`${baseUrl}/dosen`, {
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
      `Gagal mengambil data dosen (${res.status}): ${errText || res.statusText}`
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

function extractIdOrLabel(
  directId: number | string | null | undefined,
  relasi: RelasiObj,
  map?: Record<string, string>
): string {
  let idVal = directId;
  let namaVal = "";

  if (typeof relasi === "string" && relasi.trim()) {
    namaVal = relasi.trim();
  } else if (relasi && typeof relasi === "object") {
    if (idVal === null || idVal === undefined || String(idVal).trim() === "") {
      idVal = relasi.id;
    }
    namaVal = String(
      relasi.nama || relasi.nama_prodi || relasi.program_studi || ""
    ).trim();
  }

  const key =
    idVal !== null && idVal !== undefined && String(idVal).trim() !== ""
      ? String(idVal).trim()
      : "";

  if (namaVal && key) return `${namaVal} (${key})`;
  if (namaVal) return namaVal;
  if (!key) return "-";
  if (map && map[key]) return `${map[key]} (${key})`;
  return key;
}

function formatJk(jk: Dosen["jenis_kelamin"]): string {
  if (jk === false || jk === 0 || jk === "0" || jk === "false" || jk === "P") {
    return "Perempuan";
  }
  return "Laki-laki";
}

function formatTanggal(raw?: string | null): string {
  if (!raw) return "-";
  return String(raw).split("T")[0];
}

async function DosenTableContent() {
  const dosens = await getDosens();

  return (
    <div className="overflow-x-auto">
      <table className="min-w-full divide-y divide-gray-200">
        <thead className="bg-gray-50">
          <tr>
            <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              NIDN
            </th>
            <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              NIP
            </th>
            <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              Nama Lengkap
            </th>
            <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              JK
            </th>
            <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              TMT
            </th>
            <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              ID Pangkat
            </th>
            <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              ID KBK
            </th>
            <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              ID Prodi
            </th>
            <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              Bidang Keilmuan
            </th>
            <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              Jabatan
            </th>
            <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              Status
            </th>
            <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              Foto
            </th>
            <th className="px-4 py-3 text-center text-xs font-medium text-gray-500 uppercase tracking-wider">
              Aksi
            </th>
          </tr>
        </thead>
        <tbody className="bg-white divide-y divide-gray-200">
          {dosens.map((dsn) => {
            const nama = dsn.nama_lengkap || dsn.nama || "-";
            const pangkat = extractIdOrLabel(dsn.pangkat_id, dsn.pangkat);
            const kbk = extractIdOrLabel(
              dsn.kelompok_bidang_keahlian_id ?? dsn.kbk_id,
              dsn.kelompok_bidang_keahlian ?? dsn.kbk
            );
            const prodi = extractIdOrLabel(
              dsn.program_studi_id ?? dsn.prodi_id,
              dsn.program_studi ?? dsn.prodi,
              PRODI_MAP
            );
            const jabatan = dsn.jabatan_fungsional || dsn.jabatan || "-";
            const fotoUrl = dsn.foto || dsn.url_foto || "";

            return (
              <tr key={dsn.id}>
                <td className="px-4 py-4 whitespace-nowrap text-sm text-gray-900">
                  {dsn.nidn || "-"}
                </td>
                <td className="px-4 py-4 whitespace-nowrap text-sm text-gray-900">
                  {dsn.nip || "-"}
                </td>
                <td className="px-4 py-4 whitespace-nowrap text-sm text-gray-900">
                  {nama}
                </td>
                <td className="px-4 py-4 whitespace-nowrap text-sm text-gray-900">
                  {formatJk(dsn.jenis_kelamin)}
                </td>
                <td className="px-4 py-4 whitespace-nowrap text-sm text-gray-900">
                  {formatTanggal(dsn.tmt)}
                </td>
                <td className="px-4 py-4 whitespace-nowrap text-sm text-gray-900">
                  {pangkat}
                </td>
                <td className="px-4 py-4 whitespace-nowrap text-sm text-gray-900">
                  {kbk}
                </td>
                <td className="px-4 py-4 whitespace-nowrap text-sm text-gray-900">
                  {prodi}
                </td>
                <td className="px-4 py-4 whitespace-nowrap text-sm text-gray-900">
                  {dsn.bidang_keilmuan || "-"}
                </td>
                <td className="px-4 py-4 whitespace-nowrap text-sm text-gray-900">
                  {jabatan}
                </td>
                <td className="px-4 py-4 whitespace-nowrap text-sm text-gray-900">
                  {dsn.status || "-"}
                </td>
                <td className="px-4 py-4 whitespace-nowrap text-sm text-gray-900">
                  {fotoUrl ? (
                    <a
                      href={fotoUrl}
                      target="_blank"
                      rel="noreferrer"
                      className="text-blue-600 hover:underline"
                    >
                      Lihat Foto
                    </a>
                  ) : (
                    "-"
                  )}
                </td>
                <td className="px-4 py-4 whitespace-nowrap text-sm font-medium text-center space-x-2">
                  <Link
                    href={`/dashboard/dosen/${dsn.id}/edit`}
                    className="text-indigo-600 hover:text-indigo-900"
                  >
                    Edit
                  </Link>
                  <DeleteButton id={dsn.id} />
                </td>
              </tr>
            );
          })}
        </tbody>
      </table>
    </div>
  );
}

export default function DosenPage() {
  return (
    <div className="bg-white p-6 rounded-lg shadow-sm border border-gray-200">
      <div className="flex justify-between items-center mb-6">
        <h1 className="text-2xl font-bold text-gray-800">Data Dosen</h1>
        <Link
          href="/dashboard/dosen/create"
          className="bg-blue-600 text-white px-4 py-2 rounded-md hover:bg-blue-700"
        >
          + Tambah Dosen
        </Link>
      </div>

      <Suspense
        fallback={
          <div className="text-center py-6 text-gray-500">
            Memuat data dosen...
          </div>
        }
      >
        <DosenTableContent />
      </Suspense>
    </div>
  );
}