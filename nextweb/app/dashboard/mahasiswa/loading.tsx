export default function Loading() {
  return (
    <div className="flex justify-center items-center py-20">
      <div className="text-center">
        <div className="inline-block animate-spin rounded-full h-8 w-8 border-4 border-blue-600 border-t-transparent"></div>
        <p className="mt-2 text-gray-600 font-medium">Memuat data mahasiswa...</p>
      </div>
    </div>
  );
}