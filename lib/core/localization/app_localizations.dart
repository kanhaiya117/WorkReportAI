import 'package:flutter/material.dart';

/// Simple multilingual strings for Hindi, English, Gujarati.
class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const supportedLocales = [Locale('en'), Locale('hi'), Locale('gu')];

  static const _strings = <String, Map<String, String>>{
    'en': {
      'app_name': 'WorkReport AI',
      'tagline': 'AI Daily Field Report',
      'login': 'Login',
      'signup': 'Sign Up',
      'email': 'Email',
      'password': 'Password',
      'full_name': 'Full Name',
      'create_account': 'Create Account',
      'email_auth_only': 'Email authentication only',
      'phone': 'Mobile Number',
      'submit_report': 'Submit Report',
      'voice_report': 'Voice Report',
      'text_report': 'Type Report',
      'dashboard': 'Dashboard',
      'attendance': 'Attendance',
      'check_in': 'Check In',
      'check_out': 'Check Out',
      'history': 'History',
      'settings': 'Settings',
      'employees': 'Employees',
      'total_sales': 'Total Sales',
      'total_visits': 'Total Visits',
      'total_expenses': 'Total Expenses',
      'pending_reports': 'Pending Reports',
      'today_reports': "Today's Reports",
      'preview': 'Preview',
      'share_whatsapp': 'Share on WhatsApp',
      'export_pdf': 'Export PDF',
      'company_setup': 'Company Setup',
      'join_company': 'Join Company',
      'company_code': 'Company Code',
      'manager': 'Manager',
      'employee': 'Employee',
      'welcome': 'Welcome',
      'get_started': 'Get Started',
      'next': 'Next',
      'skip': 'Skip',
      'subscription': 'Subscription',
      'free_plan': 'Free Plan',
      'logout': 'Logout',
      'language': 'Language',
      'theme': 'Theme',
      'invite_employees': 'Invite Employees',
      'about': 'About',
      'no_reports': 'No reports yet',
      'loading': 'Loading...',
      'error': 'Something went wrong',
      'retry': 'Retry',
      'save': 'Save',
      'cancel': 'Cancel',
      'confirm': 'Confirm',
      'report_submitted': 'Report submitted successfully',
      'speak_now': 'Speak your daily work...',
      'type_report_hint': 'Aaj 5 client visit kiye, 2 orders mile...',
      'ai_generating': 'AI is generating your report...',
    },
    'hi': {
      'app_name': 'WorkReport AI',
      'tagline': 'AI दैनिक फील्ड रिपोर्ट',
      'login': 'लॉगिन',
      'signup': 'साइन अप',
      'email': 'ईमेल',
      'password': 'पासवर्ड',
      'full_name': 'पूरा नाम',
      'create_account': 'खाता बनाएं',
      'email_auth_only': 'केवल ईमेल से लॉगिन',
      'phone': 'मोबाइल नंबर',
      'submit_report': 'रिपोर्ट जमा करें',
      'voice_report': 'वॉइस रिपोर्ट',
      'text_report': 'टाइप रिपोर्ट',
      'dashboard': 'डैशबोर्ड',
      'attendance': 'हाजिरी',
      'check_in': 'चेक इन',
      'check_out': 'चेक आउट',
      'history': 'इतिहास',
      'settings': 'सेटिंग्स',
      'employees': 'कर्मचारी',
      'total_sales': 'कुल बिक्री',
      'total_visits': 'कुल विज़िट',
      'total_expenses': 'कुल खर्च',
      'pending_reports': 'लंबित रिपोर्ट',
      'today_reports': 'आज की रिपोर्ट',
      'preview': 'पूर्वावलोकन',
      'share_whatsapp': 'WhatsApp पर शेयर',
      'export_pdf': 'PDF निर्यात',
      'company_setup': 'कंपनी सेटअप',
      'join_company': 'कंपनी जॉइन करें',
      'company_code': 'कंपनी कोड',
      'manager': 'मैनेजर',
      'employee': 'कर्मचारी',
      'welcome': 'स्वागत है',
      'get_started': 'शुरू करें',
      'next': 'आगे',
      'skip': 'छोड़ें',
      'subscription': 'सब्सक्रिप्शन',
      'free_plan': 'फ्री प्लान',
      'logout': 'लॉगआउट',
      'language': 'भाषा',
      'theme': 'थीम',
      'invite_employees': 'कर्मचारियों को आमंत्रित करें',
      'about': 'ऐप के बारे में',
      'no_reports': 'अभी कोई रिपोर्ट नहीं',
      'loading': 'लोड हो रहा है...',
      'error': 'कुछ गलत हो गया',
      'retry': 'पुनः प्रयास',
      'save': 'सेव',
      'cancel': 'रद्द',
      'confirm': 'पुष्टि',
      'report_submitted': 'रिपोर्ट सफलतापूर्वक जमा हुई',
      'speak_now': 'अपना दैनिक काम बोलें...',
      'type_report_hint': 'Aaj 5 client visit kiye, 2 orders mile...',
      'ai_generating': 'AI आपकी रिपोर्ट बना रहा है...',
    },
    'gu': {
      'app_name': 'WorkReport AI',
      'tagline': 'AI દૈનિક ફીલ્ડ રિપોર્ટ',
      'login': 'લૉગિન',
      'signup': 'સાઇન અપ',
      'email': 'ઈમેલ',
      'password': 'પાસવર્ડ',
      'full_name': 'પૂર્ણ નામ',
      'create_account': 'એકાઉન્ટ બનાવો',
      'email_auth_only': 'ફક્ત ઈમેલથી લૉગિન',
      'phone': 'મોબાઇલ નંબર',
      'submit_report': 'રિપોર્ટ સબમિટ',
      'voice_report': 'વૉઇસ રિપોર્ટ',
      'text_report': 'ટાઇપ રિપોર્ટ',
      'dashboard': 'ડેશબોર્ડ',
      'attendance': 'હાજરી',
      'check_in': 'ચેક ઇન',
      'check_out': 'ચેક આઉટ',
      'history': 'ઇતિહાસ',
      'settings': 'સેટિંગ્સ',
      'employees': 'કર્મચારીઓ',
      'total_sales': 'કુલ વેચાણ',
      'total_visits': 'કુલ મુલાકાત',
      'total_expenses': 'કુલ ખર્ચ',
      'pending_reports': 'બાકી રિપોર્ટ',
      'today_reports': 'આજની રિપોર્ટ',
      'preview': 'પૂર્વાવલોકન',
      'share_whatsapp': 'WhatsApp પર શેર',
      'export_pdf': 'PDF નિકાસ',
      'company_setup': 'કંપની સેટઅપ',
      'join_company': 'કંપની જોડાઓ',
      'company_code': 'કંપની કોડ',
      'manager': 'મેનેજર',
      'employee': 'કર્મચારી',
      'welcome': 'સ્વાગત છે',
      'get_started': 'શરૂ કરો',
      'next': 'આગળ',
      'skip': 'છોડો',
      'subscription': 'સબ્સ્ક્રિપ્શન',
      'free_plan': 'ફ્રી પ્લાન',
      'logout': 'લૉગઆઉટ',
      'language': 'ભાષા',
      'theme': 'થીમ',
      'invite_employees': 'કર્મચારીઓને આમંત્રિત કરો',
      'about': 'વિશે',
      'no_reports': 'હજી કોઈ રિપોર્ટ નથી',
      'loading': 'લોડ થઈ રહ્યું છે...',
      'error': 'કંઈક ખોટું થયું',
      'retry': 'ફરી પ્રયાસ',
      'save': 'સેવ',
      'cancel': 'રદ',
      'confirm': 'પુષ્ટિ',
      'report_submitted': 'રિપોર્ટ સફળતાપૂર્વક સબમિટ',
      'speak_now': 'તમારું દૈનિક કામ બોલો...',
      'type_report_hint': 'Aaj 5 client visit kiye, 2 orders mile...',
      'ai_generating': 'AI તમારી રિપોર્ટ બનાવી રહ્યું છે...',
    },
  };

  String get(String key) {
    return _strings[locale.languageCode]?[key] ?? _strings['en']![key] ?? key;
  }

  String tr(String key) => get(key);
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['en', 'hi', 'gu'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}
