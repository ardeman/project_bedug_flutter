// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get refresh => 'Muat ulang';

  @override
  String get appName => 'Bedug';

  @override
  String get appTagline =>
      'Pengingat salat, seperti bedug di kampung halamanmu.';

  @override
  String get prayerTimes => 'Waktu Salat';

  @override
  String get hijriCalendar => 'Kalender Hijriah';

  @override
  String get calendar => 'Kalender';

  @override
  String get settings => 'Pengaturan';

  @override
  String get hijriAfterMaghrib => 'Setelah Magrib';

  @override
  String get nextPrayer => 'Salat Berikutnya';

  @override
  String get upNext => 'Selanjutnya';

  @override
  String get recommended => 'Rekomendasi';

  @override
  String get prayerCategoryObligatory => 'Salat wajib';

  @override
  String get prayerCategorySunnah => 'Salat sunah';

  @override
  String get prayerCategoryOther => 'Waktu lainnya';

  @override
  String get fajr => 'Subuh';

  @override
  String get sunrise => 'Terbit';

  @override
  String get imsak => 'Imsak';

  @override
  String get dhuha => 'Duha';

  @override
  String get lastThirdOfNight => 'Sepertiga malam terakhir';

  @override
  String get imsakDescription =>
      'Pengingat 10 menit sebelum Subuh. Puasa dimulai saat Subuh.';

  @override
  String get sunriseDescription => 'Akhir waktu Subuh.';

  @override
  String get dhuhaDescription => 'Perkiraan awal: 20 menit setelah terbit.';

  @override
  String get lastThirdOfNightDescription =>
      'Untuk tahajud sebelum Subuh hari ini, dihitung dari Magrib sebelumnya.';

  @override
  String get dhuhr => 'Zuhur';

  @override
  String get jumuah => 'Jumat';

  @override
  String get jumuahDescription =>
      'Waktu Zuhur. Yang tidak salat Jumat tetap salat Zuhur.';

  @override
  String get asr => 'Asar';

  @override
  String get maghrib => 'Magrib';

  @override
  String get isha => 'Isya';

  @override
  String get calculationMethod => 'Metode Hisab';

  @override
  String get calculationMethodDesc => 'Pilih metode perhitungan waktu salat';

  @override
  String get methodKemenag => 'Kementerian Agama RI';

  @override
  String get methodMWL => 'Muslim World League';

  @override
  String get methodISNA => 'ISNA (Amerika Utara)';

  @override
  String get methodEgyptian => 'Otoritas Mesir';

  @override
  String get methodUmmAlQura => 'Umm Al-Qura (Arab Saudi)';

  @override
  String get methodKarachi => 'Universitas Karachi';

  @override
  String get methodKuwait => 'Kuwait';

  @override
  String get methodQatar => 'Qatar';

  @override
  String get methodSingapore => 'Singapura';

  @override
  String get methodTurkey => 'Turki';

  @override
  String get madhab => 'Mazhab';

  @override
  String get madhabShafi => 'Syafi\'i';

  @override
  String get madhabHanafi => 'Hanafi';

  @override
  String get madhabMaliki => 'Maliki';

  @override
  String get madhabHanbali => 'Hanbali';

  @override
  String get hijriAdjustment => 'Tanggal Hijriah';

  @override
  String get hijriAdjustmentSubtitle =>
      'Geser agar sesuai pengumuman setempat, seperti sidang isbat';

  @override
  String get hijriAdjustmentNone => 'Sesuai perhitungan';

  @override
  String hijriAdjustmentLater(num count) {
    return '+$count hari';
  }

  @override
  String hijriAdjustmentEarlier(num count) {
    return '−$count hari';
  }

  @override
  String get prayerAdjustment => 'Penyesuaian waktu salat';

  @override
  String get prayerAdjustmentSubtitle =>
      'Geser tiap waktu beberapa menit agar sesuai jadwal setempat';

  @override
  String get prayerAdjustmentNone => 'Sesuai perhitungan';

  @override
  String prayerAdjustmentLater(num count) {
    return '+$count menit';
  }

  @override
  String prayerAdjustmentEarlier(num count) {
    return '−$count menit';
  }

  @override
  String get prayerAdjustmentDecrease => 'Satu menit lebih awal';

  @override
  String get prayerAdjustmentIncrease => 'Satu menit lebih lambat';

  @override
  String get prayerAdjustmentReset => 'Atur ulang penyesuaian';

  @override
  String get hijriSource => 'Kalender Hijriah';

  @override
  String get hijriSourceUmmAlQura => 'Ummul Qura';

  @override
  String get hijriSourceMabims => 'MABIMS';

  @override
  String get hijriSourceKhgt => 'KHGT';

  @override
  String get hijriSourceDiyanet => 'Diyanet';

  @override
  String get hijriSourceUmmAlQuraSubtitle => 'Kalender resmi Arab Saudi';

  @override
  String get hijriSourceMabimsSubtitle =>
      'Dihitung dengan kriteria MABIMS Kementerian Agama RI, juga dipakai di Malaysia, Brunei, dan Singapura';

  @override
  String get hijriSourceKhgtSubtitle =>
      'Kalender Hijriah global Muhammadiyah (kriteria Turkey 2016)';

  @override
  String get hijriSourceDiyanetSubtitle =>
      'Kalender Hijriah terpadu Türkiye (kriteria Turkey 2016)';

  @override
  String get notifications => 'Notifikasi';

  @override
  String get allNotifications => 'Semua notifikasi';

  @override
  String get notificationTimes => 'Waktu';

  @override
  String get notificationSystemSection => 'Sistem';

  @override
  String get allPrayers => 'Semua Salat';

  @override
  String get theme => 'Tampilan';

  @override
  String get themeSystem => 'Ikuti Sistem';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get language => 'Bahasa';

  @override
  String get widgetStyle => 'Gaya Widget';

  @override
  String get widgetCompact => 'Ringkas';

  @override
  String get about => 'Tentang Aplikasi';

  @override
  String version(Object version) {
    return 'Versi $version';
  }

  @override
  String get checkForUpdates => 'Periksa pembaruan';

  @override
  String get checkForUpdatesSubtitle => 'Ketuk untuk memeriksa versi terbaru';

  @override
  String get checkingForUpdates => 'Memeriksa pembaruan…';

  @override
  String updateAvailable(Object version) {
    return 'Versi $version tersedia. Ketuk untuk memperbarui.';
  }

  @override
  String get upToDate => 'Anda menggunakan versi terbaru.';

  @override
  String get updateCheckFailed =>
      'Pembaruan tidak dapat diperiksa. Ketuk untuk mencoba lagi.';

  @override
  String get checkUpdatesOnLaunch => 'Periksa saat dibuka';

  @override
  String get checkUpdatesOnLaunchSubtitle =>
      'Cari versi baru setiap kali Bedug dibuka';

  @override
  String get updateDialogTitle => 'Pembaruan tersedia';

  @override
  String updateDialogBody(Object version) {
    return 'Bedug $version sudah tersedia. Unduh dan pasang sekarang? Bedug akan dimulai ulang.';
  }

  @override
  String updateDialogBodyStore(Object version) {
    return 'Bedug $version sudah tersedia di App Store.';
  }

  @override
  String get updateLater => 'Nanti';

  @override
  String get updateNow => 'Perbarui';

  @override
  String get updateDownloading => 'Mengunduh pembaruan…';

  @override
  String get updateFailedTitle => 'Gagal memperbarui';

  @override
  String get updateDownloadFailed =>
      'Unduhan gagal. Periksa koneksi lalu coba lagi, atau unduh dari halaman rilis.';

  @override
  String get updateChecksumFailed =>
      'File yang diunduh tidak cocok dengan checksum-nya, jadi tidak dipasang.';

  @override
  String get updateInstallFailed =>
      'Bedug tidak dapat memasang pembaruan di foldernya. Anda dapat mengunduhnya dari halaman rilis.';

  @override
  String get updateNeedsInstallPermission =>
      'Izinkan Bedug memasang aplikasi di pengaturan yang baru terbuka, lalu ketuk Perbarui lagi.';

  @override
  String get openReleasePage => 'Buka halaman rilis';

  @override
  String get locationError => 'Gagal mendapatkan lokasi. Pastikan GPS aktif.';

  @override
  String get locationGuide =>
      'System Settings → Privacy & Security → Location Services → bedug → Allow';

  @override
  String get locationGuideApple =>
      'System Settings → Privacy & Security → Location Services → bedug → Allow';

  @override
  String get locationGuideAndroid =>
      'Setelan → Aplikasi → bedug → Izin → Lokasi → Izinkan';

  @override
  String get locationModeAuto => 'Deteksi lokasi otomatis';

  @override
  String get locationModeAutoDescOn => 'Menggunakan GPS perangkat';

  @override
  String get locationModeAutoDescOff => 'Gunakan kota manual';

  @override
  String get city => 'Kota';

  @override
  String get selectCity => 'Pilih kota';

  @override
  String get locationServiceDisabled =>
      'Layanan lokasi tidak aktif. Aktifkan di System Settings.';

  @override
  String get locationServiceDisabledApple =>
      'Layanan lokasi tidak aktif. Aktifkan di System Settings.';

  @override
  String get locationServiceDisabledAndroid =>
      'Layanan lokasi tidak aktif. Aktifkan Lokasi (GPS) di Setelan Android.';

  @override
  String get locationPermissionDenied => 'Izin lokasi ditolak.';

  @override
  String get locationPermissionDeniedForever =>
      'Izin lokasi ditolak permanen.\nBuka System Settings → Privacy & Security → Location Services → bedug → Allow, lalu coba lagi.';

  @override
  String get locationPermissionDeniedForeverApple =>
      'Izin lokasi ditolak permanen.\nBuka System Settings → Privacy & Security → Location Services → bedug → Allow, lalu coba lagi.';

  @override
  String get locationPermissionDeniedForeverAndroid =>
      'Izin lokasi ditolak permanen.\nBuka Setelan → Aplikasi → bedug → Izin → Lokasi → Izinkan, lalu coba lagi.';

  @override
  String get notificationChannelName => 'Waktu Salat';

  @override
  String get notificationChannelDescription => 'Pengingat waktu salat';

  @override
  String get openAction => 'Buka';

  @override
  String get retry => 'Coba Lagi';

  @override
  String get loading => 'Memuat...';

  @override
  String get today => 'Hari Ini';

  @override
  String get previousMonth => 'Bulan sebelumnya';

  @override
  String get nextMonth => 'Bulan berikutnya';

  @override
  String get hijriToday => 'Tanggal Hijriah Hari Ini';

  @override
  String get gregorianDate => 'Tanggal Masehi';

  @override
  String get sun => 'Min';

  @override
  String get mon => 'Sen';

  @override
  String get tue => 'Sel';

  @override
  String get wed => 'Rab';

  @override
  String get thu => 'Kam';

  @override
  String get fri => 'Jum';

  @override
  String get sat => 'Sab';

  @override
  String get muharram => 'Muharam';

  @override
  String get safar => 'Safar';

  @override
  String get rabiAlAwwal => 'Rabiulawal';

  @override
  String get rabiAlThani => 'Rabiulakhir';

  @override
  String get jumadaAlUla => 'Jumadilawal';

  @override
  String get jumadaAlAkhirah => 'Jumadilakhir';

  @override
  String get rajab => 'Rajab';

  @override
  String get shaban => 'Syakban';

  @override
  String get ramadan => 'Ramadan';

  @override
  String get shawwal => 'Syawal';

  @override
  String get dhuAlQidah => 'Zulkaidah';

  @override
  String get dhuAlHijjah => 'Zulhijah';

  @override
  String get notifSubuh => 'Waktu Subuh telah tiba';

  @override
  String get notifDzuhur => 'Waktu Zuhur telah tiba';

  @override
  String get notifJumuah => 'Waktu salat Jumat telah tiba';

  @override
  String get notifAshar => 'Waktu Asar telah tiba';

  @override
  String get notifMaghrib => 'Waktu Magrib telah tiba';

  @override
  String get notifIsya => 'Waktu Isya telah tiba';

  @override
  String get notifLastThirdOfNight =>
      'Sepertiga malam terakhir telah tiba, waktu untuk tahajud';

  @override
  String notifImsak(int minutes) {
    return 'Imsak: Subuh $minutes menit lagi';
  }

  @override
  String get notifSunrise =>
      'Matahari telah terbit. Waktu Subuh telah berakhir';

  @override
  String get notifDhuha => 'Waktu salat Duha telah tiba';

  @override
  String get worship => 'Ibadah';

  @override
  String get qibla => 'Kiblat';

  @override
  String qiblaBearingEast(String degrees) {
    return '$degrees° dari utara ke timur';
  }

  @override
  String qiblaBearingWest(String bearing, String degrees) {
    return '$bearing° ($degrees° dari utara ke barat)';
  }

  @override
  String qiblaDistance(String km) {
    return '$km km ke Ka\'bah';
  }

  @override
  String get qiblaFaceNorthHint =>
      'Hadapkan bagian atas layar ke utara, lalu ikuti panah.';

  @override
  String get qiblaFindNorthHint =>
      'Cari arah utara dengan kompas di ponsel, aplikasi peta, atau posisi matahari.';

  @override
  String get qiblaRotateHint =>
      'Putar perangkat sampai ikon Ka\'bah tepat di atas.';

  @override
  String get qiblaFacing => 'Anda menghadap kiblat';

  @override
  String get qiblaCalibrate =>
      'Kompas kurang akurat. Gerakkan perangkat membentuk angka 8.';

  @override
  String qiblaSunLeft(String degrees) {
    return 'Kiblat $degrees° di sebelah kiri matahari.';
  }

  @override
  String qiblaSunRight(String degrees) {
    return 'Kiblat $degrees° di sebelah kanan matahari.';
  }

  @override
  String get qiblaSunAhead => 'Kiblat searah dengan matahari.';

  @override
  String get qiblaSunBehind => 'Kiblat tepat membelakangi matahari.';

  @override
  String get qiblaNoLocation =>
      'Lokasi belum tersedia. Atur lokasi di Pengaturan.';

  @override
  String get whatsNew => 'Yang Baru';

  @override
  String get whatsNewSubtitle => 'Versi ini dan pembaruan';

  @override
  String get privacyPolicy => 'Kebijakan privasi';

  @override
  String get privacyPolicySubtitle => 'Cara Bedug menangani datamu';

  @override
  String get backup => 'Cadangan';

  @override
  String get backupSubtitle =>
      'Ekspor atau pulihkan penanda buku dan progres bacaan';

  @override
  String get backupIntro =>
      'Ekspor berkas JSON berisi penanda buku Al-Qur\'an, posisi terakhir dibaca, dan rencana khatam, lalu impor di perangkat lain. Bedug tidak punya akun; berkasnya tetap milik Anda.';

  @override
  String get backupExport => 'Ekspor cadangan';

  @override
  String get backupImport => 'Impor cadangan';

  @override
  String get backupImportConfirmTitle => 'Ganti data ibadah?';

  @override
  String get backupImportConfirm =>
      'Impor mengganti penanda buku, posisi terakhir dibaca, dan rencana khatam di perangkat ini. Ukuran teks dan mode halaman tidak berubah.';

  @override
  String get backupImportAction => 'Ganti';

  @override
  String get backupExportDone => 'Cadangan siap dibagikan.';

  @override
  String get backupImportDone => 'Data ibadah dipulihkan.';

  @override
  String get backupImportFailed => 'Berkas itu bukan cadangan ibadah Bedug.';

  @override
  String get changelogUnreleased => 'Belum dirilis';

  @override
  String get changelogNew => 'Baru';

  @override
  String get changelogImproved => 'Ditingkatkan';

  @override
  String get changelogFixed => 'Diperbaiki';

  @override
  String get changelogLoadError => 'Daftar perubahan tidak dapat dimuat.';

  @override
  String get countryIndonesia => 'Indonesia';

  @override
  String get countryMalaysia => 'Malaysia';

  @override
  String get countrySingapore => 'Singapura';

  @override
  String get countryBrunei => 'Brunei Darussalam';

  @override
  String get countryThailand => 'Thailand';

  @override
  String get countryPhilippines => 'Filipina';

  @override
  String get countrySaudiArabia => 'Arab Saudi';

  @override
  String get countryUnitedArabEmirates => 'Uni Emirat Arab';

  @override
  String get countryQatar => 'Qatar';

  @override
  String get countryKuwait => 'Kuwait';

  @override
  String get countryBahrain => 'Bahrain';

  @override
  String get countryOman => 'Oman';

  @override
  String get countryJordan => 'Yordania';

  @override
  String get countryPalestine => 'Palestina';

  @override
  String get countryEgypt => 'Mesir';

  @override
  String get countryMorocco => 'Maroko';

  @override
  String get countryTurkey => 'Turki';

  @override
  String get countryPakistan => 'Pakistan';

  @override
  String get countryIndia => 'India';

  @override
  String get countryBangladesh => 'Bangladesh';

  @override
  String get countryUnitedKingdom => 'Britania Raya';

  @override
  String get countryFrance => 'Prancis';

  @override
  String get countryGermany => 'Jerman';

  @override
  String get countryNetherlands => 'Belanda';

  @override
  String get countryUnitedStates => 'Amerika Serikat';

  @override
  String get countryCanada => 'Kanada';

  @override
  String get countryAustralia => 'Australia';

  @override
  String get countryJapan => 'Jepang';

  @override
  String get countrySouthKorea => 'Korea Selatan';

  @override
  String get countryNigeria => 'Nigeria';

  @override
  String get countrySouthAfrica => 'Afrika Selatan';

  @override
  String get searchCity => 'Cari kota atau negara';

  @override
  String get noCityFound => 'Kota tidak ditemukan';

  @override
  String get cityAutoDetectHint =>
      'Matikan deteksi otomatis untuk memilih kota';

  @override
  String get sheetHandle => 'Pegangan panel';

  @override
  String get sheetExpand => 'Perluas panel';

  @override
  String get sheetCollapse => 'Ciutkan panel';

  @override
  String get sheetDismiss => 'Tutup panel';

  @override
  String get sheetPreview => 'Pratinjau';

  @override
  String get sheetCollapsed => 'Diciutkan';

  @override
  String get sheetExpanded => 'Diperluas';

  @override
  String get sheetFullScreen => 'Layar penuh';

  @override
  String get notificationPreferences => 'Pengingat';

  @override
  String get notificationsOff => 'Notifikasi nonaktif';

  @override
  String get beforePrayerReminder => 'Pengingat lebih awal';

  @override
  String get reminderOff => 'Nonaktif';

  @override
  String minutesBeforePrayer(int minutes) {
    return '$minutes menit sebelumnya';
  }

  @override
  String get notificationSound => 'Suara';

  @override
  String get systemNotificationSound => 'Suara sistem';

  @override
  String get silentNotificationSound => 'Senyap';

  @override
  String get bedugNotificationSound => 'Bedug';

  @override
  String get sirenNotificationSound => 'Sirene';

  @override
  String get makkahNotificationSound => 'Azan Makkah';

  @override
  String get madinahNotificationSound => 'Azan Madinah';

  @override
  String get playFullAzanAction => 'Putar azan lengkap';

  @override
  String get fullAzanAppleHint =>
      'Di perangkat Apple, notifikasi memutar pembukaan pendek. Buka peringatan atau ketuk Putar azan lengkap untuk rekaman penuh saat Bedug dapat berjalan.';

  @override
  String get fullAzanAndroidHint =>
      'Saat waktu salat, Bedug memutar azan lengkap otomatis, dengan kontrol di layar kunci untuk menghentikannya.';

  @override
  String get phoneNotificationSound => 'Suara ponsel…';

  @override
  String soundPrayerChannel(String sound) {
    return 'Waktu Salat ($sound)';
  }

  @override
  String prayerReminderBody(String prayer, int minutes) {
    return '$prayer dalam $minutes menit';
  }

  @override
  String get silentPrayerChannel => 'Waktu Salat (senyap)';

  @override
  String get notificationDeliveryInfo =>
      'Pengingat dijadwalkan hingga enam hari ke depan dan diperbarui saat aplikasi dibuka. Pengiriman dan suara mengikuti izin serta pengaturan sistem. Mode senyap juga menonaktifkan getaran.';

  @override
  String get notificationPlatformUnavailable =>
      'Notifikasi terjadwal tersedia di Android, iOS, dan macOS. Preferensi Anda tetap tersimpan di perangkat ini.';

  @override
  String get notificationSchedulingError =>
      'Pengingat belum dapat dijadwalkan. Periksa pengaturan notifikasi sistem, lalu coba ubah pengaturan pengingat lagi.';

  @override
  String get notificationSystemSettings => 'Pengaturan notifikasi sistem';

  @override
  String get precisePrayerAlerts => 'Izinkan pengingat tepat waktu';

  @override
  String get precisePrayerAlertsDescription =>
      'Tanpa izin alarm tepat waktu, Android dapat menunda pengingat.';

  @override
  String get widgetRefresh => 'Buka Bedug untuk memperbarui jadwal salat';

  @override
  String get widgetAnalogCountdown => 'Hitung mundur analog';

  @override
  String get widgetAnalogDescription =>
      'Tampilkan penghitung waktu melingkar di samping hitung mundur digital.';

  @override
  String get widgetSchedule => 'Waktu salat berikutnya';

  @override
  String get widgetScheduleDescription =>
      'Tampilkan empat salat setelah salat berikutnya yang ditonjolkan pada widget iPhone sedang dan besar serta widget Android lebar.';

  @override
  String get widgetTransparent => 'Latar transparan';

  @override
  String get widgetTransparentDescription =>
      'Biarkan wallpaper layar utama terlihat di balik widget salat dan Ramadan.';

  @override
  String get widgetAppearanceHelp =>
      'Berlaku untuk widget layar utama iPhone dan Android. Pilih atau ubah ukuran widget di layar utama.';

  @override
  String get widgetPreview => 'Pratinjau';

  @override
  String get widgetPreviewHelp =>
      'Waktu contoh menunjukkan tata letak. Tampilan widget asli mungkin sedikit berbeda. Perubahan disimpan otomatis.';

  @override
  String get widgetSmall => 'Kecil';

  @override
  String get widgetMedium => 'Sedang / lebar';

  @override
  String get widgetLarge => 'Besar';

  @override
  String get widgetAnalogAndDigital => 'Analog + digital';

  @override
  String get widgetDigitalOnly => 'Digital saja';

  @override
  String get widgetPreviewCountdown => '01:30:00';

  @override
  String get infaq => 'Infak';

  @override
  String get infaqSubtitle => 'Dukung pengembangan Bedug';

  @override
  String get infaqThanksSubtitle => 'Terima kasih atas infak Anda';

  @override
  String get infaqIntro =>
      'Bedug gratis. Infak Anda mendukung pengembangan Bedug. Infak tidak disalurkan ke lembaga amal atau pihak lain.';

  @override
  String get infaqSmall => 'Infak kecil';

  @override
  String get infaqMedium => 'Infak sedang';

  @override
  String get infaqLarge => 'Infak besar';

  @override
  String get infaqRestoreNote =>
      'Infak Anda kembali setelah instal ulang atau di perangkat baru: ketuk Pulihkan pembelian.';

  @override
  String get infaqRestore => 'Pulihkan pembelian';

  @override
  String get infaqThanks =>
      'Terima kasih atas infak Anda. Jazakallahu khairan!';

  @override
  String get infaqPending => 'Menunggu pembayaran selesai…';

  @override
  String get infaqUnavailable =>
      'Toko tidak dapat dijangkau. Periksa koneksi lalu coba lagi.';

  @override
  String get infaqFailed => 'Infak tidak berhasil. Silakan coba lagi.';

  @override
  String get infaqRetry => 'Coba lagi';

  @override
  String get infaqTrakteer => 'Trakteer';

  @override
  String get infaqTrakteerMethods => 'QRIS, dompet digital, dan transfer bank';

  @override
  String get infaqKofi => 'Ko-fi';

  @override
  String get infaqKofiMethods => 'PayPal dan kartu';

  @override
  String get infaqDahlunas => 'Dahlunas';

  @override
  String get infaqDahlunasMethods => 'QRIS lewat Midtrans';

  @override
  String get infaqHaveCode => 'Punya kode?';

  @override
  String get infaqCodeHint => 'Tempel kode DL1. Anda';

  @override
  String get infaqCodeSubmit => 'Aktifkan';

  @override
  String get infaqCodePending => 'Mengaktifkan kode…';

  @override
  String get infaqCodeInvalid => 'Kode itu tidak valid untuk Bedug.';

  @override
  String get infaqCodeRejected =>
      'Kode itu tidak bisa diaktifkan. Periksa dan coba lagi.';

  @override
  String get infaqCodeBusy =>
      'Toko sedang sibuk. Simpan kode Anda dan coba lagi nanti.';

  @override
  String infaqCodeMoveLimit(String email) {
    return 'Kode ini terlalu sering dipindah. Hubungi $email.';
  }

  @override
  String get infaqCodeMoved =>
      'Kode ini aktif di perangkat lain. Masukkan lagi di sini untuk memindahkannya kembali.';

  @override
  String infaqCodeMovesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sisa pindah perangkat',
      one: '1 sisa pindah perangkat',
      zero: 'Tidak ada sisa pindah perangkat',
    );
    return '$_temp0';
  }

  @override
  String get infaqCodePrivacy =>
      'Memasukkan kode mengirimkannya bersama ID instalasi acak ke Dahlunas, yang menyimpan hash ID itu agar kode tetap di satu perangkat pada satu waktu.';

  @override
  String get widgetShowCurrent => 'Tampilkan salat saat ini';

  @override
  String get widgetShowCurrentDescription =>
      'Utamakan salat saat ini di iPhone dan iPad; hitung mundur tetap menuju salat berikutnya. Pengaturan masing-masing widget dapat menggantikan pilihan ini.';

  @override
  String get widgetNow => 'Sekarang';

  @override
  String get dzikir => 'Zikir';

  @override
  String get dzikirMorning => 'Pagi';

  @override
  String get dzikirEvening => 'Petang';

  @override
  String get dzikirLoadError => 'Zikir gagal dimuat.';

  @override
  String dzikirSource(String source) {
    return 'Sumber: $source';
  }

  @override
  String dzikirRepeat(int count) {
    return '$count×';
  }

  @override
  String dzikirProgress(int count, int total) {
    return '$count/$total';
  }

  @override
  String get dzikirCounterHint =>
      'Ketuk kartu untuk menghitung, tekan lama untuk mengatur ulang.';

  @override
  String get dzikirCountAction => 'Hitung';

  @override
  String get dzikirResetAction => 'Atur ulang hitungan';

  @override
  String get dzikirCollection => 'Kitab zikir';

  @override
  String get afterPrayerDzikir => 'Zikir setelah salat';

  @override
  String get afterPrayerDzikirSubtitle =>
      'Istigfar, tasbih, Ayat Kursi, dan lainnya';

  @override
  String get duas => 'Doa harian';

  @override
  String get duasSubtitle => 'Bangun tidur, makan, bepergian, dan lainnya';

  @override
  String get duasLoadError => 'Doa gagal dimuat.';

  @override
  String get wuduGuide => 'Panduan wudu';

  @override
  String get wuduGuideSubtitle => 'Tata cara, sumber, dan catatan mazhab';

  @override
  String get salatGuide => 'Panduan salat';

  @override
  String get salatGuideSubtitle =>
      'Tata cara salat fardu, sumber, dan catatan mazhab';

  @override
  String get guideLoadError => 'Panduan gagal dimuat.';

  @override
  String get guideMadhhabHint =>
      'Pilih mazhabmu. Catatan mazhab lain tetap ditampilkan agar saling memahami.';

  @override
  String get guideRulingWajib => 'Wajib';

  @override
  String get guideRulingSunnah => 'Sunnah';

  @override
  String get guideRulingNotDone => 'Tidak dikerjakan';

  @override
  String get guideOtherMadhhabs => 'Catatan mazhab';

  @override
  String get asmaulHusna => 'Asmaul Husna';

  @override
  String get asmaulHusnaSubtitle => '99 nama Allah';

  @override
  String get asmaulHusnaLoadError => 'Asmaul Husna gagal dimuat.';

  @override
  String get recitationPlay => 'Putar bacaan';

  @override
  String get recitationPause => 'Jeda bacaan';

  @override
  String get recitationSlow => 'Perlambat bacaan';

  @override
  String get recitationRepeat => 'Ulangi bacaan';

  @override
  String get quranShowTransliteration => 'Tampilkan cara baca';

  @override
  String get quranHideTransliteration => 'Sembunyikan cara baca';

  @override
  String get recitationAudioCredit =>
      'Audio bacaan: Muhammad Jumah untuk OpenDua, CC BY 4.0. Potongan Al-Qur\'an memakai murattal di pembaca.';

  @override
  String get recitationAsmaAudioCredit =>
      'Pelafalan: Mohammed Sadiq, Wikimedia Commons, CC BY-SA 4.0.';

  @override
  String get debugBuildBanner => 'DEBUG';

  @override
  String get dzikirMorningReminder => 'Zikir pagi';

  @override
  String get dzikirEveningReminder => 'Zikir petang';

  @override
  String dzikirReminderAfter(int minutes, String prayer) {
    return '$minutes menit setelah $prayer';
  }

  @override
  String get notifDzikirMorning => 'Saatnya membaca zikir pagi';

  @override
  String get notifDzikirEvening => 'Saatnya membaca zikir petang';

  @override
  String get quran => 'Al-Qur\'an';

  @override
  String get quranSurahs => 'Surah';

  @override
  String get quranJuz => 'Juz';

  @override
  String get quranBookmarks => 'Penanda';

  @override
  String get quranLoadError => 'Al-Qur\'an gagal dimuat.';

  @override
  String get quranMeccan => 'Makkiyah';

  @override
  String get quranMedinan => 'Madaniyah';

  @override
  String quranAyahCount(int count) {
    return '$count ayat';
  }

  @override
  String quranAyah(int number) {
    return 'Ayat $number';
  }

  @override
  String quranJuzNumber(int number) {
    return 'Juz $number';
  }

  @override
  String get quranContinueReading => 'Lanjutkan membaca';

  @override
  String get quranNoBookmarks =>
      'Belum ada penanda. Ketuk ikon penanda pada ayat untuk menyimpannya.';

  @override
  String get quranAddBookmark => 'Tandai ayat';

  @override
  String get quranRemoveBookmark => 'Hapus penanda';

  @override
  String get quranTextSmaller => 'Perkecil teks';

  @override
  String get quranTextLarger => 'Perbesar teks';

  @override
  String get quranPageView => 'Tampilan halaman';

  @override
  String get quranListView => 'Tampilan daftar';

  @override
  String quranPageNumber(Object number) {
    return 'Halaman $number';
  }

  @override
  String quranNextSurah(String name) {
    return 'Surah berikutnya: $name';
  }

  @override
  String get dailyAyah => 'Ayat hari ini';

  @override
  String get dailyAyahOpen => 'Buka di pembaca Al-Qur\'an';

  @override
  String get dailyAyahWidgetRefresh => 'Buka Bedug untuk memuat ayat hari ini';

  @override
  String quranReference(String surah, int number, int ayah) {
    return 'QS. $surah [$number]: $ayah';
  }

  @override
  String get murattalReciter => 'Qari';

  @override
  String get murattalPlay => 'Putar murattal';

  @override
  String get murattalPause => 'Jeda murattal';

  @override
  String get murattalStorage => 'Unduhan murattal';

  @override
  String get murattalStorageEmpty =>
      'Belum ada murattal yang diunduh. Unduh ayat atau surah dari lembar ayat.';

  @override
  String get murattalDownloadAyah => 'Unduh ayat';

  @override
  String get murattalRemoveAyah => 'Hapus unduhan';

  @override
  String get murattalDownloadSurah => 'Unduh surah ini';

  @override
  String murattalDownloading(int done, int total) {
    return 'Mengunduh $done/$total';
  }

  @override
  String get murattalDeleteDownloads => 'Hapus unduhan';

  @override
  String murattalDeleteDownloadsConfirm(String name) {
    return 'Hapus semua audio terunduh untuk $name?';
  }

  @override
  String get murattalRepeat => 'Ulangi';

  @override
  String get murattalRepeatOff => 'Mati';

  @override
  String get murattalRepeatAyah => 'Ayat';

  @override
  String get murattalRepeatRange => 'Rentang';

  @override
  String get murattalRangeFrom => 'Dari';

  @override
  String get murattalRangeTo => 'Sampai';

  @override
  String get khatamPlanner => 'Target khatam';

  @override
  String get khatamSetupHint =>
      'Pilih dalam berapa hari Anda ingin mengkhatamkan Al-Qur\'an.';

  @override
  String khatamDays(int count) {
    return '$count hari';
  }

  @override
  String khatamFinishBy(String date) {
    return 'Khatam pada $date';
  }

  @override
  String get khatamStart => 'Mulai';

  @override
  String get khatamChange => 'Ubah';

  @override
  String get khatamEnd => 'Akhiri target';

  @override
  String get cancel => 'Batal';

  @override
  String khatamTodayTarget(String surah, int ayah) {
    return 'Hari ini: baca sampai $surah ayat $ayah';
  }

  @override
  String get khatamTodayDone => 'Bacaan hari ini selesai';

  @override
  String khatamPercentRead(int percent) {
    return '$percent% terbaca';
  }

  @override
  String khatamDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sisa $count hari',
      zero: 'Tanggal target sudah lewat',
    );
    return '$_temp0';
  }

  @override
  String get khatamComplete => 'Khatam! Alhamdulillah.';

  @override
  String get khatamNewPlan => 'Target baru';

  @override
  String get khatamMarkRead => 'Tandai terbaca sampai sini';

  @override
  String get hijriEvents => 'Hari besar Islam';

  @override
  String get hijriEventsSubtitle =>
      'Hari raya, hari besar dan ayyamul bidh setahun ke depan';

  @override
  String get hijriEventsLoadError => 'Hari besar Islam gagal dimuat.';

  @override
  String hijriEventsWhen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari lagi',
      one: 'Besok',
      zero: 'Hari ini',
    );
    return '$_temp0';
  }

  @override
  String hijriEventsNote(Object calendar) {
    return 'Tanggal mengikuti perhitungan kalender $calendar, digeser oleh pengaturan tanggal Hijriah, dan bisa berbeda sehari dari pengumuman setempat, seperti sidang isbat.';
  }

  @override
  String get hijriEventReminder => 'Pengingat hari besar';

  @override
  String get hijriEventReminderSubtitle =>
      'Saat Magrib, malam sebelum hari besar dan ayyamul bidh';

  @override
  String get notifHijriEventTomorrow =>
      'Besok. Dalam kalender Hijriah, harinya dimulai malam ini.';

  @override
  String get sunnahFasting => 'Puasa sunah';

  @override
  String get sunnahFastReminder => 'Pengingat puasa';

  @override
  String get sunnahFastReminderSubtitle =>
      'Saat Magrib, malam sebelum ayyamul bidh, Arafah, Tasua, dan Asyura';

  @override
  String get sunnahFastWeekly => 'Senin dan Kamis';

  @override
  String get sunnahFastWeeklySubtitle =>
      'Ingatkan juga setiap malam sebelum hari Senin dan Kamis';

  @override
  String get sunnahFastTomorrow => 'Besok puasa sunah';

  @override
  String notifSunnahFast(String fasts) {
    return '$fasts. Pasang niat malam ini dan rencanakan sahur.';
  }

  @override
  String get sunnahFastMonday => 'Puasa Senin';

  @override
  String get sunnahFastThursday => 'Puasa Kamis';

  @override
  String get sunnahFastWhiteDays => 'Puasa ayyamul bidh';

  @override
  String get sunnahFastArafah => 'Puasa Arafah';

  @override
  String get sunnahFastTasua => 'Puasa Tasua';

  @override
  String get sunnahFastAshura => 'Puasa Asyura';

  @override
  String ramadanTitle(Object day) {
    return '$day Ramadan';
  }

  @override
  String get ramadanUntilImsak => 'Menuju imsak';

  @override
  String get ramadanUntilIftar => 'Menuju berbuka';

  @override
  String get ramadanOpenLog => 'Buka catatan puasa';

  @override
  String get fastingLog => 'Catatan puasa';

  @override
  String get fastingLogSubtitle => 'Puasa Ramadan dan puasa kada';

  @override
  String fastingLogRamadan(Object year) {
    return 'Ramadan $year H';
  }

  @override
  String fastingLogBegins(Object date, Object year) {
    return 'Ramadan $year H dimulai pada $date.';
  }

  @override
  String fastingLogFasted(Object count, Object total) {
    return '$count dari $total hari berpuasa';
  }

  @override
  String get fastingLogHint =>
      'Ketuk satu hari untuk mencatatnya. Hari tidak berpuasa dan berhalangan masuk ke utang puasa.';

  @override
  String get fastStatusFasted => 'Berpuasa';

  @override
  String get fastStatusMissed => 'Tidak berpuasa';

  @override
  String get fastStatusExcused => 'Berhalangan';

  @override
  String get fastStatusExcusedNote => 'Sakit, bepergian, haid';

  @override
  String get fastStatusQada => 'Puasa kada';

  @override
  String get fastStatusNone => 'Belum dicatat';

  @override
  String get qadaTitle => 'Puasa kada';

  @override
  String qadaOwed(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Utang puasa $count hari',
      zero: 'Tidak ada utang puasa',
    );
    return '$_temp0';
  }

  @override
  String get qadaLogToday => 'Catat puasa kada hari ini';

  @override
  String get qadaUndoToday => 'Hapus puasa kada hari ini';

  @override
  String get sahurReminder => 'Pengingat sahur';

  @override
  String get sahurReminderSubtitle =>
      'Setiap hari Ramadan, sebelum imsak, dengan suara imsak';

  @override
  String get notifSahurTitle => 'Waktunya sahur';

  @override
  String notifSahur(Object day, Object time) {
    return '$day Ramadan. Imsak pukul $time.';
  }

  @override
  String get zakat => 'Kalkulator zakat';

  @override
  String get zakatSubtitle => 'Zakat mal dan zakat fitrah';

  @override
  String get zakatMaal => 'Mal';

  @override
  String get zakatFitrah => 'Fitrah';

  @override
  String get zakatMaalHint =>
      'Isi harta yang Anda miliki hari ini. Zakat mal wajib bila harta mencapai nisab dan telah dimiliki selama satu tahun Hijriah (haul).';

  @override
  String get zakatGoldPrice => 'Harga emas per gram';

  @override
  String zakatNisab(Object amount, Object grams) {
    return 'Nisab ($grams g emas): $amount';
  }

  @override
  String get zakatWealth => 'Harta';

  @override
  String get zakatCash => 'Uang tunai dan tabungan';

  @override
  String get zakatGold => 'Emas dan perak';

  @override
  String get zakatInvestments => 'Investasi dan saham';

  @override
  String get zakatTradeGoods => 'Barang dagangan';

  @override
  String get zakatReceivables => 'Piutang';

  @override
  String get zakatDebtsTitle => 'Utang';

  @override
  String get zakatDebts => 'Utang jatuh tempo';

  @override
  String zakatNetWealth(Object amount) {
    return 'Harta bersih: $amount';
  }

  @override
  String get zakatMaalDue => 'Zakat mal (2,5%)';

  @override
  String get zakatNeedsGoldPrice => 'Isi harga emas untuk menghitung nisab.';

  @override
  String get zakatBelowNisab =>
      'Harta Anda belum mencapai nisab, jadi belum wajib zakat mal.';

  @override
  String get zakatFitrahHint =>
      'Zakat fitrah dibayar untuk setiap anggota keluarga sebelum salat Id: 2,5 kg makanan pokok per orang, atau nilainya sesuai ketetapan lembaga zakat setempat.';

  @override
  String get zakatPeople => 'Jumlah orang';

  @override
  String get zakatFitrahPerPerson => 'Nilai per orang';

  @override
  String get zakatFitrahDue => 'Zakat fitrah';

  @override
  String zakatFitrahInKind(Object kg) {
    return 'Atau $kg kg makanan pokok';
  }

  @override
  String get zakatPrivacyNote =>
      'Jumlah yang Anda isi hanya ada di layar ini dan tidak pernah disimpan.';

  @override
  String get zakatFetchGoldPrice => 'Gunakan harga emas terkini';

  @override
  String get zakatFetchingGoldPrice => 'Mengambil harga emas…';

  @override
  String get zakatGoldFetchFailed =>
      'Tidak dapat mengambil harga emas. Periksa koneksi atau isi sendiri.';

  @override
  String zakatGoldFetchedAt(String currency, String date) {
    return 'Harga spot emas ($currency) via goldprice.dev · $date';
  }

  @override
  String get appTour => 'Panduan aplikasi';

  @override
  String get tourSubtitle => 'Kenali Bedug dan fitur utamanya.';

  @override
  String get tourWelcomeTitle => 'Selamat datang di Bedug';

  @override
  String get tourWelcomeBody =>
      'Teman untuk salat dan ibadah sehari-hari. Gunakan empat tab untuk menemukan jadwal salat, sarana ibadah, Al-Qur’an, dan Pengaturan. Panduan singkat ini membantu Anda memulai.';

  @override
  String get tourPrayerBody =>
      'Lihat jadwal salat hari ini dan hitung mundur menuju salat berikutnya. Jelajahi tanggal lain dan kalender Hijriah. Di Pengaturan, gunakan lokasi Anda atau pilih kota, lalu periksa metode perhitungan dan pilihan notifikasi.';

  @override
  String get tourWorshipBody =>
      'Buka Ibadah untuk arah kiblat, zikir, doa harian, dan Asmaulhusna. Ketuk kartu zikir untuk menghitung bacaan dan tekan lama untuk mengatur ulang. Kalkulator zakat juga tersedia di sini.';

  @override
  String get tourQuranBody =>
      'Jelajahi surah atau juz, atau kembali ke penanda. Baca secara luring dengan terjemahan, sesuaikan ukuran teks, dan beralih ke mode halaman. Gunakan rencana khatam untuk menetapkan target dan tandai ayat yang sudah dibaca.';

  @override
  String get tourSettingsBody =>
      'Pilih bahasa, tampilan, kota, metode perhitungan salat, dan pengingat di Pengaturan. Anda juga dapat menyesuaikan kalender Hijriah dan tampilan widget layar utama. Buka kembali Panduan aplikasi di sini kapan saja.';

  @override
  String get tourSkip => 'Lewati panduan';

  @override
  String get tourBack => 'Kembali';

  @override
  String get tourNext => 'Lanjut';

  @override
  String get tourStart => 'Mulai menggunakan Bedug';

  @override
  String tourProgress(int current, int total) {
    return 'Langkah $current dari $total';
  }

  @override
  String get permissionLocationTitle => 'Gunakan lokasi Anda?';

  @override
  String get permissionLocationBody =>
      'Bedug menggunakan lokasi untuk menghitung jadwal salat dan arah kiblat. Lanjutkan ke permintaan izin sistem, atau pilih kota di Pengaturan.';

  @override
  String get permissionNotificationBody =>
      'Bedug dapat mengirim notifikasi salat dan pengingat pilihan Anda. Lanjutkan ke permintaan izin sistem. Anda tetap dapat menggunakan aplikasi tanpa notifikasi dan mengaktifkannya nanti di Pengaturan.';

  @override
  String get permissionAlarmBody =>
      'Android memerlukan akses khusus agar notifikasi salat tepat waktu. Lanjutkan ke pengaturan sistem untuk meninjau akses ini. Tanpanya, notifikasi mungkin terlambat.';

  @override
  String get permissionNotNow => 'Nanti saja';

  @override
  String get permissionContinue => 'Lanjutkan';

  @override
  String get guideNavigation =>
      'Tab ini membuka jadwal salat, Ibadah, Al-Qur’an, Kalender, dan Pengaturan. Mari kenali kontrol utamanya.';

  @override
  String get guideCalendar =>
      'Jelajahi kalender Hijriah di sini. Ketuk hari untuk melihat peristiwa, puasa sunah, dan status Ramadan.';

  @override
  String get guideQibla =>
      'Kompas ini menunjukkan arah kiblat. Putar ponsel hingga arahnya sejajar.';

  @override
  String get guideDzikir =>
      'Buka koleksi zikir di sini. Saat membaca, ketuk kartu untuk menghitung bacaan dan tekan lama untuk mengatur ulang.';

  @override
  String get guideFasting =>
      'Catat hari puasa dan pantau utang puasa yang perlu diqada di sini.';

  @override
  String get guideQuranPlan =>
      'Tetapkan target khatam di sini. Tandai ayat yang sudah dibaca untuk memperbarui kemajuan.';

  @override
  String get guideQuranBrowse =>
      'Beralih antara surah, juz, dan penanda di sini, lalu pilih bagian yang ingin dibaca.';

  @override
  String get guideCalculation =>
      'Pilih metode perhitungan salat yang digunakan di daerah Anda di sini.';

  @override
  String get guideNotifications =>
      'Pilih notifikasi salat dan pengingat di sini. Izin sistem hanya diminta setelah Anda menyetujui penjelasannya.';

  @override
  String get guideLocation =>
      'Gunakan lokasi otomatis, atau nonaktifkan lalu pilih kota pada baris di bawahnya.';

  @override
  String get guideLanguage =>
      'Ubah bahasa aplikasi di sini. Bahasa Arab juga mengubah tata letak menjadi dari kanan ke kiri.';

  @override
  String get guideReplay =>
      'Buka Panduan aplikasi di sini kapan saja untuk mengenali kembali kontrol ini.';

  @override
  String get tourDone => 'Selesai';

  @override
  String get nearbyMosques => 'Masjid terdekat';

  @override
  String get nearbyMosquesSubtitle => 'Tempat ibadah di sekitar Anda';

  @override
  String get nearbyMosquesEmpty =>
      'Tidak ada masjid dalam radius sekitar 2 km. Cakupan OpenStreetMap lebih tipis di beberapa daerah.';

  @override
  String get nearbyMosquesError =>
      'Tidak dapat memuat masjid terdekat. Periksa koneksi Anda dan coba lagi.';

  @override
  String get nearbyMosquesNeedLocation =>
      'Atur lokasi salat dulu agar Bedug tahu di mana mencari.';

  @override
  String get nearbyMosquesUnnamed => 'Masjid';

  @override
  String nearbyMosquesDistanceMeters(int meters) {
    return '$meters m';
  }

  @override
  String nearbyMosquesDistanceKm(String km) {
    return '$km km';
  }

  @override
  String get nearbyMosquesOsmCredit =>
      'Data peta © kontributor OpenStreetMap (ODbL)';
}
