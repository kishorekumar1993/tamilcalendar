import 'app_constants.dart';

/// Bilingual UI strings (Tamil / English) for the application.
class AppStrings {
  AppStrings(this.lang);

  final AppLanguage lang;

  bool get isTamil => lang == AppLanguage.tamil;

  String get appTitle => isTamil ? 'தமிழ் பஞ்சாங்கம்' : 'Tamil Panchangam';
  String get appSubtitle => isTamil
      ? 'தமிழ்நாடு • தினசரி பஞ்சாங்கம்'
      : 'Tamil Nadu • Daily Panchangam';
  String get homeTab => isTamil ? 'முகப்பு' : 'Home';
  String get calendarTab => isTamil ? 'நாள்காட்டி' : 'Calendar';
  String get calendarTitle => isTamil ? 'தமிழ் நாள்காட்டி' : 'Tamil Calendar';
  String get calendarSubtitle =>
      isTamil ? 'தமிழ்நாடு • 2026–2028' : 'Tamil Nadu • 2026–2028';
  String get panchangamTab => isTamil ? 'பஞ்சாங்கம்' : 'Panchangam';
  String get panchangamTitle =>
      isTamil ? 'முழு பஞ்சாங்கம்' : 'Detailed Panchangam';
  String get panchangamSubtitle => isTamil
      ? 'திதி • நட்சத்திரம் • யோகம் • கரணம்'
      : 'Tithi • Nakshatram • Yogam • Karana';
  String get festivalsTab => isTamil ? 'விழாக்கள்' : 'Festivals';
  String get festivalsTitle =>
      isTamil ? 'விழாக்கள் & விரதங்கள்' : 'Festivals & Observances';
  String get festivalsSubtitle => isTamil
      ? '2026–2028 தமிழ்நாடு விசேஷ நாட்கள்'
      : '2026–2028 Tamil Nadu Observances';
  String get muhurthamTab => isTamil ? 'முகூர்த்தம்' : 'Muhurtham';
  String get muhurthamTitle =>
      isTamil ? 'முகூர்த்தம் & நேரங்கள்' : 'Muhurtham & Timings';
  String get muhurthamSubtitle =>
      isTamil ? 'சுப & அசுப நேரங்கள்' : 'Auspicious & Inauspicious Windows';
  String get settingsTab => isTamil ? 'அமைப்புகள்' : 'Settings';
  String get moreTab => isTamil ? 'மேலும்' : 'More';
  String get moreTitle => isTamil ? 'மேலும் சேவைகள்' : 'More & Tools';
  String get moreSubtitle => isTamil
      ? 'முகூர்த்தம் • திருக்குறள் • நினைவூட்டல் • கருவிகள்'
      : 'Muhurtham • Thirukkural • Reminders • Tools';
  String get spiritualTitle =>
      isTamil ? 'தினசரி ஆன்மீகம்' : 'Daily Spiritual';
  String get spiritualSubtitle => isTamil
      ? 'திருக்குறள் • சிந்தனை • ஸ்லோகம்'
      : 'Thirukkural • Thought • Slokam';
  String get remindersTitle =>
      isTamil ? 'தனிப்பட்ட நினைவூட்டல்' : 'Personal Reminders';
  String get remindersSubtitle => isTamil
      ? 'பிறந்தநாள் • திருமண நாள் • திதி நினைவூட்டல்'
      : 'Birthdays • Anniversaries • Thithi';
  String get toolsTitle =>
      isTamil ? 'பஞ்சாங்க கருவிகள்' : 'Date & Time Tools';
  String get toolsSubtitle => isTamil
      ? 'தமிழ் தேதி மாற்றி • வயது • நாழிகை'
      : 'Date Converter • Age • Nazhigai';
  String get nallaNeram => isTamil ? 'நல்ல நேரம்' : 'Nalla Neram';
  String get gowriNallaNeram =>
      isTamil ? 'கௌரி நல்ல நேரம்' : 'Gowri Nalla Neram';
  String get durMuhurtham => isTamil ? 'துர்முகூர்த்தம்' : 'Dur Muhurtham';
  String get varjyam => isTamil ? 'வர்ஜ்யம்' : 'Varjyam';
  String get shoolam => isTamil ? 'சூலம்' : 'Shoolam';
  String get settingsSubtitle => isTamil
      ? 'மொழி • தோற்றம் • அறிவிப்புகள்'
      : 'Language • Theme • Notifications';

