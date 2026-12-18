/// Category in `muhurtham_categories` (Marriage, Housewarming, Engagement, etc.).
class MuhurthamCategoryModel {
  const MuhurthamCategoryModel({
    required this.slug,
    required this.nameEn,
    required this.nameTa,
    required this.tradition,
    required this.descriptionEn,
    required this.descriptionTa,
  });

  final String slug;
  final String nameEn;
  final String nameTa;
  final String tradition;
  final String descriptionEn;
  final String descriptionTa;

  factory MuhurthamCategoryModel.fromMap(Map<String, Object?> map) {
    return MuhurthamCategoryModel(
      slug: map['slug'] as String,
      nameEn: map['name_en'] as String,
      nameTa: map['name_ta'] as String,
      tradition: map['tradition'] as String,
      descriptionEn: map['description_en'] as String,
      descriptionTa: map['description_ta'] as String,
    );
  }
}

/// Auspicious date in `muhurtham_dates` joined with `daily_panchangam` details.
class MuhurthamDateModel {
  const MuhurthamDateModel({
    required this.id,
    required this.categorySlug,
    required this.date,
    required this.tradition,
    required this.reasonEn,
    required this.reasonTa,
    required this.source,
    this.weekdayTamil,
    this.tamilMonthName,
    this.tamilDay,
    this.nakshatraName,
    this.tithiName,
    this.tithiPaksha,
    this.rahuKalamStart,
    this.rahuKalamEnd,
    this.abhijitStart,
    this.abhijitEnd,
  });

  final int id;
  final String categorySlug;
  final String date;
  final String tradition;
  final String reasonEn;
  final String reasonTa;
  final String source;
  final String? weekdayTamil;
  final String? tamilMonthName;
  final int? tamilDay;
  final String? nakshatraName;
  final String? tithiName;
  final String? tithiPaksha;
  final String? rahuKalamStart;
  final String? rahuKalamEnd;
  final String? abhijitStart;
  final String? abhijitEnd;

  factory MuhurthamDateModel.fromMap(Map<String, Object?> map) {
    return MuhurthamDateModel(
      id: (map['id'] as num).toInt(),
      categorySlug: map['category_slug'] as String,
      date: map['date'] as String,
      tradition: map['tradition'] as String,
      reasonEn: map['reason_en'] as String,
      reasonTa: map['reason_ta'] as String,
      source: map['source'] as String,
      weekdayTamil: map['weekday_tamil'] as String?,
      tamilMonthName: map['tamil_month_name'] as String?,
      tamilDay: (map['tamil_day'] as num?)?.toInt(),
      nakshatraName: map['nakshatra_name'] as String?,
      tithiName: map['tithi_name'] as String?,
      tithiPaksha: map['tithi_paksha'] as String?,
      rahuKalamStart: map['rahu_kalam_start'] as String?,
      rahuKalamEnd: map['rahu_kalam_end'] as String?,
      abhijitStart: map['abhijit_start'] as String?,
      abhijitEnd: map['abhijit_end'] as String?,
    );
  }
}
