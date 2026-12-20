// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malay (`ms`).
class AppLocalizationsMs extends AppLocalizations {
  AppLocalizationsMs([String locale = 'ms']) : super(locale);

  @override
  String get refresh => 'Muat semula';

  @override
  String get appName => 'Bedug';

  @override
  String get appTagline => 'Peringatan solat dari tradisi Nusantara.';

  @override
  String get prayerTimes => 'Waktu Solat';

  @override
  String get hijriCalendar => 'Kalendar Hijrah';

  @override
  String get calendar => 'Kalendar';

  @override
  String get settings => 'Tetapan';

  @override
  String get hijriAfterMaghrib => 'Selepas Maghrib';

  @override
  String get nextPrayer => 'Solat Seterusnya';

  @override
  String get upNext => 'Seterusnya';

  @override
  String get recommended => 'Disyorkan';

  @override
  String get prayerCategoryObligatory => 'Solat wajib';

  @override
  String get prayerCategorySunnah => 'Solat sunat';

  @override
  String get prayerCategoryOther => 'Waktu lain';

  @override
  String get fajr => 'Subuh';

  @override
  String get sunrise => 'Syuruk';

  @override
  String get imsak => 'Imsak';

  @override
  String get dhuha => 'Duha';

  @override
  String get lastThirdOfNight => 'Sepertiga malam terakhir';

  @override
  String get imsakDescription =>
      'Peringatan 10 minit sebelum Subuh. Puasa bermula pada Subuh.';

  @override
  String get sunriseDescription => 'Akhir waktu Subuh.';

  @override
  String get dhuhaDescription => 'Anggaran mula: 20 minit selepas syuruk.';

  @override
  String get lastThirdOfNightDescription =>
      'Untuk tahajud sebelum Subuh hari ini, dikira dari Maghrib sebelumnya.';

  @override
  String get dhuhr => 'Zohor';

  @override
  String get jumuah => 'Jumaat';

  @override
  String get jumuahDescription =>
      'Waktu Zohor. Yang tidak solat Jumaat tetap solat Zohor.';

  @override
  String get asr => 'Asar';

  @override
  String get maghrib => 'Maghrib';

  @override
  String get isha => 'Isyak';

  @override
  String get calculationMethod => 'Kaedah Pengiraan';

  @override
  String get calculationMethodDesc => 'Pilih kaedah pengiraan waktu solat';

  @override
  String get methodKemenag => 'Kementerian Agama Indonesia';

  @override
  String get methodMWL => 'Persatuan Islam Sedunia';

  @override
  String get methodISNA => 'ISNA (Amerika Utara)';

  @override
  String get methodEgyptian => 'Pihak Berkuasa Am Mesir';

  @override
  String get methodUmmAlQura => 'Umm Al-Qura (Arab Saudi)';

  @override
  String get methodKarachi => 'Universiti Karachi';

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
  String get hijriAdjustment => 'Tarikh Hijrah';

  @override
  String get hijriAdjustmentSubtitle =>
      'Anjakkan supaya sepadan dengan pengumuman tempatan';

  @override
  String get hijriAdjustmentNone => 'Mengikut kiraan';

  @override
  String hijriAdjustmentLater(num count) {
    return '+$count hari';
  }

  @override
  String hijriAdjustmentEarlier(num count) {
    return '−$count hari';
  }

  @override
  String get prayerAdjustment => 'Pelarasan waktu solat';

  @override
  String get prayerAdjustmentSubtitle =>
      'Anjakkan setiap waktu beberapa minit supaya sepadan dengan jadual tempatan';

  @override
  String get prayerAdjustmentNone => 'Mengikut kiraan';

  @override
  String prayerAdjustmentLater(num count) {
    return '+$count minit';
  }

  @override
  String prayerAdjustmentEarlier(num count) {
    return '−$count minit';
  }

  @override
  String get prayerAdjustmentDecrease => 'Satu minit lebih awal';

  @override
  String get prayerAdjustmentIncrease => 'Satu minit lebih lewat';

  @override
  String get prayerAdjustmentReset => 'Set semula pelarasan';

  @override
  String get hijriSource => 'Takwim Hijrah';

  @override
  String get hijriSourceUmmAlQura => 'Ummul Qura';

  @override
  String get hijriSourceMabims => 'MABIMS';

  @override
  String get hijriSourceKhgt => 'KHGT';

  @override
  String get hijriSourceDiyanet => 'Diyanet';

  @override
  String get hijriSourceUmmAlQuraSubtitle => 'Takwim rasmi Arab Saudi';

  @override
  String get hijriSourceMabimsSubtitle =>
      'Dikira dengan kriteria MABIMS, yang digunakan di Malaysia, Brunei, Indonesia dan Singapura';

  @override
  String get hijriSourceKhgtSubtitle =>
      'Takwim Hijrah global Muhammadiyah (kriteria Turkey 2016)';

  @override
  String get hijriSourceDiyanetSubtitle =>
      'Takwim Hijrah bersatu Türkiye (kriteria Turkey 2016)';

  @override
  String get notifications => 'Pemberitahuan';

  @override
  String get allNotifications => 'Semua pemberitahuan';

  @override
  String get notificationTimes => 'Waktu';

  @override
  String get notificationSystemSection => 'Sistem';

  @override
  String get allPrayers => 'Semua Solat';

  @override
  String get theme => 'Tema';

  @override
  String get themeSystem => 'Ikut Sistem';

  @override
  String get themeLight => 'Cerah';

  @override
  String get themeDark => 'Gelap';

  @override
  String get language => 'Bahasa';

  @override
  String get widgetStyle => 'Gaya Widget';

  @override
  String get widgetCompact => 'Padat';

  @override
  String get about => 'Tentang';

  @override
  String version(Object version) {
    return 'Versi $version';
  }

