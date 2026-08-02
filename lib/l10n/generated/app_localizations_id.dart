// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppL10nId extends AppL10n {
  AppL10nId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'DropChat';

  @override
  String get navMessages => 'Pesan';

  @override
  String get navNumbers => 'Nomor';

  @override
  String get commonCancel => 'Batal';

  @override
  String get commonDelete => 'Hapus';

  @override
  String get commonSave => 'Simpan';

  @override
  String get commonDone => 'Selesai';

  @override
  String get commonClose => 'Tutup';

  @override
  String get commonRetry => 'Coba lagi';

  @override
  String get commonSelect => 'Pilih';

  @override
  String get commonSettings => 'Pengaturan';

  @override
  String get commonOpenSettings => 'Buka pengaturan';

  @override
  String get commonNever => 'Belum pernah';

  @override
  String get commonUnknown => 'Tidak diketahui';

  @override
  String get msgTitle => 'Pesan';

  @override
  String msgCountSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tersimpan',
      zero: 'Belum ada pesan',
    );
    return '$_temp0';
  }

  @override
  String get msgEmptyHint => 'Belum ada pesan — ketuk untuk membuat baru';

  @override
  String get msgNewFab => 'Pesan baru';

  @override
  String get msgResend => 'Kirim ulang';

  @override
  String get msgEdit => 'Ubah';

  @override
  String get msgDelete => 'Hapus';

  @override
  String get msgNeverSent => 'Belum dikirim';

  @override
  String msgSentTo(String name) {
    return 'Dikirim ke $name';
  }

  @override
  String msgSelectedCount(int count) {
    return '$count dipilih';
  }

  @override
  String msgDeleteConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hapus $count pesan?',
      one: 'Hapus pesan ini?',
    );
    return '$_temp0';
  }

  @override
  String msgDeleteConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count pesan ini beserta riwayat pengirimannya akan dihapus permanen.',
      one: 'Pesan ini beserta riwayat pengirimannya akan dihapus permanen.',
    );
    return '$_temp0';
  }

  @override
  String msgDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pesan dihapus',
      one: 'Pesan dihapus',
    );
    return '$_temp0';
  }

  @override
  String get editorTitleNew => 'Pesan baru';

  @override
  String get editorTitleEdit => 'Ubah pesan';

  @override
  String get editorLabelHint => 'Label';

  @override
  String editorDefaultLabel(String date) {
    return 'Pesan $date';
  }

  @override
  String get editorBodyHint => 'Tulis pesan Anda…';

  @override
  String get editorPreview => 'Pratinjau';

  @override
  String get editorPreviewEmpty => 'Pesan Anda akan tampil di sini';

  @override
  String get editorSend => 'Kirim';

  @override
  String get editorSaveOnly => 'Simpan tanpa mengirim';

  @override
  String get editorSaved => 'Pesan disimpan';

  @override
  String get editorSelectFormatHint =>
      'Pilih teks untuk melihat opsi format teks';

  @override
  String get fmtBold => 'Tebal';

  @override
  String get fmtItalic => 'Miring';

  @override
  String get fmtStrike => 'Coret';

  @override
  String get fmtMono => 'Monospasi';

  @override
  String get numTitle => 'Nomor';

  @override
  String numCountSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nomor',
      zero: 'Belum ada nomor',
    );
    return '$_temp0';
  }

  @override
  String get numEmptyHint => 'Nomor yang Anda kirimi akan tampil di sini';

  @override
  String get numFieldLabel => 'Nomor telepon';

  @override
  String get numFieldHint => '812 3456 7890';

  @override
  String get numCountryCode => 'Kode';

  @override
  String get numLabelDialogTitle => 'Atur Label';

  @override
  String get numLabelDialogHint => 'mis. Ibu, Kantor, Pemilik kos';

  @override
  String get numLabelCleared => 'Label dihapus';

  @override
  String get numUnlabelled => 'Tanpa label';

  @override
  String numSendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dikirim $count kali',
      one: 'Dikirim sekali',
      zero: 'Belum pernah dikirim',
    );
    return '$_temp0';
  }

  @override
  String numLastSent(String date) {
    return 'Terakhir dikirim $date';
  }

  @override
  String get numDeleteConfirmTitle => 'Hapus nomor ini?';

  @override
  String get numDeleteConfirmBody =>
      'Nomor beserta riwayat pengirimannya akan dihapus. Pesan tersimpan Anda tetap aman.';

  @override
  String get numDeleted => 'Nomor dihapus';

  @override
  String get numDetailHistory => 'Riwayat pengiriman';

  @override
  String get numDetailEmpty => 'Belum ada yang dikirim ke nomor ini';

  @override
  String get numDetailEdited => 'Pesan telah diubah setelah dikirim';

  @override
  String get numDetailFailed => 'Gagal dibuka';

  @override
  String get numNewMessage => 'Pesan baru ke nomor ini';

  @override
  String get sendInvalidNumber => 'Masukkan nomor telepon yang valid';

  @override
  String get sendEmptyBody => 'Tulis pesan terlebih dahulu';

  @override
  String get sendOpenedInWhatsapp => 'Dibuka di WhatsApp';

  @override
  String get sendNoWhatsappTitle => 'Tidak dapat membuka WhatsApp';

  @override
  String get sendNoWhatsappBody =>
      'Sepertinya WhatsApp belum terpasang. Pesan Anda sudah tersimpan, jadi tidak ada yang hilang.';

  @override
  String get sendCopyMessage => 'Salin pesan';

  @override
  String get sendGetWhatsapp => 'Pasang WhatsApp';

  @override
  String get sendCopied => 'Pesan disalin';

  @override
  String get resendTitle => 'Kirim lagi';

  @override
  String resendToLast(String name) {
    return 'Kirim ke $name';
  }

  @override
  String get resendToNew => 'Kirim ke nomor lain';

  @override
  String get settingsTitle => 'Pengaturan';

  @override
  String get settingsAppearance => 'Tampilan';

  @override
  String get settingsGeneral => 'Umum';

  @override
  String get settingsPrivacy => 'Privasi';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsLanguage => 'Bahasa';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get themeSystemSubtitle => 'Ikuti pengaturan sistem';

  @override
  String get langSystem => 'Bawaan sistem';

  @override
  String get langEn => 'English';

  @override
  String get langId => 'Bahasa Indonesia';

  @override
  String get settingsContactsSync => 'Sinkronkan label dengan kontak';

  @override
  String get settingsContactsSyncSubtitle =>
      'Beri nama nomor tersimpan dari buku kontak Anda';

  @override
  String get settingsContactsSyncNow => 'Sinkronkan sekarang';

  @override
  String settingsContactsSynced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count label diperbarui',
      zero: 'Tidak ada label yang diperbarui',
    );
    return '$_temp0';
  }

  @override
  String get settingsPrivacyOptions => 'Opsi privasi';

  @override
  String get settingsPrivacyOptionsSubtitle =>
      'Kelola pilihan persetujuan iklan Anda';

  @override
  String get settingsAbout => 'Tentang';

  @override
  String get settingsRateUs => 'Beri Rating';

  @override
  String get settingsRateUsSubtitle => 'Bantu kami dengan rating aplikasi ini';

  @override
  String get settingsFeedback => 'Kirim Masukan';

  @override
  String get settingsFeedbackSubtitle => 'Kirimkan saran dan masukan';

  @override
  String feedbackEmailSubject(String appName) {
    return 'Masukan untuk $appName';
  }

  @override
  String feedbackEmailBody(String appName) {
    return 'Halo,\n\nSaya ingin memberikan beberapa masukan tentang $appName:\n\n';
  }

  @override
  String couldNotOpen(String target) {
    return 'Tidak dapat membuka $target';
  }

  @override
  String get contactsDisclosureTitle => 'Gunakan kontak Anda?';

  @override
  String get contactsDisclosureBody =>
      'DropChat dapat membaca kontak Anda untuk memberi label otomatis pada nomor yang Anda simpan, dan menyimpan nomor baru ke buku kontak Anda.\n\nData kontak hanya digunakan di perangkat ini. Data tersebut tidak pernah diunggah, dibagikan, atau dikirim ke mana pun.';

  @override
  String get contactsDisclosureAllow => 'Lanjutkan';

  @override
  String get contactsDisclosureDeny => 'Nanti saja';

  @override
  String get contactsDeniedTitle => 'Izin kontak diperlukan';

  @override
  String get contactsDeniedBody =>
      'DropChat memerlukan akses kontak untuk memberi label pada nomor. Anda dapat mengizinkannya di pengaturan perangkat.';

  @override
  String get contactsSaveToContacts => 'Simpan ke kontak';

  @override
  String get contactsSavedToContacts => 'Tersimpan ke kontak';

  @override
  String get contactsSaveFailed => 'Tidak dapat menyimpan ke kontak';

  @override
  String contactsLinkedTo(String name) {
    return 'Tertaut ke $name';
  }

  @override
  String get exitTitle => 'Keluar';

  @override
  String get exitBody => 'Apakah Anda yakin ingin keluar?';

  @override
  String get exitConfirm => 'Keluar';

  @override
  String get footerFrom => 'dari';

  @override
  String get adLabel => 'Iklan';
}
