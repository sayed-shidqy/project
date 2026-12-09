"use client";

import { useState, useEffect, use } from "react";
import { useRouter } from "next/navigation";
import Cookies from "js-cookie";
import Link from "next/link";

const GOLONGAN_DARAH_OPTIONS = ["A", "B", "AB", "O"];

export default function EditMahasiswaPage({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const resolvedParams = use(params);
  const id = resolvedParams.id;
  const router = useRouter();

  const [formData, setFormData] = useState({
    nim: "",
    nama: "",
    program_studi_id: "1",
    email: "",
    nomor_hp: "",
    jenis_kelamin: "true",
    golongan_darah: "",
    tempat_lahir: "",
    tanggal_lahir: "",
  });
  const [loading, setLoading] = useState(false);
  const [fetching, setFetching] = useState(true);

  useEffect(() => {
    const fetchMahasiswa = async () => {
      const token = Cookies.get("token");
      const baseUrl =
        process.env.NEXT_PUBLIC_API_URL ?? "https://laraweb.tik-pnl.my.id/api";

      try {
        const res = await fetch(`${baseUrl}/mahasiswa/${id}`, {
          headers: {
            Authorization: `Bearer ${token}`,
            Accept: "application/json",
          },
        });
        if (res.ok) {
          const json = await res.json();
          const data = json.data || json;

          const jkValue =
            data.jenis_kelamin === true ||
            data.jenis_kelamin === 1 ||
            data.jenis_kelamin === "1" ||
            data.jenis_kelamin === "true"
              ? "true"
              : "false";

          const rawGd = String(data.golongan_darah || "")
            .toUpperCase()
            .trim();

          setFormData({
            nim: data.nim ? String(data.nim) : "",
            nama: data.nama || "",
            program_studi_id:
              data.program_studi_id != null
                ? String(data.program_studi_id)
                : "1",
            email: data.email || "",
            nomor_hp: data.nomor_hp || "",
            jenis_kelamin: jkValue,
            golongan_darah: GOLONGAN_DARAH_OPTIONS.includes(rawGd)
              ? rawGd
              : "",
            tempat_lahir: data.tempat_lahir || "",
            tanggal_lahir: data.tanggal_lahir
              ? String(data.tanggal_lahir).split("T")[0]
              : "",
          });
        } else {
          alert("Gagal mengambil data mahasiswa");
        }
      } catch (error) {
        console.error(error);
      } finally {
        setFetching(false);
      }
    };

    fetchMahasiswa();
  }, [id]);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);
    const token = Cookies.get("token");
    const baseUrl =
      process.env.NEXT_PUBLIC_API_URL ?? "https://laraweb.tik-pnl.my.id/api";

    const parsedProdiId = Number(formData.program_studi_id);
    const prodiId =
      formData.program_studi_id.trim() !== "" && !Number.isNaN(parsedProdiId)
        ? parsedProdiId
        : 1;

    const trimmedNim = formData.nim.trim();
    const resolvedEmail =
      formData.email.trim() ||
      (trimmedNim.length >= 3
        ? `mahasiswa_${trimmedNim.slice(-3)}@student.pnl.ac.id`
        : `mahasiswa_${trimmedNim}@student.pnl.ac.id`);

    const payload = {
      nim: trimmedNim,
      nama: formData.nama.trim(),
      program_studi_id: prodiId,
      email: resolvedEmail,
      nomor_hp: formData.nomor_hp.trim(),
      jenis_kelamin: formData.jenis_kelamin === "true",
      golongan_darah: formData.golongan_darah.trim() || null,
      tempat_lahir: formData.tempat_lahir.trim(),
      tanggal_lahir: formData.tanggal_lahir,
    };

    try {
      const res = await fetch(`${baseUrl}/mahasiswa/${id}`, {
        method: "PUT",
        headers: {
          "Content-Type": "application/json",
          Authorization: `Bearer ${token}`,
          Accept: "application/json",
        },
        body: JSON.stringify(payload),
      });

      if (res.ok) {
        router.push("/dashboard/mahasiswa");
        router.refresh();
      } else {
        const errorData = await res.json();
        console.log("Detail Error:", errorData);
        alert(
          JSON.stringify(
            errorData.errors || errorData.message || "Terjadi kesalahan validasi"
          )
        );
      }
    } catch (error) {
      console.error(error);
    } finally {
      setLoading(false);
    }
  };

  if (fetching) {
    return (
      <div className="text-center py-10 text-gray-500">
        Memuat formulir edit...
      </div>
    );
  }

  return (
    <div className="max-w-2xl mx-auto bg-white p-6 rounded-lg shadow-sm border border-gray-200">
      <h1 className="text-2xl font-bold text-gray-800 mb-6">Edit Mahasiswa</h1>

      <form onSubmit={handleSubmit} className="space-y-4">
        <div>
          <label className="block text-sm font-medium text-gray-700">
            NIM (13 Digit)
          </label>
          <input
            type="text"
            required
            value={formData.nim}
            onChange={(e) => setFormData({ ...formData, nim: e.target.value })}
            className="mt-1 w-full border border-gray-300 rounded-md p-2 text-gray-900 placeholder-gray-400 focus:ring-blue-500 focus:border-blue-500"
          />
        </div>
        <div>
          <label className="block text-sm font-medium text-gray-700">
            Nama Lengkap
          </label>
          <input
            type="text"
            required
            value={formData.nama}
            onChange={(e) => setFormData({ ...formData, nama: e.target.value })}
            className="mt-1 w-full border border-gray-300 rounded-md p-2 text-gray-900 placeholder-gray-400"
          />
        </div>
        <div>
          <label className="block text-sm font-medium text-gray-700">
            ID Program Studi
          </label>
          <input
            type="number"
            required
            value={formData.program_studi_id}
            onChange={(e) =>
              setFormData({ ...formData, program_studi_id: e.target.value })
            }
            className="mt-1 w-full border border-gray-300 rounded-md p-2 text-gray-900 placeholder-gray-400"
          />
        </div>
        <div>
          <label className="block text-sm font-medium text-gray-700">
            Email
          </label>
          <input
            type="email"
            value={formData.email}
            onChange={(e) =>
              setFormData({ ...formData, email: e.target.value })
            }
            className="mt-1 w-full border border-gray-300 rounded-md p-2 text-gray-900 placeholder-gray-400"
          />
        </div>
        <div>
          <label className="block text-sm font-medium text-gray-700">
            Nomor HP
          </label>
          <input
            type="text"
            value={formData.nomor_hp}
            onChange={(e) =>
              setFormData({ ...formData, nomor_hp: e.target.value })
            }
            className="mt-1 w-full border border-gray-300 rounded-md p-2 text-gray-900 placeholder-gray-400"
          />
        </div>
        <div>
          <label className="block text-sm font-medium text-gray-700">
            Jenis Kelamin
          </label>
          <select
            value={formData.jenis_kelamin}
            onChange={(e) =>
              setFormData({ ...formData, jenis_kelamin: e.target.value })
            }
            className="mt-1 w-full border border-gray-300 rounded-md p-2 bg-white text-gray-900"
          >
            <option value="true">Laki-laki</option>
            <option value="false">Perempuan</option>
          </select>
        </div>
        <div>
          <label className="block text-sm font-medium text-gray-700">
            Golongan Darah (opsional)
          </label>
          <select
            value={formData.golongan_darah}
            onChange={(e) =>
              setFormData({ ...formData, golongan_darah: e.target.value })
            }
            className="mt-1 w-full border border-gray-300 rounded-md p-2 bg-white text-gray-900"
          >
            <option value="">Kosongkan</option>
            <option value="A">A</option>
            <option value="B">B</option>
            <option value="AB">AB</option>
            <option value="O">O</option>
          </select>
        </div>
        <div>
          <label className="block text-sm font-medium text-gray-700">
            Tempat Lahir
          </label>
          <input
            type="text"
            required
            value={formData.tempat_lahir}
            onChange={(e) =>
              setFormData({ ...formData, tempat_lahir: e.target.value })
            }
            className="mt-1 w-full border border-gray-300 rounded-md p-2 text-gray-900 placeholder-gray-400"
          />
        </div>
        <div>
          <label className="block text-sm font-medium text-gray-700">
            Tanggal Lahir
          </label>
          <input
            type="date"
            required
            value={formData.tanggal_lahir}
            onChange={(e) =>
              setFormData({ ...formData, tanggal_lahir: e.target.value })
            }
            className="mt-1 w-full border border-gray-300 rounded-md p-2 text-gray-900"
          />
        </div>

        <div className="flex space-x-3 pt-4">
          <button
            type="submit"
            disabled={loading}
            className="bg-blue-600 text-white px-4 py-2 rounded-md hover:bg-blue-700 disabled:bg-blue-300"
          >
            {loading ? "Menyimpan..." : "Perbarui Data"}
          </button>
          <Link
            href="/dashboard/mahasiswa"
            className="bg-gray-200 text-gray-700 px-4 py-2 rounded-md hover:bg-gray-300"
          >
            Batal
          </Link>
        </div>
      </form>
    </div>
  );
}