  @override
  String get checkForUpdates => 'Semak kemas kini';

  @override
  String get checkForUpdatesSubtitle => 'Ketik untuk menyemak versi terkini';

  @override
  String get checkingForUpdates => 'Sedang menyemak kemas kini…';

  @override
  String updateAvailable(Object version) {
    return 'Versi $version tersedia. Ketik untuk mengemas kini.';
  }

  @override
  String get upToDate => 'Anda menggunakan versi terkini.';

  @override
  String get updateCheckFailed =>
      'Tidak dapat menyemak kemas kini. Ketik untuk cuba lagi.';

  @override
  String get checkUpdatesOnLaunch => 'Semak semasa dibuka';

  @override
  String get checkUpdatesOnLaunchSubtitle =>
      'Cari versi baharu setiap kali Bedug dibuka';

  @override
  String get updateDialogTitle => 'Kemas kini tersedia';

  @override
  String updateDialogBody(Object version) {
    return 'Bedug $version sudah tersedia. Muat turun dan pasang sekarang? Bedug akan dimulakan semula.';
  }

  @override
  String updateDialogBodyStore(Object version) {
    return 'Bedug $version sudah tersedia di App Store.';
  }

  @override
  String get updateLater => 'Nanti';

  @override
  String get updateNow => 'Kemas kini';

  @override
  String get updateDownloading => 'Memuat turun kemas kini…';

  @override
  String get updateFailedTitle => 'Gagal mengemas kini';

  @override
  String get updateDownloadFailed =>
      'Muat turun gagal. Semak sambungan dan cuba lagi, atau muat turun dari halaman keluaran.';

  @override
  String get updateChecksumFailed =>
      'Fail yang dimuat turun tidak sepadan dengan checksumnya, jadi ia tidak dipasang.';

  @override
  String get updateInstallFailed =>
      'Bedug tidak dapat memasang kemas kini dalam foldernya. Anda boleh memuat turunnya dari halaman keluaran.';

  @override
  String get updateNeedsInstallPermission =>
      'Benarkan Bedug memasang apl dalam tetapan yang baru dibuka, kemudian ketik Kemas kini sekali lagi.';

  @override
  String get openReleasePage => 'Buka halaman keluaran';

  @override
  String get locationError => 'Gagal mendapatkan lokasi. Sila aktifkan GPS.';

  @override
  String get locationGuide =>
      'System Settings → Privacy & Security → Location Services → bedug → Allow';

  @override
  String get locationGuideApple =>
      'System Settings → Privacy & Security → Location Services → bedug → Allow';

  @override
  String get locationGuideAndroid =>
      'Tetapan → Aplikasi → bedug → Kebenaran → Lokasi → Benarkan';

  @override
  String get locationModeAuto => 'Kesan lokasi automatik';

  @override
  String get locationModeAutoDescOn => 'Menggunakan GPS peranti';

  @override
  String get locationModeAutoDescOff => 'Gunakan bandar manual';

  @override
  String get city => 'Bandar';

  @override
  String get selectCity => 'Pilih bandar';

  @override
  String get locationServiceDisabled =>
      'Perkhidmatan lokasi tidak aktif. Sila aktifkan di System Settings.';

  @override
  String get locationServiceDisabledApple =>
      'Perkhidmatan lokasi tidak aktif. Sila aktifkan di System Settings.';

  @override
  String get locationServiceDisabledAndroid =>
      'Perkhidmatan lokasi tidak aktif. Sila aktifkan Lokasi (GPS) di Tetapan Android.';

  @override
  String get locationPermissionDenied => 'Kebenaran lokasi ditolak.';

  @override
  String get locationPermissionDeniedForever =>
      'Kebenaran lokasi ditolak secara kekal.\nBuka System Settings → Privacy & Security → Location Services → bedug → Allow, kemudian cuba lagi.';

  @override
  String get locationPermissionDeniedForeverApple =>
      'Kebenaran lokasi ditolak secara kekal.\nBuka System Settings → Privacy & Security → Location Services → bedug → Allow, kemudian cuba lagi.';

  @override
  String get locationPermissionDeniedForeverAndroid =>
      'Kebenaran lokasi ditolak secara kekal.\nBuka Tetapan → Aplikasi → bedug → Kebenaran → Lokasi → Benarkan, kemudian cuba lagi.';

  @override
  String get notificationChannelName => 'Waktu Solat';

  @override
  String get notificationChannelDescription => 'Peringatan waktu solat';

  @override
  String get openAction => 'Buka';

  @override
  String get retry => 'Cuba Semula';

  @override
  String get loading => 'Memuatkan...';

  @override
  String get today => 'Hari Ini';

  @override
  String get previousMonth => 'Bulan sebelumnya';

  @override
  String get nextMonth => 'Bulan seterusnya';

  @override
  String get hijriToday => 'Tarikh Hijrah Hari Ini';

  @override
  String get gregorianDate => 'Tarikh Masihi';

  @override
  String get sun => 'Ahd';

  @override
  String get mon => 'Isn';

  @override
  String get tue => 'Sel';

  @override
  String get wed => 'Rab';

  @override
  String get thu => 'Kha';

  @override
  String get fri => 'Jum';

  @override
  String get sat => 'Sab';

  @override
  String get muharram => 'Muharram';

  @override
  String get safar => 'Safar';

  @override
  String get rabiAlAwwal => 'Rabi\'ul Awal';

  @override
  String get rabiAlThani => 'Rabi\'ul Akhir';

  @override
  String get jumadaAlUla => 'Jamadil Awal';

  @override
  String get jumadaAlAkhirah => 'Jamadil Akhir';

  @override
  String get rajab => 'Rejab';

  @override
  String get shaban => 'Syaaban';

  @override
  String get ramadan => 'Ramadan';

  @override
  String get shawwal => 'Syawal';

