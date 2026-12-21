class GiftStrings {
  GiftStrings._();

  static const catalog = 'Gift Catalog';
  static String typesCount(int n) => n == 1 ? '1 gift type' : '$n gift types';
  static String givenTimes(int n) => n == 1 ? 'Given 1 time' : 'Given $n times';
  static const emptyCatalog = 'No gift types yet. Add the first one.';
  static const newGift = 'New gift type';
  static const giftName = 'Gift name';
  static const giftNameHint = 'e.g. Prayer beads';
  static const add = 'Add';
  static const added = 'Gift type added';
  static const giveGift = 'Give Gift';
  static const chooseGift = 'Choose a gift';
  static const pickOne = 'Pick one';
  static const date = 'Date';
  static String giving(String gift, String name) => 'Giving $gift to $name';
  static String lastSurah(String surah) => 'Last: Surah $surah';
  static const given = 'Gift given';
  static const noGifts = 'No gifts yet.';
  static String fromTeacher(String name) => 'From $name';
  static String givenBy(String name) => 'Given by $name';
}
