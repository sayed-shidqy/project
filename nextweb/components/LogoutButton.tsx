"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import Cookies from "js-cookie";

export default function LogoutButton() {
  const router = useRouter();
  const [loading, setLoading] = useState(false);

  const handleLogout = async () => {
    setLoading(true);
    const token = Cookies.get("token");

    try {
      // Kirim request POST ke API Logout Laravel untuk mencabut token
      await fetch(`${process.env.NEXT_PUBLIC_API_URL}/logout`, {
        method: "POST",
        headers: {
          "Authorization": `Bearer ${token}`,
          "Accept": "application/json",
        },
      });
    } catch (error) {
      console.error("Gagal melakukan logout dari server:", error);
    } finally {
      // Hapus token dari browser cookies terlepas dari respons server
      Cookies.remove("token");
      setLoading(false);
      router.push("/login");
    }
  };

  return (
    <button
      onClick={handleLogout}
      disabled={loading}
      className="bg-red-600 hover:bg-red-700 text-white px-4 py-2 rounded-md text-sm font-medium transition disabled:bg-red-300"
    >
      {loading ? "Memproses..." : "Logout"}
    </button>
  );
}