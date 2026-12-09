import { cookies } from 'next/headers';
import { redirect } from 'next/navigation';
import { Suspense } from 'react';

interface UserProfile {
  id: number;
  name: string;
  email: string;
}

function decodeJwtFallback(token: string): UserProfile {
  try {
    const payloadBase64 = token.split('.')[1];
    if (payloadBase64) {
      const payload = JSON.parse(
        Buffer.from(payloadBase64, 'base64url').toString('utf-8')
      );
      return {
        id: Number(payload.sub ?? payload.id) || 0,
        name: payload.name || 'Pengguna Terautentikasi',
        email: payload.email || '-',
      };
    }
  } catch {
    // Abaikan jika format token tidak bisa di-decode
  }

  return {
    id: 0,
    name: 'Pengguna Terautentikasi',
    email: '-',
  };
}

async function getUserProfile(): Promise<UserProfile | null> {
  const cookieStore = await cookies();
  const token = cookieStore.get('token')?.value;

  if (!token) return null;

  const baseUrl = process.env.NEXT_PUBLIC_API_URL ?? 'https://laraweb.tik-pnl.my.id/api';

  const res = await fetch(`${baseUrl}/user`, {
    headers: {
      Authorization: `Bearer ${token}`,
      Accept: 'application/json',
    },
    cache: 'no-store',
  });

  if (!res.ok) {
    if (res.status === 401) return null;
    if (res.status === 403 || res.status === 404) {
      return decodeJwtFallback(token);
    }

    throw new Error(`Gagal mengambil data profil (${res.status})`);
  }

  const raw = await res.json();
  const data = raw?.user ?? raw?.data ?? raw;

  return {
    id: Number(data?.id ?? data?.sub) || decodeJwtFallback(token).id,
    name: data?.name ?? decodeJwtFallback(token).name,
    email: data?.email ?? decodeJwtFallback(token).email,
  };
}

async function DashboardContent() {
  const user = await getUserProfile();

  if (!user) {
    redirect('/login');
  }

  return (
    <div className="bg-white rounded-xl shadow-sm border border-gray-200 p-6">
      <h1 className="text-2xl font-bold text-gray-800 mb-2">
        Selamat Datang, {user.name}!
      </h1>
      <p className="text-gray-600 mb-6">Ini adalah halaman beranda dashboard Anda.</p>

      <div className="p-4 bg-blue-50 text-blue-800 rounded-md border border-blue-100">
        <h2 className="font-semibold text-lg mb-2">Informasi Akun (Server-Side)</h2>
        <ul className="space-y-1">
          <li><strong>ID:</strong> {user.id}</li>
          <li><strong>Email:</strong> {user.email}</li>
        </ul>
      </div>
    </div>
  );
}

export default function DashboardPage() {
  return (
    <Suspense fallback={<div className="text-center py-4">Memuat data dashboard...</div>}>
      <DashboardContent />
    </Suspense>
  );
}