  String get today => isTamil ? 'இன்று' : 'Today';
  String get tithi => isTamil ? 'திதி' : 'Tithi';
  String get nakshatram => isTamil ? 'நட்சத்திரம்' : 'Nakshatram';
  String get nakshatraPada => isTamil ? 'நட்சத்திர பாதம்' : 'Nakshatra Pada';
  String get yogam => isTamil ? 'யோகம்' : 'Yogam';
  String get karanam => isTamil ? 'கரணம்' : 'Karanam';
  String get pada => isTamil ? 'பாதம்' : 'Pada';
  String get moonRasi => isTamil ? 'சந்திர ராசி' : 'Moon Rasi';
  String get sunRasi => isTamil ? 'சூரிய ராசி' : 'Sun Rasi';
  String get amirthadiYogam => isTamil ? 'அமிர்தாதி யோகம்' : 'Amirthadi Yogam';
  String get chandrashtamam => isTamil ? 'சந்திராஷ்டமம்' : 'Chandrashtama Rasi';

  String get celestialTimings =>
      isTamil ? 'சூரிய & சந்திர உதயம்' : 'Sun & Moon Timings';
  String get sunrise => isTamil ? 'சூரிய உதயம்' : 'Sunrise';
  String get sunset => isTamil ? 'சூரிய அஸ்தமனம்' : 'Sunset';
  String get moonrise => isTamil ? 'சந்திர உதயம்' : 'Moonrise';
  String get moonset => isTamil ? 'சந்திர அஸ்தமனம்' : 'Moonset';

  String get dailyTimings =>
      isTamil ? 'இன்றைய நேரங்கள்' : 'Auspicious & Inauspicious Timings';
  String get rahuKalam => isTamil ? 'ராகு காலம்' : 'Rahu Kalam';
  String get yamagandam => isTamil ? 'எமகண்டம்' : 'Yamagandam';
  String get kuligai => isTamil ? 'குளிகை' : 'Kuligai';
  String get abhijitMuhurtham =>
      isTamil ? 'அபிஜித் முகூர்த்தம்' : 'Abhijit Muhurtham';
  String get brahmaMuhurtham =>
      isTamil ? 'பிரம்ம முகூர்த்தம்' : 'Brahma Muhurtham';
  String get auspicious => isTamil ? 'சுப நேரம்' : 'Auspicious';
  String get inauspicious => isTamil ? 'அசுப நேரம்' : 'Inauspicious';

  String get todaysObservances =>
      isTamil ? 'இன்றைய விசேஷம்' : "Today's Observances";
  String get upcomingFestivals =>
      isTamil ? 'அடுத்த விசேஷங்கள்' : 'Upcoming Festivals';
  String get viewFullPanchangam =>
      isTamil ? 'முழு பஞ்சாங்கம் காண்க' : 'View Full Panchangam';
  String get viewMuhurtham =>
      isTamil ? 'முகூர்த்த நேரங்கள்' : 'Muhurtham & Timings';
  String get transitionsTimeline =>
      isTamil ? 'தினசரி மாற்றங்கள்' : 'Daily Transitions Timeline';
  String get planetarySummary =>
      isTamil ? 'ராசி & யோக விவரம்' : 'Rasi & Yoga Details';
  String get noDataForDate => isTamil
      ? 'இந்த தேதிக்கு பஞ்சாங்கத் தகவல் இல்லை'
      : 'No Panchangam data available for this date';

  // Calendar & Festivals screens
  String get pournami => isTamil ? 'பௌர்ணமி' : 'Pournami';
  String get amavasai => isTamil ? 'அமாவாசை' : 'Amavasai';
  String get ekadashi => isTamil ? 'ஏகாதசி' : 'Ekadashi';
  String get pradosham => isTamil ? 'பிரதோஷம்' : 'Pradosham';
  String get majorFestivals =>
      isTamil ? 'முக்கிய விழாக்கள்' : 'Major Festivals';
  String get nationalHolidays =>
      isTamil ? 'தேசிய விடுமுறை' : 'National Holidays';
  String get govtHolidays =>
      isTamil ? 'அரசு விடுமுறை' : 'TN Govt Holidays';
  String get religiousFestivals =>
      isTamil ? 'மத & கலாச்சார விழாக்கள்' : 'Religious Festivals';
  String get vrathamDays => isTamil ? 'விரத நாட்கள்' : 'Vratham & Observances';
  String get monthFestivals =>
      isTamil ? 'இம்மாத விழாக்கள் & விரதங்கள்' : 'This Month Festivals & Vratham';
  String get allFestivals => isTamil ? 'அனைத்தும்' : 'All';
  String get upcomingOnly => isTamil ? 'வரவிருக்கும்' : 'Upcoming';
  String get viewDayPanchangam =>
      isTamil ? 'இந்நாளின் பஞ்சாங்கம் காண்க' : 'View Day Panchangam';

  // Settings screen
  String get language => isTamil ? 'மொழி' : 'Language';
  String get defaultLocation => isTamil ? 'இடம்' : 'Default Location';
  String get theme => isTamil ? 'தோற்றம்' : 'Theme';
  String get notifications => isTamil ? 'அறிவிப்புகள்' : 'Notifications';
  String get aboutApp => isTamil ? 'செயலி பற்றி' : 'About Application';
  String get databaseVersion => isTamil ? 'தரவுத்தள பதிப்பு' : 'Database Version';
}
