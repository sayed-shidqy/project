"use client";

import { useEffect, useState, use } from "react";
import { useRouter } from "next/navigation";
import Cookies from "js-cookie";
import Link from "next/link";

const JABATAN_OPTIONS = [
  "tenaga pengajar",
  "asisten ahli",
  "lektor",
  "lektor kepala",
  "guru besar",
];

const STATUS_OPTIONS = [
  "aktif",
  "cuti",
  "tugas di instansi lain",
  "nonaktif",
];

export default function EditDosenPage({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const resolvedParams = use(params);
  const id = resolvedParams.id;
  const router = useRouter();

  const [loading, setLoading] = useState(false);
  const [fetching, setFetching] = useState(true);
  const [formData, setFormData] = useState({
    nidn: "",
    nip: "",
    tmt: "",
    nama_lengkap: "",
    jenis_kelamin: "1",
    pangkat_id: "",
    kelompok_bidang_keahlian_id: "",
    program_studi_id: "",
    bidang_keilmuan: "",
    jabatan_fungsional: "tenaga pengajar",
    status: "aktif",
    foto: "",
  });

  useEffect(() => {
    async function fetchDosenDetail() {
      const token = Cookies.get("token");
      const baseUrl =
        process.env.NEXT_PUBLIC_API_URL ?? "https://laraweb.tik-pnl.my.id/api";

      try {
        const res = await fetch(`${baseUrl}/dosen/${id}`, {
          headers: {
            Authorization: `Bearer ${token}`,
            Accept: "application/json",
          },
        });

        const text = await res.text();
        if (!text) return;

        const json = JSON.parse(text);
        const data = json.data || json;

        const rawJabatan = String(
          data.jabatan_fungsional || "tenaga pengajar"
        )
          .toLowerCase()
          .trim();
        const rawStatus = String(data.status || "aktif")
          .toLowerCase()
          .trim();

        const rawTmt = String(data.tmt || "");
        const formattedTmt = rawTmt.includes("T")
          ? rawTmt.split("T")[0]
          : rawTmt;

        const jk = data.jenis_kelamin;
        const normalizedJk =
          jk === false || jk === 0 || jk === "0" || jk === "false" || jk === "P"
            ? "0"
            : "1";

        setFormData({
          nidn: data.nidn ? String(data.nidn) : "",
          nip: data.nip ? String(data.nip) : "",
          tmt: formattedTmt,
          nama_lengkap: data.nama_lengkap || data.nama || "",
          jenis_kelamin: normalizedJk,
          pangkat_id: data.pangkat_id != null ? String(data.pangkat_id) : "",
          kelompok_bidang_keahlian_id:
            data.kelompok_bidang_keahlian_id != null
              ? String(data.kelompok_bidang_keahlian_id)
              : data.kbk_id != null
              ? String(data.kbk_id)
              : "",
          program_studi_id:
            data.program_studi_id != null ? String(data.program_studi_id) : "",
          bidang_keilmuan: data.bidang_keilmuan || "",
          jabatan_fungsional: JABATAN_OPTIONS.includes(rawJabatan)
            ? rawJabatan
            : "tenaga pengajar",
          status: STATUS_OPTIONS.includes(rawStatus) ? rawStatus : "aktif",
          foto: data.foto || data.url_foto || "",
        });
      } catch (error) {
        console.error("Gagal mengambil detail dosen:", error);
      } finally {
        setFetching(false);
      }
    }

    fetchDosenDetail();
  }, [id]);

  const handleChange = (
    e: React.ChangeEvent<HTMLInputElement | HTMLSelectElement>
  ) => {
    setFormData({ ...formData, [e.target.name]: e.target.value });
  };

  const toIntOrNull = (val: string) => {
    const trimmed = val.trim();
    if (!trimmed) return null;
    const parsed = Number(trimmed);
    return Number.isNaN(parsed) ? null : parsed;
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);

    const token = Cookies.get("token");
    const baseUrl =
      process.env.NEXT_PUBLIC_API_URL ?? "https://laraweb.tik-pnl.my.id/api";

    const kbkId = toIntOrNull(formData.kelompok_bidang_keahlian_id);

    const payload = {
      nidn: formData.nidn.trim() || null,
      nip: formData.nip.trim() || null,
      tmt: formData.tmt.trim() || null,
      nama: formData.nama_lengkap.trim(),
      nama_lengkap: formData.nama_lengkap.trim(),
      jenis_kelamin: formData.jenis_kelamin === "1" ? 1 : 0,
      pangkat_id: toIntOrNull(formData.pangkat_id),
      kelompok_bidang_keahlian_id: kbkId,
      kbk_id: kbkId,
      program_studi_id: toIntOrNull(formData.program_studi_id),
      bidang_keilmuan: formData.bidang_keilmuan.trim() || null,
      jabatan_fungsional: formData.jabatan_fungsional,
      status: formData.status,
      foto: formData.foto.trim() || null,
    };

    try {
      const res = await fetch(`${baseUrl}/dosen/${id}`, {
        method: "PUT",
        headers: {
          "Content-Type": "application/json",
          Authorization: `Bearer ${token}`,
          Accept: "application/json",
        },
        body: JSON.stringify(payload),
      });

      const text = await res.text();
      let json: any = {};
      try {
        if (text) json = JSON.parse(text);
      } catch (err) {
        console.error("Parse JSON error:", text);
      }

      if (res.ok) {
        router.push("/dashboard/dosen");
        router.refresh();
      } else {
        alert(
          "Gagal memperbarui: " +
            JSON.stringify(json.errors || json.message || "Terjadi kesalahan")
        );
      }
    } catch (error) {
      console.error(error);
      alert("Terjadi kesalahan koneksi ke server.");
    } finally {
      setLoading(false);
    }
  };

  if (fetching) {
    return (
      <div className="p-6 text-center text-gray-500">Memuat data...</div>
    );
  }

  return (
    <div className="max-w-2xl mx-auto bg-white p-6 rounded-lg shadow-sm border border-gray-200">
      <div className="flex justify-between items-center mb-6">
        <h1 className="text-2xl font-bold text-gray-800">Edit Data Dosen</h1>
        <Link
          href="/dashboard/dosen"
          className="text-gray-600 hover:text-gray-900 text-sm"
        >
          &larr; Kembali
        </Link>
      </div>

      <form onSubmit={handleSubmit} className="space-y-4">
        <div>
          <label className="block text-sm font-medium text-gray-700 mb-1">
            NIDN (maks. 10 digit)
          </label>
          <input
            type="text"
            name="nidn"
            maxLength={10}
            value={formData.nidn}
            onChange={handleChange}
            className="w-full px-3 py-2 border border-gray-300 rounded-md text-gray-900 text-sm"
            placeholder="Contoh: 0025128501"
          />
        </div>

        <div>
          <label className="block text-sm font-medium text-gray-700 mb-1">
            NIP (maks. 18 digit)
          </label>
          <input
            type="text"
            name="nip"
            maxLength={18}
            value={formData.nip}
            onChange={handleChange}
            className="w-full px-3 py-2 border border-gray-300 rounded-md text-gray-900 text-sm"
            placeholder="Contoh: 198905102022031006"
          />
        </div>

        <div>
          <label className="block text-sm font-medium text-gray-700 mb-1">
            TMT (YYYY-MM-DD)
          </label>
          <input
            type="date"
            name="tmt"
            value={formData.tmt}
            onChange={handleChange}
            className="w-full px-3 py-2 border border-gray-300 rounded-md text-gray-900 text-sm"
          />
        </div>

        <div>
          <label className="block text-sm font-medium text-gray-700 mb-1">
            Nama Lengkap &amp; Gelar *
          </label>
          <input
            type="text"
            name="nama_lengkap"
            value={formData.nama_lengkap}
            onChange={handleChange}
            required
            className="w-full px-3 py-2 border border-gray-300 rounded-md text-gray-900 text-sm"
            placeholder="Contoh: Dr. Budi, M.Kom."
          />
        </div>

        <div>
          <label className="block text-sm font-medium text-gray-700 mb-1">
            Jenis Kelamin
          </label>
          <select
            name="jenis_kelamin"
            value={formData.jenis_kelamin}
            onChange={handleChange}
            className="w-full px-3 py-2 border border-gray-300 rounded-md text-gray-900 text-sm"
          >
            <option value="1">Laki-laki</option>
            <option value="0">Perempuan</option>
          </select>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
          <div>
            <label className="block text-sm font-medium text-gray-700 mb-1">
              ID Pangkat
            </label>
            <input
              type="number"
              name="pangkat_id"
              value={formData.pangkat_id}
              onChange={handleChange}
              className="w-full px-3 py-2 border border-gray-300 rounded-md text-gray-900 text-sm"
              placeholder="Contoh: 1"
            />
          </div>

          <div>
            <label className="block text-sm font-medium text-gray-700 mb-1">
              ID Kelompok Bidang Keahlian
            </label>
            <input
              type="number"
              name="kelompok_bidang_keahlian_id"
              value={formData.kelompok_bidang_keahlian_id}
              onChange={handleChange}
              className="w-full px-3 py-2 border border-gray-300 rounded-md text-gray-900 text-sm"
              placeholder="Contoh: 1"
            />
          </div>

          <div>
            <label className="block text-sm font-medium text-gray-700 mb-1">
              ID Program Studi
            </label>
            <input
              type="number"
              name="program_studi_id"
              value={formData.program_studi_id}
              onChange={handleChange}
              className="w-full px-3 py-2 border border-gray-300 rounded-md text-gray-900 text-sm"
              placeholder="Contoh: 1"
            />
          </div>
        </div>

        <div>
          <label className="block text-sm font-medium text-gray-700 mb-1">
            Bidang Keilmuan
          </label>
          <input
            type="text"
            name="bidang_keilmuan"
            value={formData.bidang_keilmuan}
            onChange={handleChange}
            className="w-full px-3 py-2 border border-gray-300 rounded-md text-gray-900 text-sm"
            placeholder="Contoh: Jaringan Komputer / Keamanan Siber"
          />
        </div>

        <div>
          <label className="block text-sm font-medium text-gray-700 mb-1">
            Jabatan Fungsional
          </label>
          <select
            name="jabatan_fungsional"
            value={formData.jabatan_fungsional}
            onChange={handleChange}
            className="w-full px-3 py-2 border border-gray-300 rounded-md text-gray-900 text-sm"
          >
            <option value="tenaga pengajar">Tenaga Pengajar</option>
            <option value="asisten ahli">Asisten Ahli</option>
            <option value="lektor">Lektor</option>
            <option value="lektor kepala">Lektor Kepala</option>
            <option value="guru besar">Guru Besar</option>
          </select>
        </div>

        <div>
          <label className="block text-sm font-medium text-gray-700 mb-1">
            Status
          </label>
          <select
            name="status"
            value={formData.status}
            onChange={handleChange}
            className="w-full px-3 py-2 border border-gray-300 rounded-md text-gray-900 text-sm"
          >
            <option value="aktif">Aktif</option>
            <option value="cuti">Cuti</option>
            <option value="tugas di instansi lain">Tugas Di Instansi Lain</option>
            <option value="nonaktif">Nonaktif</option>
          </select>
        </div>

        <div>
          <label className="block text-sm font-medium text-gray-700 mb-1">
            URL Foto (opsional)
          </label>
          <input
            type="url"
            name="foto"
            value={formData.foto}
            onChange={handleChange}
            className="w-full px-3 py-2 border border-gray-300 rounded-md text-gray-900 text-sm"
            placeholder="https://..."
          />
        </div>

        <div className="flex justify-end space-x-3 pt-4">
          <Link
            href="/dashboard/dosen"
            className="px-4 py-2 border border-gray-300 rounded-md text-gray-700 hover:bg-gray-50 text-sm font-medium"
          >
            Batal
          </Link>
          <button
            type="submit"
            disabled={loading}
            className="px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700 text-sm font-medium disabled:opacity-50"
          >
            {loading ? "Menyimpan..." : "Perbarui Data"}
          </button>
        </div>
      </form>
    </div>
  );
}