  @override
  String get dhuAlQidah => 'Zulkaedah';

  @override
  String get dhuAlHijjah => 'Zulhijjah';

  @override
  String get notifSubuh => 'Tiba waktu solat Subuh';

  @override
  String get notifDzuhur => 'Tiba waktu solat Zohor';

  @override
  String get notifJumuah => 'Tiba waktu solat Jumaat';

  @override
  String get notifAshar => 'Tiba waktu solat Asar';

  @override
  String get notifMaghrib => 'Tiba waktu solat Maghrib';

  @override
  String get notifIsya => 'Tiba waktu solat Isyak';

  @override
  String get notifLastThirdOfNight =>
      'Sepertiga malam terakhir telah tiba, waktu untuk tahajud';

  @override
  String notifImsak(int minutes) {
    return 'Imsak: Subuh dalam $minutes minit';
  }

  @override
  String get notifSunrise =>
      'Matahari telah terbit. Waktu Subuh telah berakhir';

  @override
  String get notifDhuha => 'Tiba waktu solat Duha';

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
    return '$km km ke Kaabah';
  }

  @override
  String get qiblaFaceNorthHint =>
      'Halakan bahagian atas skrin ke utara, kemudian ikut anak panah.';

  @override
  String get qiblaFindNorthHint =>
      'Cari arah utara dengan kompas telefon, aplikasi peta atau kedudukan matahari.';

  @override
  String get qiblaRotateHint =>
      'Pusingkan peranti sehingga ikon Kaabah tepat di atas.';

  @override
  String get qiblaFacing => 'Anda menghadap kiblat';

  @override
  String get qiblaCalibrate =>
      'Ketepatan kompas rendah. Gerakkan peranti membentuk angka 8.';

  @override
  String qiblaSunLeft(String degrees) {
    return 'Kiblat $degrees° di sebelah kiri matahari.';
  }

  @override
  String qiblaSunRight(String degrees) {
    return 'Kiblat $degrees° di sebelah kanan matahari.';
  }

  @override
  String get qiblaSunAhead => 'Kiblat sehala dengan matahari.';

  @override
  String get qiblaSunBehind => 'Kiblat betul-betul membelakangi matahari.';

  @override
  String get qiblaNoLocation =>
      'Lokasi belum tersedia. Tetapkan lokasi dalam Tetapan.';

  @override
  String get whatsNew => 'Apa yang Baharu';

  @override
  String get whatsNewSubtitle => 'Versi ini dan kemas kini';

  @override
  String get privacyPolicy => 'Dasar privasi';

  @override
  String get privacyPolicySubtitle => 'Cara Bedug mengendalikan data anda';

  @override
  String get backup => 'Sandaran';

  @override
  String get backupSubtitle =>
      'Eksport atau pulihkan penanda buku dan kemajuan bacaan';

  @override
  String get backupIntro =>
      'Eksport fail JSON penanda buku Al-Quran, kedudukan bacaan terakhir dan pelan khatam, kemudian import pada peranti lain. Bedug tiada akaun; fail itu kekal milik anda.';

  @override
  String get backupExport => 'Eksport sandaran';

  @override
  String get backupImport => 'Import sandaran';

  @override
  String get backupImportConfirmTitle => 'Ganti data ibadah?';

  @override
  String get backupImportConfirm =>
      'Import menggantikan penanda buku, kedudukan bacaan terakhir dan pelan khatam pada peranti ini. Saiz teks dan mod halaman kekal.';

  @override
  String get backupImportAction => 'Ganti';

  @override
  String get backupExportDone => 'Sandaran sedia dikongsi.';

  @override
  String get backupImportDone => 'Data ibadah dipulihkan.';

  @override
  String get backupImportFailed => 'Fail itu bukan sandaran ibadah Bedug.';

  @override
  String get changelogUnreleased => 'Belum dikeluarkan';

  @override
  String get changelogNew => 'Baharu';

  @override
  String get changelogImproved => 'Ditambah baik';

  @override
  String get changelogFixed => 'Dibaiki';

  @override
  String get changelogLoadError => 'Log perubahan tidak dapat dimuatkan.';

  @override
  String get countryIndonesia => 'Indonesia';

  @override
  String get countryMalaysia => 'Malaysia';

  @override
  String get countrySingapore => 'Singapura';

  @override
  String get countryBrunei => 'Brunei';

  @override
  String get countryThailand => 'Thailand';

  @override
  String get countryPhilippines => 'Filipina';

  @override
  String get countrySaudiArabia => 'Arab Saudi';

  @override
  String get countryUnitedArabEmirates => 'Emiriah Arab Bersatu';

  @override
  String get countryQatar => 'Qatar';

  @override
  String get countryKuwait => 'Kuwait';

  @override
  String get countryBahrain => 'Bahrain';

  @override
  String get countryOman => 'Oman';

  @override
  String get countryJordan => 'Jordan';

  @override
  String get countryPalestine => 'Palestin';

  @override
  String get countryEgypt => 'Mesir';

  @override
  String get countryMorocco => 'Maghribi';

  @override
  String get countryTurkey => 'Turkiye';

  @override
  String get countryPakistan => 'Pakistan';

  @override
  String get countryIndia => 'India';

  @override
  String get countryBangladesh => 'Bangladesh';

  @override
  String get countryUnitedKingdom => 'United Kingdom';

  @override
  String get countryFrance => 'Perancis';

  @override
  String get countryGermany => 'Jerman';

  @override
  String get countryNetherlands => 'Belanda';

  @override
  String get countryUnitedStates => 'Amerika Syarikat';

  @override
  String get countryCanada => 'Kanada';

  @override
  String get countryAustralia => 'Australia';

  @override
  String get countryJapan => 'Jepun';

  @override
  String get countrySouthKorea => 'Korea Selatan';

  @override
  String get countryNigeria => 'Nigeria';

  @override
  String get countrySouthAfrica => 'Afrika Selatan';

  @override
  String get searchCity => 'Cari bandar atau negara';

  @override
  String get noCityFound => 'Tiada bandar yang sepadan';

  @override
  String get cityAutoDetectHint =>
      'Matikan pengesanan automatik untuk memilih bandar';

  @override
  String get sheetHandle => 'Pemegang panel';

  @override
  String get sheetExpand => 'Kembangkan panel';

  @override
  String get sheetCollapse => 'Kecilkan panel';

  @override
  String get sheetDismiss => 'Tutup panel';

  @override
  String get sheetPreview => 'Pratonton';

  @override
  String get sheetCollapsed => 'Dikecilkan';

  @override
  String get sheetExpanded => 'Dikembangkan';

  @override
  String get sheetFullScreen => 'Skrin penuh';

  @override
  String get notificationPreferences => 'Peringatan';

  @override
  String get notificationsOff => 'Pemberitahuan dimatikan';

  @override
  String get beforePrayerReminder => 'Peringatan awal';

  @override
  String get reminderOff => 'Dimatikan';

  @override
  String minutesBeforePrayer(int minutes) {
    return '$minutes minit sebelumnya';
  }

  @override
  String get notificationSound => 'Bunyi';

  @override
  String get systemNotificationSound => 'Bunyi sistem';

  @override
  String get silentNotificationSound => 'Senyap';

  @override
  String get bedugNotificationSound => 'Bedug';

  @override
  String get sirenNotificationSound => 'Siren';

  @override
  String get makkahNotificationSound => 'Azan Makkah';

  @override
  String get madinahNotificationSound => 'Azan Madinah';

  @override
  String get playFullAzanAction => 'Main azan penuh';

  @override
  String get fullAzanAppleHint =>
      'Pada peranti Apple, pemberitahuan memainkan pembukaan pendek. Buka amaran atau ketik Main azan penuh untuk rakaman lengkap semasa Bedug boleh berjalan.';

  @override
  String get fullAzanAndroidHint =>
      'Pada waktu solat, Bedug memainkan azan penuh secara automatik, dengan kawalan pada skrin kunci untuk menghentikannya.';

  @override
  String get phoneNotificationSound => 'Bunyi telefon…';

  @override
  String soundPrayerChannel(String sound) {
    return 'Waktu Solat ($sound)';
  }

  @override
  String prayerReminderBody(String prayer, int minutes) {
    return '$prayer dalam $minutes minit';
  }

  @override
  String get silentPrayerChannel => 'Waktu Solat (senyap)';

  @override
  String get notificationDeliveryInfo =>
      'Peringatan dijadualkan sehingga enam hari akan datang dan dikemas kini apabila aplikasi dibuka. Penghantaran dan bunyi mengikut kebenaran serta tetapan sistem. Mod senyap turut mematikan getaran.';

  @override
  String get notificationPlatformUnavailable =>
      'Pemberitahuan berjadual tersedia pada Android, iOS dan macOS. Pilihan anda tetap disimpan pada peranti ini.';

  @override
  String get notificationSchedulingError =>
      'Peringatan tidak dapat dijadualkan. Semak tetapan pemberitahuan sistem, kemudian cuba ubah tetapan peringatan sekali lagi.';

  @override
  String get notificationSystemSettings => 'Tetapan pemberitahuan sistem';

  @override
  String get precisePrayerAlerts => 'Benarkan peringatan tepat pada waktu';

  @override
  String get precisePrayerAlertsDescription =>
      'Android mungkin melambatkan peringatan tanpa kebenaran penggera tepat.';

  @override
  String get widgetRefresh => 'Buka Bedug untuk mengemas kini waktu solat';

  @override
  String get widgetAnalogCountdown => 'Kira detik analog';

  @override
  String get widgetAnalogDescription =>
      'Paparkan pemasa bulatan di samping kira detik digital.';

  @override
  String get widgetSchedule => 'Waktu solat seterusnya';

  @override
  String get widgetScheduleDescription =>
      'Paparkan empat solat selepas solat seterusnya yang ditonjolkan pada widget iPhone sederhana dan besar serta widget Android lebar.';

  @override
  String get widgetTransparent => 'Latar telus';

  @override
  String get widgetTransparentDescription =>
      'Benarkan kertas dinding skrin utama kelihatan di sebalik widget solat dan Ramadan.';

  @override
  String get widgetAppearanceHelp =>
      'Digunakan untuk widget skrin utama iPhone dan Android. Pilih atau ubah saiz widget pada skrin utama.';

  @override
  String get widgetPreview => 'Pratonton';

  @override
  String get widgetPreviewHelp =>
      'Waktu contoh menunjukkan susun atur. Paparan widget sebenar mungkin sedikit berbeza. Perubahan disimpan secara automatik.';

  @override
  String get widgetSmall => 'Kecil';

  @override
  String get widgetMedium => 'Sederhana / lebar';

  @override
  String get widgetLarge => 'Besar';

  @override
  String get widgetAnalogAndDigital => 'Analog + digital';

  @override
  String get widgetDigitalOnly => 'Digital sahaja';

  @override
  String get widgetPreviewCountdown => '01:30:00';

  @override
  String get infaq => 'Infak';

  @override
  String get infaqSubtitle => 'Sokong pembangunan Bedug';

  @override
  String get infaqThanksSubtitle => 'Terima kasih atas infak anda';

  @override
  String get infaqIntro =>
      'Bedug percuma. Infak anda menyokong pembangunan Bedug. Infak tidak disalurkan kepada badan amal atau pihak lain.';

  @override
  String get infaqSmall => 'Infak kecil';

  @override
  String get infaqMedium => 'Infak sederhana';

  @override
  String get infaqLarge => 'Infak besar';

  @override
  String get infaqRestoreNote =>
      'Infak anda kembali selepas pasang semula atau pada peranti baharu: ketik Pulihkan pembelian.';

  @override
  String get infaqRestore => 'Pulihkan pembelian';

  @override
  String get infaqThanks =>
      'Terima kasih atas infak anda. Jazakallahu khairan!';

  @override
  String get infaqPending => 'Menunggu pembayaran selesai…';

  @override
  String get infaqUnavailable =>
      'Kedai tidak dapat dicapai. Semak sambungan dan cuba lagi.';

  @override
  String get infaqFailed => 'Infak tidak berjaya. Sila cuba lagi.';

  @override
  String get infaqRetry => 'Cuba lagi';

  @override
  String get infaqTrakteer => 'Trakteer';

  @override
  String get infaqTrakteerMethods => 'QRIS, e-dompet dan pindahan bank';

  @override
  String get infaqKofi => 'Ko-fi';

  @override
  String get infaqKofiMethods => 'PayPal dan kad';

  @override
  String get infaqDahlunas => 'Dahlunas';

  @override
  String get infaqDahlunasMethods => 'QRIS melalui Midtrans';

  @override
  String get infaqHaveCode => 'Ada kod?';

  @override
  String get infaqCodeHint => 'Tampal kod DL1. anda';

  @override
  String get infaqCodeSubmit => 'Aktifkan';

  @override
  String get infaqCodePending => 'Mengaktifkan kod…';

  @override
  String get infaqCodeInvalid => 'Kod itu tidak sah untuk Bedug.';

  @override
  String get infaqCodeRejected =>
      'Kod itu tidak dapat diaktifkan. Semak dan cuba lagi.';

  @override
  String get infaqCodeBusy =>
      'Kedai sedang sibuk. Simpan kod anda dan cuba lagi kemudian.';

  @override
  String infaqCodeMoveLimit(String email) {
    return 'Kod ini terlalu kerap dipindahkan. Hubungi $email.';
  }

  @override
  String get infaqCodeMoved =>
      'Kod ini aktif pada peranti lain. Masukkan semula di sini untuk memindahkannya kembali.';

  @override
  String infaqCodeMovesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count baki pindahan peranti',
      one: '1 baki pindahan peranti',
      zero: 'Tiada baki pindahan peranti',
    );
    return '$_temp0';
  }

  @override
  String get infaqCodePrivacy =>
      'Memasukkan kod menghantarnya bersama ID pemasangan rawak kepada Dahlunas, yang menyimpan cincangan ID itu supaya kod kekal pada satu peranti pada satu masa.';

  @override
  String get widgetShowCurrent => 'Tunjukkan solat semasa';

  @override
  String get widgetShowCurrentDescription =>
      'Utamakan solat semasa pada iPhone dan iPad; kira detik tetap menuju solat seterusnya. Tetapan setiap widget boleh menggantikan pilihan ini.';

  @override
  String get widgetNow => 'Sekarang';

  @override
  String get dzikir => 'Zikir';

  @override
  String get dzikirMorning => 'Pagi';

  @override
  String get dzikirEvening => 'Petang';

  @override
  String get dzikirLoadError => 'Zikir tidak dapat dimuatkan.';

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
      'Ketik kad untuk mengira, tekan lama untuk menetapkan semula.';

  @override
  String get dzikirCountAction => 'Kira';

  @override
  String get dzikirResetAction => 'Tetapkan semula kiraan';

  @override
  String get dzikirCollection => 'Kitab zikir';

  @override
  String get afterPrayerDzikir => 'Zikir selepas solat';

  @override
  String get afterPrayerDzikirSubtitle =>
      'Istighfar, tasbih, Ayat Kursi dan lain-lain';

  @override
  String get duas => 'Doa harian';

  @override
  String get duasSubtitle => 'Bangun tidur, makan, perjalanan dan lain-lain';

  @override
  String get duasLoadError => 'Doa gagal dimuatkan.';

  @override
  String get wuduGuide => 'Panduan wuduk';

  @override
  String get wuduGuideSubtitle => 'Tata cara, sumber dan catatan mazhab';

  @override
  String get salatGuide => 'Panduan solat';

  @override
  String get salatGuideSubtitle =>
      'Tata cara solat fardu, sumber dan catatan mazhab';

  @override
  String get guideLoadError => 'Panduan gagal dimuatkan.';

  @override
  String get guideMadhhabHint =>
      'Pilih mazhab anda. Catatan mazhab lain tetap dipaparkan supaya saling memahami.';

  @override
  String get guideRulingWajib => 'Wajib';

  @override
  String get guideRulingSunnah => 'Sunat';

  @override
  String get guideRulingNotDone => 'Tidak dilakukan';

  @override
  String get guideOtherMadhhabs => 'Catatan mazhab';

  @override
  String get asmaulHusna => 'Asmaul Husna';

  @override
  String get asmaulHusnaSubtitle => '99 nama Allah';

  @override
  String get asmaulHusnaLoadError => 'Asmaul Husna gagal dimuatkan.';

  @override
  String get recitationPlay => 'Main bacaan';

  @override
  String get recitationPause => 'Jeda bacaan';

  @override
  String get recitationSlow => 'Perlahankan bacaan';

  @override
  String get recitationRepeat => 'Ulang bacaan';

  @override
  String get quranShowTransliteration => 'Tunjukkan cara baca';

  @override
  String get quranHideTransliteration => 'Sembunyikan cara baca';

  @override
  String get recitationAudioCredit =>
      'Audio bacaan: Muhammad Jumah untuk OpenDua, CC BY 4.0. Petikan al-Quran menggunakan murattal dalam pembaca.';

  @override
  String get recitationAsmaAudioCredit =>
      'Sebutan: Mohammed Sadiq, Wikimedia Commons, CC BY-SA 4.0.';

  @override
  String get debugBuildBanner => 'DEBUG';

  @override
  String get dzikirMorningReminder => 'Zikir pagi';

  @override
  String get dzikirEveningReminder => 'Zikir petang';

  @override
  String dzikirReminderAfter(int minutes, String prayer) {
    return '$minutes minit selepas $prayer';
  }

  @override
  String get notifDzikirMorning => 'Masa untuk membaca zikir pagi';

  @override
  String get notifDzikirEvening => 'Masa untuk membaca zikir petang';

  @override
  String get quran => 'Al-Quran';

  @override
  String get quranSurahs => 'Surah';

  @override
  String get quranJuz => 'Juz';

  @override
  String get quranBookmarks => 'Penanda';

  @override
  String get quranLoadError => 'Al-Quran gagal dimuatkan.';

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
  String get quranContinueReading => 'Sambung membaca';

  @override
  String get quranNoBookmarks =>
      'Belum ada penanda. Ketik ikon penanda pada ayat untuk menyimpannya.';

  @override
  String get quranAddBookmark => 'Tandakan ayat';

  @override
  String get quranRemoveBookmark => 'Buang penanda';

  @override
  String get quranTextSmaller => 'Kecilkan teks';

  @override
  String get quranTextLarger => 'Besarkan teks';

  @override
  String get quranPageView => 'Paparan halaman';

  @override
  String get quranListView => 'Paparan senarai';

  @override
  String quranPageNumber(Object number) {
    return 'Halaman $number';
  }

  @override
  String quranNextSurah(String name) {
    return 'Surah seterusnya: $name';
  }

  @override
  String get dailyAyah => 'Ayat hari ini';

  @override
  String get dailyAyahOpen => 'Buka dalam pembaca al-Quran';

  @override
  String get dailyAyahWidgetRefresh =>
      'Buka Bedug untuk memuatkan ayat hari ini';

  @override
  String quranReference(String surah, int number, int ayah) {
    return '$surah $number:$ayah';
  }

  @override
  String get murattalReciter => 'Qari';

  @override
  String get murattalPlay => 'Main murattal';

  @override
  String get murattalPause => 'Jeda murattal';

  @override
  String get murattalStorage => 'Muat turun murattal';

  @override
  String get murattalStorageEmpty =>
      'Belum ada murattal dimuat turun. Muat turun ayat atau surah dari helaian ayat.';

  @override
  String get murattalDownloadAyah => 'Muat turun ayat';

  @override
  String get murattalRemoveAyah => 'Buang muat turun';

  @override
  String get murattalDownloadSurah => 'Muat turun surah ini';

  @override
  String murattalDownloading(int done, int total) {
    return 'Memuat turun $done/$total';
  }

  @override
  String get murattalDeleteDownloads => 'Buang muat turun';

  @override
  String murattalDeleteDownloadsConfirm(String name) {
    return 'Buang semua audio dimuat turun untuk $name?';
  }

  @override
  String get murattalRepeat => 'Ulang';

  @override
  String get murattalRepeatOff => 'Mati';

  @override
  String get murattalRepeatAyah => 'Ayat';

  @override
  String get murattalRepeatRange => 'Julat';

  @override
  String get murattalRangeFrom => 'Dari';

  @override
  String get murattalRangeTo => 'Hingga';

  @override
  String get khatamPlanner => 'Sasaran khatam';

  @override
  String get khatamSetupHint =>
      'Pilih dalam berapa hari anda ingin mengkhatamkan al-Quran.';

  @override
  String khatamDays(int count) {
    return '$count hari';
  }

  @override
  String khatamFinishBy(String date) {
    return 'Khatam pada $date';
  }

  @override
  String get khatamStart => 'Mula';

  @override
  String get khatamChange => 'Ubah';

  @override
  String get khatamEnd => 'Tamatkan sasaran';

  @override
  String get cancel => 'Batal';

  @override
  String khatamTodayTarget(String surah, int ayah) {
    return 'Hari ini: baca hingga $surah ayat $ayah';
  }

  @override
  String get khatamTodayDone => 'Bacaan hari ini selesai';

  @override
  String khatamPercentRead(int percent) {
    return '$percent% dibaca';
  }

  @override
  String khatamDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tinggal $count hari',
      zero: 'Tarikh sasaran telah berlalu',
    );
    return '$_temp0';
  }

  @override
  String get khatamComplete => 'Khatam! Alhamdulillah.';

  @override
  String get khatamNewPlan => 'Sasaran baharu';

  @override
  String get khatamMarkRead => 'Tandakan dibaca hingga di sini';

  @override
  String get hijriEvents => 'Hari kebesaran Islam';

  @override
  String get hijriEventsSubtitle =>
      'Hari raya, hari kebesaran dan hari putih setahun ke hadapan';

  @override
  String get hijriEventsLoadError => 'Hari kebesaran Islam gagal dimuatkan.';

  @override
  String hijriEventsWhen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari lagi',
      one: 'Esok',
      zero: 'Hari ini',
    );
    return '$_temp0';
  }

  @override
  String hijriEventsNote(Object calendar) {
    return 'Tarikh mengikut kiraan takwim $calendar, dianjakkan oleh tetapan tarikh Hijrah, dan mungkin berbeza sehari daripada pengumuman tempatan.';
  }

  @override
  String get hijriEventReminder => 'Peringatan hari kebesaran';

  @override
  String get hijriEventReminderSubtitle =>
      'Waktu Maghrib, malam sebelum hari kebesaran dan hari putih';

  @override
  String get notifHijriEventTomorrow =>
      'Esok. Tarikh Hijrahnya bermula malam ini.';

  @override
  String get sunnahFasting => 'Puasa sunat';

  @override
  String get sunnahFastReminder => 'Peringatan puasa';

  @override
  String get sunnahFastReminderSubtitle =>
      'Waktu Maghrib, malam sebelum hari putih, Arafah, Tasua dan Asyura';

  @override
  String get sunnahFastWeekly => 'Isnin dan Khamis';

  @override
  String get sunnahFastWeeklySubtitle =>
      'Ingatkan juga setiap malam sebelum hari Isnin dan Khamis';

  @override
  String get sunnahFastTomorrow => 'Esok puasa sunat';

  @override
  String notifSunnahFast(String fasts) {
    return '$fasts. Pasang niat malam ini dan rancang sahur anda.';
  }

  @override
  String get sunnahFastMonday => 'Puasa Isnin';

  @override
  String get sunnahFastThursday => 'Puasa Khamis';

  @override
  String get sunnahFastWhiteDays => 'Puasa hari putih';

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
  String get ramadanUntilImsak => 'Menjelang imsak';

  @override
  String get ramadanUntilIftar => 'Menjelang berbuka';

  @override
  String get ramadanOpenLog => 'Buka catatan puasa';

  @override
  String get fastingLog => 'Catatan puasa';

  @override
  String get fastingLogSubtitle => 'Puasa Ramadan dan puasa ganti';

  @override
  String fastingLogRamadan(Object year) {
    return 'Ramadan $year H';
  }

  @override
  String fastingLogBegins(Object date, Object year) {
    return 'Ramadan $year H bermula pada $date.';
  }

  @override
  String fastingLogFasted(Object count, Object total) {
    return '$count daripada $total hari berpuasa';
  }

  @override
  String get fastingLogHint =>
      'Ketik satu hari untuk mencatatnya. Hari tidak berpuasa dan uzur ditambah kepada puasa yang perlu diganti.';

  @override
  String get fastStatusFasted => 'Berpuasa';

  @override
  String get fastStatusMissed => 'Tidak berpuasa';

  @override
  String get fastStatusExcused => 'Uzur';

  @override
  String get fastStatusExcusedNote => 'Sakit, musafir, haid';

  @override
  String get fastStatusQada => 'Puasa ganti';

  @override
  String get fastStatusNone => 'Belum dicatat';

  @override
  String get qadaTitle => 'Puasa ganti';

  @override
  String qadaOwed(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari puasa untuk diganti',
      zero: 'Tiada puasa untuk diganti',
    );
    return '$_temp0';
  }

  @override
  String get qadaLogToday => 'Catat puasa ganti hari ini';

  @override
  String get qadaUndoToday => 'Padam puasa ganti hari ini';

  @override
  String get sahurReminder => 'Peringatan sahur';

  @override
  String get sahurReminderSubtitle =>
      'Setiap hari Ramadan, sebelum imsak, dengan bunyi imsak';

  @override
  String get notifSahurTitle => 'Masa untuk bersahur';

  @override
  String notifSahur(Object day, Object time) {
    return '$day Ramadan. Imsak pada pukul $time.';
  }

  @override
  String get zakat => 'Kalkulator zakat';

  @override
  String get zakatSubtitle => 'Zakat harta dan zakat fitrah';

  @override
  String get zakatMaal => 'Harta';

  @override
  String get zakatFitrah => 'Fitrah';

  @override
  String get zakatMaalHint =>
      'Masukkan harta yang anda miliki hari ini. Zakat harta wajib apabila harta cukup nisab dan telah dimiliki selama setahun Hijrah (haul).';

  @override
  String get zakatGoldPrice => 'Harga emas segram';

  @override
  String zakatNisab(Object amount, Object grams) {
    return 'Nisab ($grams g emas): $amount';
  }

  @override
  String get zakatWealth => 'Harta';

  @override
  String get zakatCash => 'Wang tunai dan simpanan';

  @override
  String get zakatGold => 'Emas dan perak';

  @override
  String get zakatInvestments => 'Pelaburan dan saham';

  @override
  String get zakatTradeGoods => 'Barang perniagaan';

  @override
  String get zakatReceivables => 'Hutang orang kepada anda';

  @override
  String get zakatDebtsTitle => 'Hutang';

  @override
  String get zakatDebts => 'Hutang yang perlu dibayar sekarang';

  @override
  String zakatNetWealth(Object amount) {
    return 'Harta bersih: $amount';
  }

  @override
  String get zakatMaalDue => 'Zakat harta (2.5%)';

  @override
  String get zakatNeedsGoldPrice => 'Masukkan harga emas untuk mengira nisab.';

  @override
  String get zakatBelowNisab =>
      'Harta anda belum cukup nisab, jadi tiada zakat harta yang wajib.';

  @override
  String get zakatFitrahHint =>
      'Zakat fitrah dibayar bagi setiap ahli keluarga sebelum solat sunat Aidilfitri: 2.5 kg makanan asasi seorang, atau nilainya seperti yang ditetapkan oleh pihak zakat negeri anda.';

  @override
  String get zakatPeople => 'Bilangan orang';

  @override
  String get zakatFitrahPerPerson => 'Kadar seorang';

  @override
  String get zakatFitrahDue => 'Zakat fitrah';

  @override
  String zakatFitrahInKind(Object kg) {
    return 'Atau $kg kg makanan asasi';
  }

  @override
  String get zakatPrivacyNote =>
      'Jumlah yang anda masukkan hanya ada pada skrin ini dan tidak disimpan.';

  @override
  String get zakatFetchGoldPrice => 'Gunakan harga emas semasa';

  @override
  String get zakatFetchingGoldPrice => 'Mengambil harga emas…';

  @override
  String get zakatGoldFetchFailed =>
      'Tidak dapat mengambil harga emas. Semak sambungan atau masukkan sendiri.';

  @override
  String zakatGoldFetchedAt(String currency, String date) {
    return 'Harga spot emas ($currency) via goldprice.dev · $date';
  }

  @override
  String get appTour => 'Panduan aplikasi';

  @override
  String get tourSubtitle => 'Kenali Bedug dan ciri utamanya.';

  @override
  String get tourWelcomeTitle => 'Selamat datang ke Bedug';

  @override
  String get tourWelcomeBody =>
      'Teman untuk solat dan ibadah harian. Gunakan empat tab untuk mencari waktu solat, alat ibadah, al-Quran dan Tetapan. Panduan ringkas ini membantu anda bermula.';

  @override
  String get tourPrayerBody =>
      'Lihat waktu solat hari ini dan kira detik ke solat seterusnya. Layari tarikh lain dan kalendar Hijrah. Dalam Tetapan, gunakan lokasi anda atau pilih bandar, kemudian semak kaedah pengiraan dan pilihan pemberitahuan.';

  @override
  String get tourWorshipBody =>
      'Buka Ibadah untuk arah kiblat, zikir, doa harian dan Asmaul Husna. Ketik kad zikir untuk mengira bacaan dan tekan lama untuk menetapkan semula. Kalkulator zakat juga tersedia di sini.';

  @override
  String get tourQuranBody =>
      'Layari surah atau juzuk, atau kembali ke penanda buku. Baca di luar talian dengan terjemahan, laraskan saiz teks dan beralih ke mod halaman. Gunakan perancang khatam untuk menetapkan sasaran dan tandakan ayat yang telah dibaca.';

  @override
  String get tourSettingsBody =>
      'Pilih bahasa, penampilan, bandar, kaedah pengiraan solat dan peringatan dalam Tetapan. Anda juga boleh melaraskan kalendar Hijrah dan gaya widget skrin utama. Buka semula Panduan aplikasi di sini pada bila-bila masa.';

  @override
  String get tourSkip => 'Langkau panduan';

  @override
  String get tourBack => 'Kembali';

  @override
  String get tourNext => 'Seterusnya';

  @override
  String get tourStart => 'Mula menggunakan Bedug';

  @override
  String tourProgress(int current, int total) {
    return 'Langkah $current daripada $total';
  }

  @override
  String get permissionLocationTitle => 'Gunakan lokasi anda?';

  @override
  String get permissionLocationBody =>
      'Bedug menggunakan lokasi anda untuk mengira waktu solat dan arah kiblat. Teruskan ke permintaan kebenaran sistem, atau pilih bandar dalam Tetapan.';

  @override
  String get permissionNotificationBody =>
      'Bedug boleh menghantar pemberitahuan solat dan peringatan pilihan anda. Teruskan ke permintaan kebenaran sistem. Anda boleh terus menggunakan aplikasi tanpa pemberitahuan dan mengaktifkannya kemudian dalam Tetapan.';

  @override
  String get permissionAlarmBody =>
      'Android memerlukan akses khas untuk menghantar pemberitahuan solat tepat pada waktunya. Teruskan ke tetapan sistem untuk menyemak akses ini. Tanpanya, pemberitahuan mungkin lewat.';

  @override
  String get permissionNotNow => 'Bukan sekarang';

  @override
  String get permissionContinue => 'Teruskan';

  @override
  String get guideNavigation =>
      'Tab ini membuka waktu solat, Ibadah, al-Quran, Kalendar dan Tetapan. Mari kenali kawalan utamanya.';

  @override
  String get guideCalendar =>
      'Semak kalendar Hijrah di sini. Ketik hari untuk melihat peristiwa, puasa sunat dan status Ramadan.';

  @override
  String get guideQibla =>
      'Kompas ini menunjukkan arah kiblat. Putar telefon sehingga arahnya sejajar.';

  @override
  String get guideDzikir =>
      'Buka koleksi zikir di sini. Semasa membaca, ketik kad untuk mengira bacaan dan tekan lama untuk menetapkan semula.';

  @override
  String get guideFasting =>
      'Catat hari puasa dan pantau puasa yang perlu diqada di sini.';

  @override
  String get guideQuranPlan =>
      'Tetapkan sasaran khatam di sini. Tandakan ayat yang telah dibaca untuk mengemas kini kemajuan.';

  @override
  String get guideQuranBrowse =>
      'Beralih antara surah, juzuk dan penanda buku di sini, kemudian pilih bahagian untuk dibaca.';

  @override
  String get guideCalculation =>
      'Pilih kaedah pengiraan solat yang digunakan di kawasan anda di sini.';

  @override
  String get guideNotifications =>
      'Pilih pemberitahuan solat dan peringatan di sini. Kebenaran sistem hanya diminta selepas anda bersetuju dengan penjelasannya.';

  @override
  String get guideLocation =>
      'Gunakan lokasi automatik, atau matikannya dan pilih bandar pada baris di bawah.';

  @override
  String get guideLanguage =>
      'Tukar bahasa aplikasi di sini. Bahasa Arab juga menukar susun atur dari kanan ke kiri.';

  @override
  String get guideReplay =>
      'Buka Panduan aplikasi di sini pada bila-bila masa untuk mengenali semula kawalan ini.';

  @override
  String get tourDone => 'Selesai';

  @override
  String get nearbyMosques => 'Masjid berdekatan';

  @override
  String get nearbyMosquesSubtitle => 'Tempat ibadah di sekitar anda';

  @override
  String get nearbyMosquesEmpty =>
      'Tiada masjid dalam jejari kira-kira 2 km. Liputan OpenStreetMap lebih nipis di sesetengah kawasan.';

  @override
  String get nearbyMosquesError =>
      'Tidak dapat memuatkan masjid berdekatan. Semak sambungan anda dan cuba lagi.';

  @override
  String get nearbyMosquesNeedLocation =>
      'Tetapkan lokasi solat dahulu supaya Bedug tahu di mana hendak mencari.';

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
      'Data peta © penyumbang OpenStreetMap (ODbL)';
}
