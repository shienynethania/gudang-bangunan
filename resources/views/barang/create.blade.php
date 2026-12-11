@extends('layout')
@section('content')
<h4>Tambah Barang</h4>
<form action="{{ route('barang.store') }}" method="POST">
  @csrf
  <div class="mb-3">
    <label class="form-label">Jenis</label>
    <select name="jenis" class="form-select" required>
      <option value="">-- pilih jenis --</option>
      @foreach($jenis as $j)
        <option value="{{ $j->jenis }}" @selected(old('jenis') == $j->jenis)>{{ $j->nama_jenis }}</option>
      @endforeach
    </select>
  </div>
  <div class="mb-3">
    <label class="form-label">Nama Barang</label>
    <input type="text" name="nama" maxlength="45" class="form-control" value="{{ old('nama') }}" required>
  </div>
  <div class="mb-3">
    <label class="form-label">Satuan</label>
    <select name="idsatuan" class="form-select" required>
      <option value="">-- pilih satuan --</option>
      @foreach($satuan as $s)
        <option value="{{ $s->idsatuan }}" @selected(old('idsatuan') == $s->idsatuan)>{{ $s->nama_satuan }}</option>
      @endforeach
    </select>
  </div>
  <div class="mb-3">
    <label class="form-label">Vendor</label>
    <select name="idvendor" class="form-select" required>
      <option value="">-- pilih vendor --</option>
      @foreach($vendor as $v)
        <option value="{{ $v->idvendor }}" @selected(old('idvendor') == $v->idvendor)>{{ $v->nama_vendor }}</option>
      @endforeach
    </select>
  </div>
  <div class="mb-3">
    <label class="form-label">Harga</label>
    <input type="number" name="harga" min="0" class="form-control" value="{{ old('harga', 0) }}" required>
  </div>
  <div class="mb-3">
    <label class="form-label">Status</label>
    <select name="status" class="form-select" required>
      <option value="1" @selected(old('status', '1') == '1')>Aktif</option>
      <option value="0" @selected(old('status') == '0')>Nonaktif</option>
    </select>
  </div>
  <button class="btn btn-primary">Simpan</button>
  <a href="{{ route('barang.index') }}" class="btn btn-secondary">Batal</a>
</form>
@endsection
