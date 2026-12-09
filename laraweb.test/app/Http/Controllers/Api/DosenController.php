<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Dosen;
use Illuminate\Http\Request;

class DosenController extends Controller
{
    public function index()
    {
        return response()->json(Dosen::all(), 200);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'nidn' => 'nullable|string|max:30|unique:dosens,nidn',
            'nip' => 'nullable|string|max:30|unique:dosens,nip',
            'nama_lengkap' => 'required|string|max:255',
            'jabatan_fungsional' => 'nullable|string',
            'status' => 'nullable|string',
        ]);

        $dosen = Dosen::create($validated);

        return response()->json([
            'message' => 'Data dosen berhasil disimpan',
            'data' => $dosen
        ], 201);
    }

    public function show(Dosen $dosen)
    {
        return response()->json($dosen, 200);
    }

    public function update(Request $request, Dosen $dosen)
    {
        $validated = $request->validate([
            'nidn' => 'nullable|string|max:30|unique:dosens,nidn,' . $dosen->id,
            'nip' => 'nullable|string|max:30|unique:dosens,nip,' . $dosen->id,
            'nama_lengkap' => 'required|string|max:255',
            'jabatan_fungsional' => 'nullable|string',
            'status' => 'nullable|string',
        ]);

        $dosen->update($validated);

        return response()->json([
            'message' => 'Data dosen berhasil diperbarui',
            'data' => $dosen
        ], 200);
    }

    public function destroy(Dosen $dosen)
    {
        $dosen->delete();
        return response()->json(['message' => 'Data dosen berhasil dihapus'], 200);
    }
}