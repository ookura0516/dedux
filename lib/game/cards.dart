/// カードのカテゴリ。解（ケースファイル）は各カテゴリから1枚ずつ。
enum CardCategory { suspect, place, method }

extension CardCategoryLabel on CardCategory {
  String get label {
    switch (this) {
      case CardCategory.suspect:
        return '容疑者';
      case CardCategory.place:
        return '場所';
      case CardCategory.method:
        return '手段';
    }
  }

  String get glyph {
    switch (this) {
      case CardCategory.suspect:
        return '🕵';
      case CardCategory.place:
        return '🏛';
      case CardCategory.method:
        return '🗡';
    }
  }
}

class GameCard {
  final int id;
  final CardCategory category;
  final String name;
  final String tag; // 短い識別子（ノート用）

  const GameCard(this.id, this.category, this.name, this.tag);
}

/// 18枚の固定カタログ。id はカテゴリ順（容疑者0-5 / 場所6-11 / 手段12-17）。
/// 全てオリジナル名称。既存作品の商標・キャラクターは不使用。
const List<GameCard> kCatalog = [
  // 容疑者（color-coded の伝統に倣ったオリジナル人物）
  GameCard(0, CardCategory.suspect, '黒鉄卿', '黒'),
  GameCard(1, CardCategory.suspect, '緋色夫人', '緋'),
  GameCard(2, CardCategory.suspect, '翠玉博士', '翠'),
  GameCard(3, CardCategory.suspect, '紺野提督', '紺'),
  GameCard(4, CardCategory.suspect, '金城令嬢', '金'),
  GameCard(5, CardCategory.suspect, '灰島記者', '灰'),
  // 場所（洋館の部屋）
  GameCard(6, CardCategory.place, '大広間', '広'),
  GameCard(7, CardCategory.place, '書斎', '書'),
  GameCard(8, CardCategory.place, '温室', '温'),
  GameCard(9, CardCategory.place, '地下貯蔵庫', '蔵'),
  GameCard(10, CardCategory.place, '屋根裏部屋', '屋'),
  GameCard(11, CardCategory.place, '厨房', '厨'),
  // 手段（凶器）
  GameCard(12, CardCategory.method, '重い燭台', '燭'),
  GameCard(13, CardCategory.method, '毒入り紅茶', '毒'),
  GameCard(14, CardCategory.method, '古びた拳銃', '銃'),
  GameCard(15, CardCategory.method, '絹のスカーフ', '絹'),
  GameCard(16, CardCategory.method, '大理石の文鎮', '文'),
  GameCard(17, CardCategory.method, '仕掛け時計', '時'),
];

const int kNumCards = 18;

List<GameCard> cardsOf(CardCategory c) =>
    kCatalog.where((g) => g.category == c).toList();

const List<CardCategory> kCategories = [
  CardCategory.suspect,
  CardCategory.place,
  CardCategory.method,
];

GameCard cardById(int id) => kCatalog[id];
