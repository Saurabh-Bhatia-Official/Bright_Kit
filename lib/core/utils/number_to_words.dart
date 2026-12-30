/// Converts numbers to words in English (Indian Lakh/Crore & International),
/// Hindi (हिन्दी), and Marathi (मराठी).
class NumberToWords {
  NumberToWords._();

  static const _enOnes = [
    '',
    'One',
    'Two',
    'Three',
    'Four',
    'Five',
    'Six',
    'Seven',
    'Eight',
    'Nine',
    'Ten',
    'Eleven',
    'Twelve',
    'Thirteen',
    'Fourteen',
    'Fifteen',
    'Sixteen',
    'Seventeen',
    'Eighteen',
    'Nineteen',
  ];

  static const _enTens = [
    '',
    '',
    'Twenty',
    'Thirty',
    'Forty',
    'Fifty',
    'Sixty',
    'Seventy',
    'Eighty',
    'Ninety',
  ];

  static String toEnglishIndian(int number) {
    if (number == 0) return 'Zero';
    if (number < 0) return 'Minus ${toEnglishIndian(-number)}';
    final parts = <String>[];
    final crore = number ~/ 10000000;
    var rem = number % 10000000;
    final lakh = rem ~/ 100000;
    rem %= 100000;
    final thousand = rem ~/ 1000;
    rem %= 1000;
    final hundred = rem ~/ 100;
    final last = rem % 100;

    if (crore > 0) parts.add('${toEnglishIndian(crore)} Crore');
    if (lakh > 0) parts.add('${_enUnder100(lakh)} Lakh');
    if (thousand > 0) parts.add('${_enUnder100(thousand)} Thousand');
    if (hundred > 0) parts.add('${_enOnes[hundred]} Hundred');
    if (last > 0) {
      if (parts.isNotEmpty) parts.add('and');
      parts.add(_enUnder100(last));
    }
    return parts.join(' ').trim();
  }

  static String toEnglishInternational(int number) {
    if (number == 0) return 'Zero';
    if (number < 0) return 'Minus ${toEnglishInternational(-number)}';
    final scales = ['', 'Thousand', 'Million', 'Billion', 'Trillion'];
    var n = number;
    var scaleIdx = 0;
    final parts = <String>[];
    while (n > 0 && scaleIdx < scales.length) {
      final chunk = n % 1000;
      if (chunk > 0) {
        final words = _enUnder1000(chunk);
        final scale = scales[scaleIdx];
        parts.insert(0, scale.isEmpty ? words : '$words $scale');
      }
      n ~/= 1000;
      scaleIdx++;
    }
    return parts.join(' ').trim();
  }

  static String _enUnder100(int n) {
    if (n < 20) return _enOnes[n];
    final ten = _enTens[n ~/ 10];
    final one = _enOnes[n % 10];
    return one.isEmpty ? ten : '$ten $one';
  }

  static String _enUnder1000(int n) {
    final h = n ~/ 100;
    final r = n % 100;
    if (h == 0) return _enUnder100(r);
    if (r == 0) return '${_enOnes[h]} Hundred';
    return '${_enOnes[h]} Hundred ${_enUnder100(r)}';
  }

  static String toHindi(int number) {
    if (number == 0) return 'शून्य';
    if (number < 0) return 'ऋण ${toHindi(-number)}';
    final parts = <String>[];
    final crore = number ~/ 10000000;
    var rem = number % 10000000;
    final lakh = rem ~/ 100000;
    rem %= 100000;
    final thousand = rem ~/ 1000;
    rem %= 1000;
    final hundred = rem ~/ 100;
    final last = rem % 100;

    if (crore > 0) parts.add('${toHindi(crore)} करोड़');
    if (lakh > 0) parts.add('${_hi0to99[lakh]} लाख');
    if (thousand > 0) parts.add('${_hi0to99[thousand]} हज़ार');
    if (hundred > 0) parts.add('${_hi0to99[hundred]} सौ');
    if (last > 0) parts.add(_hi0to99[last]);
    return parts.join(' ').trim();
  }

  static String toMarathi(int number) {
    if (number == 0) return 'शून्य';
    if (number < 0) return 'उणे ${toMarathi(-number)}';
    final parts = <String>[];
    final crore = number ~/ 10000000;
    var rem = number % 10000000;
    final lakh = rem ~/ 100000;
    rem %= 100000;
    final thousand = rem ~/ 1000;
    rem %= 1000;
    final hundred = rem ~/ 100;
    final last = rem % 100;

    if (crore > 0) parts.add('${toMarathi(crore)} कोटी');
    if (lakh > 0) parts.add('${_mr0to99[lakh]} लाख');
    if (thousand > 0) parts.add('${_mr0to99[thousand]} हजार');
    if (hundred > 0) parts.add('${_mr0to99[hundred]} शे');
    if (last > 0) parts.add(_mr0to99[last]);
    return parts.join(' ').trim();
  }

