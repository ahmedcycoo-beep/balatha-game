import 'dart:math';

class ZaghloulLines {
  static final Random _rng = Random();

  static const List<String> start = [
    'يلا يا بطل، ولّع اللوحة!',
    'صباح الفل، ورّيني الشغل!',
    'أهلاً بيك يا معلم، جاهز؟',
    'بسم الله ونكسّر الريكورد!',
  ];

  static const List<String> place = [
    'الله ينوّر!',
    'مظبوطة على الشعرة!',
    'إيدك تتلف في حرير!',
    'تماااام كده!',
    'حلوة أوي دي!',
  ];

  static const List<String> clear1 = [
    'يا سيدي على الحلاوة!',
    'قشطة عليك يا نجم!',
    'تسلم إيدك يا معلم!',
    'فجّرتها صح!',
    'يا سلام عليك!',
  ];

  static const List<String> clearMulti = [
    'إيه العظمة دي؟!',
    'يا واد يا جامد!',
    'شغل فنادق خمس نجوم!',
    'طخ طخ طخ! كسّرتها!',
    'الله أكبر عليك!',
  ];

  static const List<String> combo = [
    'شعللها يا معلم!!',
    'كومبو نار يا حبيبي!',
    'إنت مش طبيعي النهاردة!',
    'اربط حزام الأمان، مولّعها!',
    'على الهادي يا زبادي!',
  ];

  static const List<String> fever = [
    'وضع الشعللة!! نقاط ×2!',
    'محدش قدّك يا وحش!',
    'النار قادت يا ريس!',
  ];

  static const List<String> perfectBoard = [
    'اللوحة لمعت! +500 هدية!',
    'يا برنس، نظّفتها عالآخر!',
  ];

  static const List<String> worried = [
    'خد بالك يا نجم، الزنقة قربت!',
    'فكّر بالهداوة قبل ما تحطها!',
    'جرب الشاكوش لو اتزنقت!',
    'المكان ضاق شوية يا معلم!',
  ];

  static const List<String> hammer = [
    'اضرب بشاكوش زغلول!',
    'تك! ولا كأنها كانت موجودة!',
  ];

  static const List<String> shuffle = [
    'خدلك طقم طازة من الفرن!',
    'بدّلناهم على مزاجك!',
  ];

  static const List<String> bomb = [
    'بووووم! الصف كله طار!',
    'صاروخ أرض-صف!',
  ];

  static const List<String> newRecord = [
    'كسرنا الريكورد! يا عسل!',
    'رقم قياسي جديد يا بطل!',
  ];

  static const List<String> gameOver = [
    'ولا يهمك، جولة كمان وتكسّرها!',
    'لعب حلو أوي! تعال نعيدها!',
    'قريبة أوي من الريكورد!',
  ];

  static String pick(List<String> list) => list[_rng.nextInt(list.length)];
}
