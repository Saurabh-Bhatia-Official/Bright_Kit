import 'package:flutter/widgets.dart';

/// Lightweight, dependency-free localization supporting English (`en`),
/// Hindi (`hi`), and Marathi (`mr`) at launch, per PRD section 9.
class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const supportedLocales = [
    Locale('en'),
    Locale('hi'),
    Locale('mr'),
  ];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('en'));
  }

  String get _lang => _strings.containsKey(locale.languageCode)
      ? locale.languageCode
      : 'en';

  String tr(String key) => _strings[_lang]?[key] ?? _strings['en']![key] ?? key;

  String get appTitle => tr('appTitle');
  String get appTagline => tr('appTagline');
  String get home => tr('home');
  String get calculators => tr('calculators');
  String get converters => tr('converters');
  String get sensors => tr('sensors');
  String get deviceTests => tr('deviceTests');
  String get settings => tr('settings');
  String get searchHint => tr('searchHint');
  String get favourites => tr('favourites');
  String get recentTools => tr('recentTools');
  String get categories => tr('categories');
  String get fullCheck => tr('fullCheck');
  String get fullCheckSubtitle => tr('fullCheckSubtitle');
  String get allTools => tr('allTools');
  String get active => tr('active');
  String get unsupported => tr('unsupported');
  String get partial => tr('partial');
  String get copy => tr('copy');
  String get share => tr('share');
  String get history => tr('history');
  String get clear => tr('clear');
  String get pause => tr('pause');
  String get resume => tr('resume');
  String get calibrate => tr('calibrate');
  String get exportCsv => tr('exportCsv');
  String get exportPdf => tr('exportPdf');
  String get nonMedicalDisclaimer => tr('nonMedicalDisclaimer');
  String get hardwareDisclaimer => tr('hardwareDisclaimer');
  String get offlineReady => tr('offlineReady');
  String get savedReports => tr('savedReports');
  String get noResults => tr('noResults');
  String get theme => tr('theme');
  String get language => tr('language');
  String get privacy => tr('privacy');
  String get proTitle => tr('proTitle');

  String categoryName(String id) => switch (id) {
        'calculators' => calculators,
        'converters' => converters,
        'sensors' => sensors,
        'device_tests' => deviceTests,
        _ => id,
      };

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'appTitle': 'Bright Kit',
      'appTagline': 'One Kit. Many Possibilities.',
      'home': 'Home',
      'calculators': 'Calculators',
      'converters': 'Converters',
      'sensors': 'Sensors',
      'deviceTests': 'Device Tests',
      'settings': 'Settings',
      'searchHint': 'Search 95 tools (Ctrl+K or /)',
      'favourites': 'Favourites',
      'recentTools': 'Recent tools',
      'categories': 'Categories',
      'fullCheck': 'Run Full Check',
      'fullCheckSubtitle': 'Guided diagnostic test with PDF report',
      'allTools': 'All tools',
      'active': 'active',
      'unsupported': 'Not supported',
      'partial': 'Partial support',
      'copy': 'Copy',
      'share': 'Share',
      'history': 'History',
      'clear': 'Clear',
      'pause': 'Pause',
      'resume': 'Resume',
      'calibrate': 'Calibrate',
      'exportCsv': 'Export CSV',
      'exportPdf': 'Export PDF',
      'nonMedicalDisclaimer':
          'Indicative estimate only — not medical advice. Consult a qualified professional for health decisions.',
      'hardwareDisclaimer':
          'Readings are indicative and not certified for medical, legal or industrial safety use. Software tests cannot detect every hardware fault.',
      'offlineReady': 'Offline-first · Data stays on device',
      'savedReports': 'Saved Reports',
      'noResults': 'No tools match your search.',
      'theme': 'Theme',
      'language': 'Language',
      'privacy': 'Privacy & Permissions',
      'proTitle': 'Bright Kit Pro',
    },
    'hi': {
      'appTitle': 'ब्राइट किट',
      'appTagline': 'एक किट। अनेक संभावनाएँ।',
      'home': 'होम',
      'calculators': 'कैलकुलेटर',
      'converters': 'कन्वर्टर',
      'sensors': 'सेंसर',
      'deviceTests': 'डिवाइस टेस्ट',
      'settings': 'सेटिंग्स',
      'searchHint': '95 टूल्स खोजें (Ctrl+K या /)',
      'favourites': 'पसंदीदा',
      'recentTools': 'हाल के टूल्स',
      'categories': 'श्रेणियाँ',
      'fullCheck': 'फुल चेक चलाएँ',
      'fullCheckSubtitle': 'PDF रिपोर्ट के साथ गाइडेड डिवाइस जाँच',
      'allTools': 'सभी टूल्स',
      'active': 'सक्रिय',
      'unsupported': 'समर्थित नहीं',
      'partial': 'आंशिक समर्थन',
      'copy': 'कॉपी',
      'share': 'शेयर',
      'history': 'इतिहास',
      'clear': 'साफ़ करें',
      'pause': 'रोकें',
      'resume': 'जारी रखें',
      'calibrate': 'कैलिब्रेट',
      'exportCsv': 'CSV निर्यात',
      'exportPdf': 'PDF निर्यात',
      'nonMedicalDisclaimer':
          'यह केवल अनुमानित जानकारी है — चिकित्सीय सलाह नहीं है।',
      'hardwareDisclaimer':
          'रीडिंग केवल सांकेतिक हैं। सॉफ़्टवेयर टेस्ट हर हार्डवेयर खराबी का पता नहीं लगा सकते।',
      'offlineReady': 'ऑफ़लाइन-फ़र्स्ट · डेटा डिवाइस पर ही रहता है',
      'savedReports': 'सहेजी गई रिपोर्ट',
      'noResults': 'आपकी खोज से कोई टूल नहीं मिला।',
      'theme': 'थीम',
      'language': 'भाषा',
      'privacy': 'गोपनीयता और अनुमतियाँ',
      'proTitle': 'ब्राइट किट प्रो',
    },
    'mr': {
      'appTitle': 'ब्राइट किट',
      'appTagline': 'एक किट. अनेक शक्यता.',
      'home': 'होम',
      'calculators': 'कॅल्क्युलेटर',
      'converters': 'कन्व्हर्टर',
      'sensors': 'सेन्सर्स',
      'deviceTests': 'डिव्हाइस टेस्ट',
      'settings': 'सेटिंग्ज',
      'searchHint': '95 टूल्स शोधा (Ctrl+K किंवा /)',
      'favourites': 'आवडते',
      'recentTools': 'अलीकडील टूल्स',
      'categories': 'श्रेण्या',
      'fullCheck': 'फुल चेक सुरू करा',
      'fullCheckSubtitle': 'PDF अहवालासह मार्गदर्शित डिव्हाइस तपासणी',
      'allTools': 'सर्व टूल्स',
      'active': 'सक्रिय',
      'unsupported': 'समर्थित नाही',
      'partial': 'अंशतः समर्थित',
      'copy': 'कॉपी',
      'share': 'शेअर',
      'history': 'इतिहास',
      'clear': 'साफ करा',
      'pause': 'थांबवा',
      'resume': 'पुन्हा सुरू',
      'calibrate': 'कॅलिब्रेट',
      'exportCsv': 'CSV निर्यात',
      'exportPdf': 'PDF निर्यात',
      'nonMedicalDisclaimer':
          'ही केवळ अंदाजित माहिती आहे — वैद्यकीय सल्ला नाही.',
      'hardwareDisclaimer':
          'रीडिंग्ज केवळ सूचक आहेत. सॉफ्टवेअर चाचण्या प्रत्येक हार्डवेअर दोष शोधू शकत नाहीत.',
      'offlineReady': 'ऑफलाइन-फर्स्ट · डेटा डिव्हाइसवरच राहतो',
      'savedReports': 'जतन केलेले अहवाल',
      'noResults': 'तुमच्या शोधाशी जुळणारे कोणतेही टूल नाही.',
      'theme': 'थीम',
      'language': 'भाषा',
      'privacy': 'गोपनीयता आणि परवानग्या',
      'proTitle': 'ब्राइट किट प्रो',
    },
  };
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.supportedLocales
          .any((l) => l.languageCode == locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
