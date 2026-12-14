import 'package:fjghrd/controllers/home_control.dart';
import 'package:fjghrd/utils/af_widget.dart';
import 'package:fjghrd/views/beranda_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChangelogView extends StatefulWidget {
  const ChangelogView({super.key});

  static const String appVersion = 'v2.3.0';

  @override
  State<ChangelogView> createState() => _ChangelogViewState();
}

class _ChangelogViewState extends State<ChangelogView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AFwidget.pageHeader(
          onBack: () {
            final hc = Get.find<HomeControl>();
            hc.tabId = 0;
            hc.kontener = BerandaView();
            hc.update();
          },
          title: 'CHANGELOG',
          icon: Icons.history_outlined,
        ),
        Expanded(
          child: Scrollbar(
            controller: _scrollController,
            thumbVisibility: true,
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildVersion(
                    version: 'v2.3.0',
                    date: '14 Des 2026',
                    emoji: '✨',
                    subtitle: 'Optimasi Performa Menyeluruh, Keamanan RBAC, Caching & Jadwal Cuti Per Divisi',
                    items: [
                      'Report Jadwal Cuti Per Divisi (Excel & PDF): Penambahan opsi unduh Laporan Jadwal Cuti khusus divisi (seperti ENGINEERING DEPT) pada menu Laporan Excel & PDF.',
                      'Keamanan Autentikasi & RBAC: Penghapusan penyimpanan password plaintext di perangkat, pembaruan refresh token JWT otomatis dengan antrean 401 pada Dio, serta pembatasan akses role Admin untuk data dan laporan sensitif (Payroll, Upah, Uang PHK, Slip Gaji, PPh 21, dan hapus massal).',
                      'Optimasi Backend, Caching & Indexing: Penambahan composite index database, caching master data & dashboard lintas-request (MasterCache) dengan invalidasi otomatis, endpoint agregat bootstrap master data, eliminasi N+1 query karyawan, bulk insert & transaksi DB pada Payroll/PHK, serta penguatan validasi whitelist dan mass-assignment.',
                      'Optimasi Flutter & Virtualisasi UI: Pemuatan daftar karyawan bertahap (chunked pagination), pemuatan 9 master data dalam 1 request bootstrap, virtualisasi daftar Cuti Masal dengan ListView.builder & debounce pencarian, penghapusan rebuild berlebih di build(), serta pembersihan controller/worker GetX untuk mencegah memory leak.',
                      'Async Queue Export & Streaming Download: Dukungan eksekusi antrean latar belakang untuk laporan PDF berat beserta fallback otomatis ke endpoint reguler, streaming download hemat memori, serta optimasi pembuatan PDF slip gaji dan kalkulasi PPh 21.',
                      'Penyempurnaan Form Cuti & Jatah Cuti: Penambahan warna latar belakang pada Form Cuti (FJG & CIC) serta perbaikan format tampilan total cuti pada Form Jatah Cuti Tahunan.',
                    ],
                  ),
                  _buildVersion(
                    version: 'v2.2.11',
                    date: '01 Des 2026',
                    emoji: '🔧',
                    subtitle: 'Ijin Setengah Hari (0.5) & Multi Tanggal Masuk Kembali pada Form Ijin',
                    items: [
                      'Dukungan Ijin Setengah Hari (0.5 Hari) pada Form Ijin (FJG & CIC): Penambahan checkbox Setengah Hari dan Full Hari pada inputan Ijin Yang Akan Diambil (input angka otomatis nonaktif dan kosong saat Full Hari tidak dicentang, serta default 1 saat dicentang).',
                      'Multi Tanggal Masuk Kembali untuk Kategori Ijin: Form Ijin (FJG & CIC) kini mendukung pemilihan lebih dari 1 tanggal masuk kembali seperti pada Form Cuti.',
                      'Perhitungan Kuota, Carry-Over & Seluruh Report Cuti (Excel/PDF): Jatah cuti tahunan, sisa tahun lalu, dan seluruh laporan cuti (List Cuti, List Cuti Perkaryawan termasuk Rincian Tanggal Cuti, Jadwal Cuti, serta Form Cuti/Ijin) kini mendukung nilai desimal 0.5 dengan porsi 0.5 ditempatkan pada tanggal pertama.',
                    ],
                  ),
                  _buildVersion(
                    version: 'v2.2.10',
                    date: '30 Nov 2026',
                    emoji: '🔧',
                    subtitle: 'Report Data Kontak Keluarga & Pembaruan Kolom NO.TLP KELUARGA',
                    items: [
                      'Report Baru Data Kontak Keluarga (Excel & PDF): Penambahan menu "Data Kontak Keluarga" setelah "NIK & TLP Karyawan" dengan tampilan 4 kolom (NO, N A M A, NO.TLP KELUARGA, dan KETERANGAN), tanpa baris area dan legend status namun tetap mempertahankan pewarnaan baris sesuai status karyawan serta lebar kolom KETERANGAN yang diperbesar 2x.',
                      'Pembaruan Kolom NO.TLP KELUARGA pada Report Data General Karyawan (Excel & PDF): Menampilkan nomor telepon dari data keluarga karyawan terlebih dahulu (diikuti kata pertama nama dan label hubungan sesuai aplikasi) sebelum daftar kontak keluarga, serta mencegah duplikasi nomor telepon yang sama dalam satu karyawan.',
                    ],
                  ),
                  _buildVersion(
                    version: 'v2.2.9',
                    date: '27 Nov 2026',
                    emoji: '🔧',
                    subtitle: 'Pengaturan Dinamis Cuti Masal, Indikator Loading Grid & Payroll, serta Tombol Close Modal',
                    items: [
                      'Pengaturan Dinamis Cuti Masal (FJG & CIC Terpisah): Penambahan ikon pengaturan di pojok kanan header halaman Cuti dan CIC Cuti untuk mengatur apakah cuti masal mengurangi jatah cuti tahunan atau tidak (tersimpan di tabel pengaturans secara terpisah untuk Reguler/FJG dan CIC).',
                      'Penyesuaian Form Cuti Masal & Seluruh Report Cuti: Saat pengaturan tidak memotong jatah aktif, kolom Kuota Info serta Alokasi & Sisa pada Form Cuti Masal dan form Tambah Karyawan disembunyikan, seluruh tanggal cuti masal otomatis masuk ke kategori CUTI_MASAL tanpa masuk ke Unpaid, dan seluruh perhitungan kuota, carry-over, serta report Excel/PDF cuti menyesuaikan secara otomatis.',
                      'Indikator Loading Grid & Halaman Payroll: Penambahan dukungan isLoading pada AFPlutoGrid (termasuk sinkronisasi di onLoaded agar indikator loading bawaan PlutoGrid langsung tampil saat grid pertama kali dibuka) untuk 30+ tampilan grid, serta indikator loading pada halaman Payroll dan Payroll & Cuti Karyawan.',
                      'Tombol Close (X) di Header Modal Form: Penambahan tombol X di pojok kanan header modal (AFwidget.formHeader) pada seluruh form modal yang memiliki tombol Batal.',
                      'Optimasi & Perbaikan Modul Cuti: Penghapusan kolom redundan total_cuti dari tabel jatah_cuti_tahunans & cic_jatah_cuti_tahunans, optimasi query hitung sisa cuti tahun lalu menjadi 1 query join, perbaikan reaktivitas filter tahun pada halaman Jatah Cuti Tahunan, serta perapihan pemanggilan Get.find<> pada modul Cuti.',
                    ],
                  ),
                  _buildVersion(
                    version: 'v2.2.8',
                    date: '25 Nov 2026',
                    emoji: '🔧',
                    subtitle: 'Halaman Form PHK, Riwayat PHK, Payroll PHK Mandiri & Pembaruan Laporan Payroll Karyawan',
                    items: [
                      'Transformasi Halaman Form PHK & Riwayat PHK: Pemindahan Form PHK Karyawan menjadi halaman penuh (tanpa card pembungkus utama), penambahan tombol ikon Riwayat PHK di header halaman (tampil jika karyawan memiliki riwayat PHK, termasuk karyawan aktif yang pernah di-PHK), serta modal Form History PHK lengkap dengan aksi Cetak, Edit, dan Hapus (tanpa mengubah status aktif karyawan saat mengedit riwayat).',
                      'Cetak Slip PHK Berdasarkan Riwayat: Dukungan cetak Slip PHK (Excel & PDF) berdasarkan ID PHK spesifik baik dari modal daftar riwayat maupun modal edit riwayat PHK.',
                      'Add & Edit Payroll PHK di Halaman Payroll & Cuti: Penambahan tombol "Add Payroll" khusus mantan karyawan pada halaman Payroll & Cuti serta tombol Edit pada kartu payroll PHK untuk mengelola data payroll_phks secara mandiri lengkap dengan Periode Payroll dan Periode Gaji.',
                      'Desain Baru Kartu Payroll: Penyembunyian baris item bernilai 0, pembaruan label dan skema warna per bagian (Kalkulasi PHK hijau, Penghasilan biru, Potongan merah, Benefit Lainnya kuning), tampilan ringkasan total berbentuk card berwarna memudar, serta penyesuaian header halaman agar responsif dengan elipsis.',
                      'Pembaruan Report Payroll Karyawan (Excel & PDF): Penyisipan otomatis kolom KALKULASI PHK sebelum Total Diterima apabila memiliki nilai (berlaku untuk ex-karyawan maupun karyawan aktif dengan riwayat PHK), penambahan opsi checklist "Cantumkan Benefit Lainnya" (default tidak terceklis) untuk menampilkan kolom Benefit Lainnya & PPh 21, serta pembaruan tata letak judul dan informasi karyawan (Nama, Jabatan, Tanggal Gabung / Masa Kerja).',
                    ],
                  ),
                  _buildVersion(
                    version: 'v2.2.7',
                    date: '17 Nov 2026',
                    emoji: '🔧',
                    subtitle: 'Label Training Menjadi Event / Tugas LN, Format Baru & Rata Kiri Laporan',
                    items: [
                      'Penyesuaian Label Modul Training: Pembaruan label modul Training menjadi "TRAINING - MEETING - PAMERAN - TUGAS LN" pada judul header halaman dan kolom laporan Excel & PDF, serta pengubahan menu drawer sidebar menjadi "Training dll".',
                      'Detail & Form Riwayat Karyawan: Perubahan judul section pada detail karyawan menjadi "Riwayat Training - Meeting - Pameran - Tugas LN", header kolom tabel menjadi "Nama Event", serta label input dialog form menjadi "Event" dengan dialog picker bertajuk "Pilih Training - Meeting - Pameran - Tugas LN".',
                      'Format Pemisah Tanggal & Rata Kiri Laporan: Pembaruan format penulisan riwayat event pada seluruh laporan PDF dan Excel menjadi "[Nama Event] : [Tanggal Awal] s/d [Tanggal Akhir]" (menggunakan tanda titik dua) serta penetapan perataan teks seluruhnya rata kiri (left align).',
                    ],
                  ),
                  _buildVersion(
                    version: 'v2.2.6',
                    date: '16 Nov 2026',
                    emoji: '🔧',
                    subtitle: 'Ulang Tahun Bulanan, Periode Training, Optimasi UI Run Payroll & Efisiensi Query',
                    items: [
                      'Card Berulang Tahun Beranda: Pembaruan tampilan kartu Ulang Tahun pada dashboard Beranda untuk menampilkan seluruh karyawan yang berulang tahun dalam bulan berjalan (current month) yang diurutkan rapi berdasarkan tanggal lahir, disertai highlight penanda khusus bagi karyawan yang berulang tahun hari ini.',
                      'Data & Form Training Karyawan: Pemisahan field tanggal pelatihan menjadi Tanggal Awal dan Tanggal Akhir pada form data karyawan, model, dan backend database untuk pencatatan rentang durasi training yang lebih presisi.',
                      'Optimasi Run Payroll & Virtualisasi UI: Refactoring modal pemilihan karyawan dengan memangkas kompleksitas algoritma dari O(A × N) menjadi O(N) single-pass dan migrasi ke ListView.builder virtualized. Menghilangkan frame stutter sehingga pencarian dan checklist karyawan berjalan mulus 60 FPS.',
                      'Pencegahan Memory Leak & Audit Controller: Pembersihan double-initialization pada seluruh modul Cuti & Cuti Masal, perbaikan inline TextEditingController pada method build() form cuti masal, serta penataan lifecycle TextEditingController dan ScrollController terkelola di GetX.',
                      'Efisiensi Query Database (Backend): Eliminasi redundant query relasi PHK pada cetak Slip PHK (PDF & Excel), eliminasi double query pada pencarian riwayat upah dan gaji di PayrollHeader repository, serta pencegahan issue N+1 query pada ekspor biodata dan kalender cuti.',
                      'Standardisasi Grid Komponen: Migrasi 24 komponen PlutoGrid di seluruh modul aplikasi ke AFPlutoGrid untuk menjaga kestabilan state manager dan konsistensi UI.',
                    ],
                  ),
                  _buildVersion(
                    version: 'v2.2.5',
                    date: '04 Nov 2026',
                    emoji: '🔧',
                    subtitle: 'Kartu Cuti Beranda, Multi Email, Peningkatan Data PHK & Laporan',
                    items: [
                      'Dashboard Beranda: Penggantian kartu "Keterangan Status Karyawan" dengan kartu "Karyawan Yang Mengambil Cuti Hari Ini" (menampilkan cuti reguler, khusus, dan cuti masal untuk karyawan umum & CIC), penambahan badge total karyawan pada kartu Cuti & Ulang Tahun, penyediaan indikator loading dan status data kosong, serta perbaikan issue RenderFlex overflow saat ada karyawan berulang tahun.',
                      'Data Karyawan: Dukungan penginputan multi email pada data profil karyawan untuk fleksibilitas penyimpanan kontak email.',
                      'Laporan Excel PHK & Payroll: Penyederhanaan kolom Keterangan pada Excel List PHK (hanya menampilkan keterangan uang PHK) serta penambahan rincian keterangan lain & potongan lain pada kolom Keterangan di Excel Rekap Payroll per Karyawan.',
                      'Kalkulasi & Detail PHK: Penyesuaian kalkulasi Payroll PHK menggunakan upah berjalan (current.upah), opsi integrasi penarikan Uang PHK & Payroll PHK, penambahan field catatan kompensasi, uang pisah, dan masa kerja pada Uang PHK, serta pembersihan field yang sudah tidak digunakan.',
                      'Tampilan Mantan Karyawan: Peningkatan tampilan riwayat payroll mantan karyawan serta optimasi auto-fit kolom dan ekspansi grup baris pada tabel data.',
                    ],
                  ),
                  _buildVersion(
                    version: 'v2.2.4',
                    date: '21 Okt 2026',
                    emoji: '🔧',
                    subtitle: 'Fitur Note Slip Gaji, Peningkatan Payroll & PHK',
                    items: [
                      'Note Slip Gaji: Penambahan dialog dan pengisian Note Slip Gaji dengan filter checklist karyawan pada Run Payroll, tampilan kolom Note di Detail Payroll dan form ubah payroll, serta integrasi catatan dinamis pada slip gaji (Excel & PDF).',
                      'Tampilan Card Payroll: Desain tampilan ringkas (default collapse) dengan tombol expand/collapse, penghilangan border atas baris Total saat tertutup, serta urutan card periode dari Desember ke Januari.',
                      'Master Data Note: Penambahan modul pengelolaan master catatan (CRUD) untuk standarisasi format template catatan.',
                      'Slip & Kompensasi PHK: Fitur unduh slip PHK dalam format PDF & Excel, penambahan kolom Potongan Cicilan & Keterangan Pesangon pada Uang PHK, serta integrasi data PHK dengan Payroll PHK.',
                      'Data Karyawan: Dukungan penginputan multi nomor telepon untuk fleksibilitas nomor kontak karyawan.',
                    ],
                  ),
                  _buildVersion(
                    version: 'v2.2.3',
                    date: '06 Okt 2026',
                    emoji: '🔧',
                    subtitle: 'Peningkatan Fitur Cuti & Perbaikan Tampilan',
                    items: [
                      'Form Cuti: Menambahkan dukungan multi-tanggal (multi-select) untuk kolom Tgl Masuk Kembali.',
                      'Beranda Dashboard: Memperbaiki kendala tampilan (RenderFlex overflow) yang terpotong pada kotak ringkasan status area dengan menambahkan fungsi scroll horizontal.'
                    ],
                  ),
                  _buildVersion(
                    version: 'v2.2.2',
                    date: '29 Sep 2026',
                    emoji: '🔧',
                    subtitle: 'Laporan Tambahan & Penyesuaian Fitur',
                    items: [
                      'Form Ex Karyawan: Menampilkan kembali tombol "Simpan Perubahan" dan menyembunyikan opsi "Status Aktif" agar konsisten dan meminimalisir kesalahan input.',
                      'Laporan List Salary: Perubahan nama laporan sebelumnya menjadi "List Salary & Tunjangan", serta penambahan laporan baru "List Salary (basic)" yang memuat detail hanya sampai pada kolom Gaji Pokok.',
                      'Laporan NIK & TLP Karyawan: Menambahkan kolom informasi Umur (AGE) dan Masa Kerja (YEARS OF SERVICE) pada hasil unduhan Excel dan PDF.',
                      'Laporan List Payroll: Penyesuaian kalkulasi status perbandingan komparasi (Naik/Turun/Tetap) pada Overtime Fratekindo dan Overtime Customer, serta perubahan kondisi kemunculan pesan "Tercover On Call Customer".',
                      'Laporan Data Pendidikan Karyawan: Penambahan menu baru di halaman Laporan khusus untuk mengunduh rincian profil singkat & riwayat pendidikan terakhir karyawan (versi Excel & PDF).',
                      'Laporan Biodata Karyawan: Penambahan fitur unduh biodata lengkap karyawan pada menu Karyawan (tersedia dalam format Excel & PDF yang telah disesuaikan gaya dokumennya).',
                      'Laporan Biodata Karyawan: Penambahan fitur unduh biodata lengkap karyawan pada menu Karyawan (tersedia dalam format Excel & PDF).',
                    ],
                  ),
                  _buildVersion(
                    version: 'v2.2.1',
                    date: '18 Sep 2026',
                    emoji: '🔧',
                    subtitle: 'Stabilisasi Desktop & Perbaikan Fungsional',
                    items: [
                      'Optimalisasi Desktop (Windows/macOS): Memperbaiki kendala layar putih (blank) dan form tidak responsif saat aplikasi pertama kali dibuka (mengatasi race condition pada inisiasi window).',
                      'Export Excel Skala Besar: Peningkatan batas waktu (timeout) penerimaan data menjadi 120 detik untuk memastikan unduhan Laporan Jadwal Cuti karyawan yang memakan waktu lama tidak lagi terputus di tengah jalan.',
                      'Fleksibilitas Input Kehadiran: Penyesuaian sistem validasi pada form Penghasilan; kini memungkinkan pengisian Jumlah IDR senilai 0 khusus untuk tipe penghasilan "Kehadiran".',
                      'Format Kolom Periode: Penyederhanaan tampilan kolom "Periode" pada seluruh tabel data grid (Penghasilan, Potongan, Lembur, dll) menggunakan format singkatan kapital (contoh: JAN \'26) agar lebih ringkas dan rapi.',
                    ],
                  ),
                  _buildVersion(
                    version: 'v2.2.0',
                    date: '17 Sep 2026',
                    emoji: '✨',
                    subtitle: 'Pembaruan Identitas & Penyesuaian UI',
                    items: [
                      'Ikon Aplikasi: Pembaruan ikon launcher aplikasi untuk berbagai platform (Web, Windows, dan macOS).',
                      'Logo & Header: Integrasi logo FRATEKINDO (versi putih) pada header halaman Beranda, Laporan, dan Sidebar untuk identitas yang lebih kuat.',
                      'Sidebar Footer Redesign: Tata letak baru pada bagian bawah sidebar dengan tombol Keluar (Logout) yang tersambung penuh dengan tepi layar.',
                      'Tampilan Versi: Penyesuaian label penunjuk versi aplikasi menjadi format teks minimalis di pojok kiri bawah.',
                      'Perbaikan Bug: Resolusi kendala navigasi kembali (back button) dan fungsi scroll controller pada halaman Changelog.',
                    ],
                  ),
                  _buildVersion(
                    version: 'v2.1.0',
                    date: '16 Sep 2026',
                    emoji: '✨',
                    subtitle: 'Fitur Baru & Peningkatan UI',
                    items: [
                      'Role-Based Access Control: Pembatasan fitur UI dan akses laporan berdasarkan role (Admin vs User).',
                      'Unduhan Laporan (PDF & Excel): Integrasi download PDF dan Excel untuk Rekap Payroll, Slip Gaji, Daftar Cuti, hingga Cuti Khusus CIC.',
                      'Akurasi Cuti: Dukungan nilai desimal pada pengisian lama hari cuti untuk akomodasi half-day.',
                      'Master Data: Penambahan ceklis "Cuti Bersama" pada manajemen Hari Libur.',
                      'Tabel Karyawan: Penambahan kolom Usia (Thn) pada tabel Karyawan Aktif dan Calon Karyawan.',
                      'Status Warna Identitas: Header halaman detail profil berubah warna otomatis — Putih (Aktif), Hijau Muda (Calon), Merah Muda (Ex Karyawan).',
                      'Run Payroll Pintar: Filter pencarian karyawan, Check/Uncheck All, dan info Terpilih / Periode / Cut-Off di header eksekusi.',
                      'Sinkronisasi Ikon: Ikon tombol header, sub-payroll, dan seluruh menu sidebar kini diseragamkan dan konsisten.',
                      'Tabel Auto-Fit: Kolom Nama pada seluruh halaman master data (Jabatan, Divisi, Area, Hari Libur, Jenis Cuti Khusus, dll) kini otomatis menyesuaikan lebarnya.',
                      'UI & Layout Revamp: Penyegaran Bottom Navigation Bar, lebar & ikon Sidebar Drawer, serta berbagai penyesuaian padding dan spacing.',
                    ],
                  ),
                  _buildVersion(
                    version: 'v2.0.0',
                    date: '04 Sep 2026',
                    emoji: '🚀',
                    subtitle: 'Optimasi & Arsitektur (Major Update)',
                    items: [
                      'Separation of Concerns (SoC): Refactoring besar-besaran pada struktur sistem (Karyawan, Payroll, Cuti) menjadi arsitektur "Best Practice" yang lebih bersih dan aman.',
                      'Performa Rendering: Peningkatan manajemen state (GetBuilder) dengan ID spesifik untuk menghindari re-rendering yang tidak perlu.',
                      'Sistem Validasi Universal: Pembuatan kelas ValidationException untuk menstandardisasi peringatan kesalahan pengisian data di seluruh modul.',
                      'Cut-Off Payroll Dinamis: Pengaturan batas (cut-off) periode payroll secara individual per-karyawan.',
                    ],
                  ),
                  _buildVersion(
                    version: 'v1.6.0',
                    date: '01 Sep 2026',
                    emoji: '✨',
                    subtitle: 'Modul Cuti Lanjutan & Training',
                    items: [
                      'CIC Cuti: Rilis penuh modul manajemen Cuti Khusus CIC beserta form dan validasinya.',
                      'Modul Training: Penambahan fitur pencatatan dan manajemen Pelatihan (Training) Karyawan beserta riwayatnya.',
                      'Manajemen Karyawan Cerdas: Perbaikan fitur muat data antar daftar Karyawan Aktif, Calon, dan Ex Karyawan.',
                    ],
                  ),
                  _buildVersion(
                    version: 'v1.5.0',
                    date: '28 Ags 2026',
                    emoji: '✨',
                    subtitle: 'Modul Cuti & Cuti Masal',
                    items: [
                      'Manajemen Cuti Terpadu: Peluncuran modul Cuti, Ijin, Cuti Masal, Form Pengajuan, dan Riwayat Cuti.',
                      'Logika Jatah Cuti: Implementasi aturan "Memiliki Jatah", "Pindah ke Minus", dan "Boleh Minus" pada saldo cuti.',
                      'Cetak Laporan Cuti: Penambahan fitur ekspor riwayat cuti ke Excel.',
                      'Tabel Cuti: Penambahan pelacakan detil durasi cuti terpakai dan hari kalender.',
                      'UI Theme Baru: Perubahan tema background dan komponen UI visual yang lebih modern.',
                    ],
                  ),
                  _buildVersion(
                    version: 'v1.4.2',
                    date: '04 Jun 2025',
                    emoji: '🔧',
                    subtitle: 'Penyempurnaan PHK & Demografi',
                    items: [
                      'Uang PHK Tambahan: Modul Uang PHK mendukung kolom keterangan tambahan',
                      'Pembatalan PHK: Fitur membatalkan (Batal/Delete) status PHK karyawan untuk mengembalikannya menjadi aktif.',
                      'Keluarga & Demografi: Penambahan formulir pencatatan anggota keluarga dan data demografi karyawan secara detail.',
                    ],
                  ),
                  _buildVersion(
                    version: 'v1.4.1',
                    date: '11 Feb 2025',
                    emoji: '🔧',
                    subtitle: 'Penyempurnaan Modul Gaji',
                    items: [
                      'Update Form Penghasilan & Potongan: Perbaikan tampilan dan logika input Gaji Pokok.',
                      'Pemuatan Data Otomatis: Inisialisasi pemuatan data karyawan secara otomatis saat modul dibuka.',
                    ],
                  ),
                  _buildVersion(
                    version: 'v1.4.0',
                    date: '17 Sep 2024',
                    emoji: '✨',
                    subtitle: 'Dasbor & Profil Karyawan Lengkap',
                    items: [
                      'Beranda Summary Dashboard: Penambahan modul dasbor utama yang menampilkan rangkuman demografi, status kerja, area, dan kehadiran karyawan.',
                      'Calon Karyawan: Rilis modul khusus (pipeline) untuk mencatat data Calon Karyawan terpisah dari karyawan aktif.',
                      'Medical & Kompensasi Hadir: Penyempurnaan modul Medical dan penambahan hitungan potongan kompensasi kehadiran (jam).',
                    ],
                  ),
                  _buildVersion(
                    version: 'v1.3.0',
                    date: '22 Jul 2024',
                    emoji: '✨',
                    subtitle: 'Laporan, Penghasilan & Potongan Dinamis',
                    items: [
                      'Komponen Gaji Dinamis: Peluncuran modul khusus Penghasilan Tambahan dan Potongan Tambahan.',
                      'Alert Warning: Penambahan dialog peringatan untuk kesalahan pengisian data di berbagai modul.',
                    ],
                  ),
                  _buildVersion(
                    version: 'v1.2.0',
                    date: '24 Jun 2024',
                    emoji: '✨',
                    subtitle: 'Pajak PPh21 & Tarif Efektif',
                    items: [
                      'Modul Pajak PPh21: Peluncuran mesin kalkulasi PPh21 otomatis terintegrasi langsung dengan Payroll.',
                      'Master PTKP: Penambahan master data Penghasilan Tidak Kena Pajak (PTKP).',
                      'Tarif Efektif (TER): Penambahan modul Tarif Efektif Rata-Rata sesuai kebijakan perpajakan terbaru.',
                      'Excel Rekap Pajak: Ekspor khusus daftar Rekap PPh21 per karyawan.',
                      'NPWP Karyawan: Penambahan field NPWP pada data profil karyawan.',
                    ],
                  ),
                  _buildVersion(
                    version: 'v1.1.0',
                    date: '30 Mei 2024',
                    emoji: '✨',
                    subtitle: 'Medical, Overtime & Run Payroll',
                    items: [
                      'Modul Lembur (Overtime): Penambahan fitur input lembur karyawan.',
                      'Modul Medical: Penambahan fitur klaim dan reimbursement kesehatan.',
                      'Modul On-Call / Customer: Implementasi perhitungan uang On-Call.',
                      'Run Payroll: Peluncuran modul utama "Run Payroll" untuk kalkulasi gaji dan pengiriman data ke backend.',
                      'Modul Report Awal: Rilis halaman laporan pertama untuk Rekap Payroll.',
                      'Excel Slip Gaji: Ekspor Slip Gaji karyawan ke format Excel.',
                    ],
                  ),
                  _buildVersion(
                    version: 'v1.0.0',
                    date: '03 Mei 2024',
                    emoji: '🚀',
                    subtitle: 'Rilis Awal (Initial Release)',
                    items: [
                      'Arsitektur Dasar: Fondasi awal pengembangan sistem HRD FRATEKINDO.',
                      'Master Data Utama: Manajemen Jabatan, Divisi, Area, Hari Libur, Agama, dan Pendidikan.',
                      'Data Karyawan Induk: Pencatatan biodata dasar, NIK, alamat, NPWP, status karyawan (PKWT/PKWTT), Jenis Kelamin, dan Timeline Masa Kerja.',
                      'Master Upah & Hari Libur: Setup awal komponen Upah (Gaji Pokok) dan kalender Hari Libur.',
                      'PHK Dasar: Modul Pemutusan Hubungan Kerja (PHK) awal.',
                    ],
                    isLast: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVersion({
    required String version,
    required String date,
    required String emoji,
    required String subtitle,
    required List<String> items,
    bool isLast = false,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline line + dot
          Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF334155),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(emoji, style: const TextStyle(fontSize: 16)),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: const Color(0xFFCBD5E1),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        version,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        date,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF334155),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...items.map((item) {
                    final parts = item.split(':');
                    if (parts.length >= 2) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('• ', style: TextStyle(color: Color(0xFF334155), fontWeight: FontWeight.bold)),
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  style: const TextStyle(color: Colors.black87),
                                  children: [
                                    TextSpan(
                                      text: '${parts[0]}: ',
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    TextSpan(text: parts.sublist(1).join(':').trim()),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('• ', style: TextStyle(color: Color(0xFF334155), fontWeight: FontWeight.bold)),
                          Expanded(child: Text(item, style: const TextStyle(color: Colors.black87))),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
