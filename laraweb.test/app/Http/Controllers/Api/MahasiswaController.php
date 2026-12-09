<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\MahasiswaResource;
use App\Models\Mahasiswa;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class MahasiswaController extends Controller
{
    public function index(Request $request)
    {
        $mahasiswa = Mahasiswa::when($request->q, function ($query, $q) {
            $query->where('nama', 'like', '%' . $q . '%');
        })->latest()->paginate(5);

        return new MahasiswaResource(true, 'List Data Mahasiswa', $mahasiswa);
    }

    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'nim'              => 'required|size:13|unique:mahasiswa',
            'nama'             => 'required|max:100',
            'program_studi_id' => 'required|exists:program_studis,id',
            'email'            => 'required|email|max:100|unique:mahasiswa',
            'nomor_hp'         => 'required|max:15|unique:mahasiswa',
            'jenis_kelamin'    => 'required|boolean',
            'tempat_lahir'     => 'required|max:100',
            'tanggal_lahir'    => 'required|date',
            'golongan_darah'   => 'nullable|in:A,B,AB,O',
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        $mahasiswa = Mahasiswa::create($request->all());

        if ($mahasiswa) {
            return new MahasiswaResource(true, 'Data Mahasiswa Berhasil Ditambahkan!', $mahasiswa);
        }

        return new MahasiswaResource(false, 'Data Mahasiswa Gagal Ditambahkan!', null);
    }

    public function show(Mahasiswa $mahasiswa)
    {
        if ($mahasiswa) {
            return new MahasiswaResource(true, 'Detail Data Mahasiswa!', $mahasiswa);
        }

        return new MahasiswaResource(false, 'Data Mahasiswa Tidak Ditemukan!', null);
    }

    public function update(Request $request, Mahasiswa $mahasiswa)
    {
        $validator = Validator::make($request->all(), [
            'nama'             => 'required|max:100',
            'nim'              => 'required|size:13|unique:mahasiswa,nim,' . $mahasiswa->id,
            'program_studi_id' => 'required|exists:program_studis,id',
            'email'            => 'required|email|max:100|unique:mahasiswa,email,' . $mahasiswa->id,
            'nomor_hp'         => 'required|max:15|unique:mahasiswa,nomor_hp,' . $mahasiswa->id,
            'jenis_kelamin'    => 'required|boolean',
            'tempat_lahir'     => 'required|max:100',
            'tanggal_lahir'    => 'required|date',
            'golongan_darah'   => 'nullable|in:A,B,AB,O',
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        $mahasiswa->update($request->all());

        if ($mahasiswa) {
            return new MahasiswaResource(true, 'Data Mahasiswa Berhasil Diubah!', $mahasiswa);
        }

        return new MahasiswaResource(false, 'Data Mahasiswa Gagal Diubah!', null);
    }

    public function destroy(Mahasiswa $mahasiswa)
    {
        $mahasiswa->delete();

        if ($mahasiswa) {
            return new MahasiswaResource(true, 'Data Mahasiswa Berhasil Dihapus!', null);
        }

        return new MahasiswaResource(false, 'Data Mahasiswa Gagal Dihapus!', null);
    }
}