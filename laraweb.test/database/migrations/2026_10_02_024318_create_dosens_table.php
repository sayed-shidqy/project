<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('dosens', function (Blueprint $table) {
            $table->id();
            $table->string('nidn', 30)->unique()->nullable();
            $table->string('nip', 30)->unique()->nullable();
            $table->date('tmt')->nullable();
            $table->string('nama_lengkap');
            $table->string('jabatan_fungsional')->default('tenaga pengajar');
            $table->string('status')->default('aktif');
            $table->timestamps();
            $table->softDeletes();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('dosens');
    }
};