  static const _hi0to99 = [
    'शून्य', 'एक', 'दो', 'तीन', 'चार', 'पाँच', 'छह', 'सात', 'आठ', 'नौ',
    'दस', 'ग्यारह', 'बारह', 'तेरह', 'चौदह', 'पंद्रह', 'सोलह', 'सत्रह', 'अठारह', 'उन्नीस',
    'बीस', 'इक्कीस', 'बाईस', 'तेईस', 'चौबीस', 'पच्चीस', 'छब्बीस', 'सत्ताईस', 'अट्ठाईस', 'उनतीस',
    'तीस', 'इकतीस', 'बत्तीस', 'तैंतीस', 'चौंतीस', 'पैंतीस', 'छत्तीस', 'सैंतीस', 'अड़तीस', 'उनतालीस',
    'चालीस', 'इकतालीस', 'बयालीस', 'तैंतालीस', 'चवालीस', 'पैंतालीस', 'छियालीस', 'सैंतालीस', 'अड़तालीस', 'उनचास',
    'पचास', 'इक्यावन', 'बावन', 'तिरेपन', 'चौवन', 'पचपन', 'छप्पन', 'सत्तावन', 'अट्ठावन', 'उनसठ',
    'साठ', 'इकसठ', 'बासठ', 'तिरेसठ', 'चौंसठ', 'पैंसठ', 'छियासठ', 'सड़सठ', 'अड़सठ', 'उनहत्तर',
    'सत्तर', 'इकहत्तर', 'बहत्तर', 'तिहत्तर', 'चौहत्तर', 'पचहत्तर', 'छिहत्तर', 'सतहत्तर', 'अठहत्तर', 'उनासी',
    'अस्सी', 'इक्यासी', 'बयासी', 'तिरासी', 'चौरासी', 'पचासी', 'छियासी', 'सत्तासी', 'अट्ठासी', 'नवासी',
    'नब्बे', 'इक्यानवे', 'बानवे', 'तिरानवे', 'चौरानवे', 'पचानवे', 'छियानवे', 'सत्तानवे', 'अट्ठानवे', 'निन्यानवे',
  ];

  static const _mr0to99 = [
    'शून्य', 'एक', 'दोन', 'तीन', 'चार', 'पाच', 'सहा', 'सात', 'आठ', 'नऊ',
    'दहा', 'अकरा', 'बारा', 'तेरा', 'चौदा', 'पंधरा', 'सोळा', 'सतरा', 'अठरा', 'एकोणीस',
    'वीस', 'एकवीस', 'बावीस', 'तेवीस', 'चोवीस', 'पंचवीस', 'सव्वीस', 'सत्तावीस', 'अठ्ठावीस', 'एकोणतीस',
    'तीस', 'एकतीस', 'बत्तीस', 'तेहतीस', 'चौतीस', 'पस्तीस', 'छत्तीस', 'सदतीस', 'अडतीस', 'एकोणचाळीस',
    'चाळीस', 'एक्केचाळीस', 'बेचाळीस', 'त्रेचाळीस', 'चव्वेचाळीस', 'पंचेचाळीस', 'शेहेचाळीस', 'सत्तेचाळीस', 'अठ्ठेचाळीस', 'एकोणपन्नास',
    'पन्नास', 'एक्कावन्न', 'बावन्न', 'त्रेपन्न', 'चोपन्न', 'पंचावन्न', 'छप्पन्न', 'सत्तावन्न', 'अठ्ठावन्न', 'एकोणसाठ',
    'साठ', 'एकसष्ठ', 'बासष्ठ', 'त्रेसष्ठ', 'चौसष्ठ', 'पासष्ठ', 'सहासष्ठ', 'सदुसष्ठ', 'अडुसष्ठ', 'एकोणसत्तर',
    'सत्तर', 'एक्काहत्तर', 'बाहत्तर', 'त्र्याहत्तर', 'चौऱ्याहत्तर', 'पंच्याहत्तर', 'शहात्तर', 'सत्याहत्तर', 'अठ्ठ्याहत्तर', 'एकोणऐंशी',
    'ऐंशी', 'एक्क्याऐंशी', 'ब्याऐंशी', 'त्र्याऐंशी', 'चौऱ्याऐंशी', 'पंच्याऐंशी', 'शहाऐंशी', 'सत्याऐंशी', 'अठ्ठ्याऐंशी', 'एकोणनव्वद',
    'नव्वद', 'एक्क्याण्णव', 'ब्याण्णव', 'त्र्याण्णव', 'चौऱ्याण्णव', 'पंच्याण्णव', 'शहाण्णव', 'सत्याण्णव', 'अठ्ठ्याण्णव', 'नव्व्याण्णव',
  ];
}
