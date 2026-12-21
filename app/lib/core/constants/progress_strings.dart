class ProgressStrings {
  ProgressStrings._();

  static const title = 'Add Progress';
  static const surah = 'Surah *';
  static const fromVerse = 'From verse *';
  static const toVerse = 'To verse *';
  static const date = 'Date *';
  static const evaluation = 'Evaluation';
  static const notes = 'Notes';
  static const optional = 'optional';
  static const notesLabel = 'Notes (optional)';
  static const chooseSurah = 'Choose a Surah';
  static const searchSurahs = 'Search 114 Surahs';
  static const allSurahs = 'All 114';
  static const juzAmma = 'Juz Amma';
  static const juzTabarak = 'Juz Tabarak';
  static const verses = 'verses';
  static const weak = 'Weak';
  static const good = 'Good';
  static const veryGood = 'Very good';
  static const excellent = 'Excellent';
  static const saveRecord = 'Save Record';
  static const progressSaved = 'Progress saved';
  static const notesHint = 'e.g. Needs to review verses 8 to 10';
  static const onlyVerses = 'This surah has only %s verses';
  static const selectSurah = 'Choose a surah';
  static const invalidRange =
      'The ending verse must not be before the starting verse';
  static const notesTooLong = 'Use 200 characters or fewer';

  static String verseCount(int count) => '$count $verses';
  static String onlyVerseCount(int count) =>
      onlyVerses.replaceFirst('%s', '$count');
  static String surahDisplay(String name, int count) =>
      '$name (${verseCount(count)})';
}
