/// Arabic counts do not take a simple plural. These helpers return the phrase
/// an Arabic reader expects for a given number, instead of "1 ترجمة" or
/// "4 ترجمة".
library;

/// "4 ترجمات محفوظة" and friends, for headings.
String savedTranslationsLabel(int count) {
  if (count == 0) return 'مفيش ترجمات محفوظة';
  if (count == 1) return 'ترجمة واحدة محفوظة';
  if (count == 2) return 'ترجمتان محفوظتان';
  if (count >= 3 && count <= 10) return '$count ترجمات محفوظة';
  return '$count ترجمة محفوظة';
}

/// The bare count, for a row that already has its own trailing words.
String translationCountLabel(int count) {
  if (count == 0) return 'مفيش حاجة محفوظة';
  if (count == 1) return 'ترجمة واحدة';
  if (count == 2) return 'ترجمتان';
  if (count >= 3 && count <= 10) return '$count ترجمات';
  return '$count ترجمة';
}
