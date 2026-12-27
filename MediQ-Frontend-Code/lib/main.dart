// MediQ — Frontend V7 (live backend connected + Bangla/English toggle)
// Backend: https://mediq-backend-mmxh.onrender.com/api/v1
// Real: login/register, doctor list, booking, history, cancel,
//       demo reception check-in, live queue (10s poll).
// Mock: payment, notifications, doctor/reception/admin console, feedback.
// API na paoa gele (offline/web) mock fallback + clear message dekhabe.
// Copy: main.dart + api_client.dart + api_io.dart + api_stub.dart -> lib/
import 'dart:async';

import 'package:flutter/material.dart';

import 'api_client.dart';

const teal = Color(0xFF0F766E);
const emerald = Color(0xFF059669);
const amber = Color(0xFFD97706);
const crimson = Color(0xFFDC2626);
const bg = Color(0xFFF2F8F7);

// ---------- Language (Bangla default; English toggle) ----------
// banglaMode true = Bangla, false = English. Splash pill / EN chip /
// profile switch diye bodlano jay; puro app abar build hoy.
final ValueNotifier<bool> banglaMode = ValueNotifier<bool>(true);

const Map<String, String> _en = {
  'মোঃ মারুফ ইসলাম': 'Md. Maruf Islam',
  'ডা. ফারহানা রহমান': 'Dr. Farhana Rahman',
  'ডা. আরিফুল ইসলাম': 'Dr. Ariful Islam',
  'ডা. নুসরাত জাহান': 'Dr. Nusrat Jahan',
  'ডা. তানভীর আহমেদ': 'Dr. Tanvir Ahmed',
  'রাজশাহী মেডিকেল কলেজ হাসপাতাল': 'Rajshahi Medical College Hospital',
  'কার্ডিওলজি বিভাগ': 'Cardiology Department',
  'কার্ডিওলজি বিশেষজ্ঞ': 'Cardiology Specialist',
  'শিশু বিভাগ': 'Pediatrics Department',
  'কার্ডিওলজি': 'Cardiology',
  'মেডিসিন': 'Medicine',
  'সিরিয়াল এখন হাতের মুঠোয়': 'Your serial, now in your hand',
  'শুরু করুন': 'Get Started',
  'আসসালামু আলাইকুম, মারুফ': 'Assalamu Alaikum, Maruf',
  'হাসপাতালে এসে এই QR scan করে check-in করুন': 'Please scan this QR code to check in when you arrive at the hospital',
  'আজ check-in করেছেন ১৮ জন': 'Checked in today: 18 people',
  'আপনার সামনে মাত্র ২ জন।': 'Only 2 people ahead of you.',
  '-এর কাছে থাকুন।': ', please stay nearby.',
  'আপনার এখন কোনো Appointment নেই। নতুন Appointment নিন।': 'You have no appointment now. Book a new appointment.',
  '＋ নতুন Appointment নিন': '＋ Book a New Appointment',
  'Appointment নিন': 'Book an Appointment',
  'আজকের Appointment': 'Today\'s Appointment',
  'আগের Appointment': 'Past Appointments',
  'Appointment নিশ্চিত': 'Appointment Confirmed',
  'Appointment বদলান / বাতিল': 'Change / Cancel Appointment',
  'Appointment বাতিল করুন': 'Cancel Appointment',
  'Appointment বাতিল হয়েছে (mock)': 'Appointment cancelled (mock)',
  'Appointment বুকিং': 'Appointment Booking',
  '-এ বদলে গেছে (mock)': ' (mock)',
  'সত্যিই বাতিল করবেন?': 'Are you sure you want to cancel?',
  'হ্যাঁ, বাতিল করুন': 'Yes, Cancel',
  'বাতিল করতে চাইলে কারণ বেছে নিন (ঐচ্ছিক)': 'If you want to cancel, choose a reason (optional)',
  'বাতিল হয়ে যাবে, সিরিয়াল আবার হিসাব হবে।': 'will be cancelled and the serial will be recalculated.',
  'বাতিল হয়েছে': 'Cancelled',
  'বাতিল করুন': 'Cancel',
  'বাতিল': 'Cancel',
  'C-102 কে +2 করে ফিরিয়ে আনা হয়েছে (mock)': 'C-102 restored 2 positions back (mock)',
  '১০:১২ — রিসেপশন C-102 missed থেকে ফিরিয়েছেন': '10:12 — Reception restored C-102 from missed',
  '১০:০৫ — ডাক্তার ১৫ মিনিট দেরি জানিয়েছেন': '10:05 — Doctor reported a 15-minute delay',
  '+2 সিরিয়াল পেছনে ফিরিয়ে আনা হবে': 'Will be restored 2 serial positions back',
  '+2 সিরিয়াল পেছনে': '+2 serial positions back',
  'ফিরিয়ে আনুন': 'Restore',
  'Check-in করা সিরিয়াল': 'Checked-in Queue',
  'Check-in সম্পন্ন করুন': 'Complete Check-in',
  'Check-in সম্পন্ন — সিরিয়ালে যোগ হয়েছে (mock)': 'Check-in complete — added to the queue (mock)',
  'QR Scan করে Check-in': 'Check in by Scanning QR',
  'QR scan সফল — C-105 check-in (mock)': 'QR scan successful — C-105 checked in (mock)',
  'Scan করুন': 'Scan Now',
  'সর্বশেষ scan': 'Last scan',
  'Emergency Priority দিন': 'Give Emergency Priority',
  'Emergency priority + log হয়েছে (mock)': 'Emergency priority given + logged (mock)',
  'Emergency priority দিতে কারণ লিখতে হবে, কে দিল তা log-এ থাকবে।': 'A reason is required for emergency priority, and who gave it will be kept in the log.',
  'কারণ লিখে priority দিন (mock)': 'Write a reason and give priority (mock)',
  'জরুরি priority': 'Emergency priority',
  'জরুরি কারণ': 'Emergency reason',
  'জরুরি যোগাযোগের নম্বর': 'Emergency contact number',
  'জরুরি': 'Emergency',
  'অনুমোদন লাগবে': 'Approval required',
  'অনুমানের সঠিকতা': 'Estimate accuracy',
  'গড় অপেক্ষা (মিনিট)': 'Average wait (minutes)',
  'Loading, খালি, offline screen': 'Loading, empty, offline screens',
  'App-এর অবস্থা (demo)': 'App Status (demo)',
  'App-এর অবস্থা': 'App Status',
  'Logout করবেন?': 'Log out?',
  'হ্যাঁ, Logout করুন': 'Yes, Log Out',
  'আবার লগইন করতে OTP লাগবে।': 'You will need an OTP to log in again.',
  'OTP কোড': 'OTP Code',
  'OTP দিয়ে': 'With OTP',
  'Password দিয়ে': 'With Password',
  'OTP পাঠান': 'Send OTP',
  'OTP পাঠানো হয়েছে (mock)': 'OTP sent (mock)',
  '6 সংখ্যার OTP': '6-digit OTP',
  'Password ফিরে পান': 'Recover Password',
  'Password বদলে লগইন করুন': 'Change Password and Log In',
  'Password ভুলে গেছি': 'Forgot Password',
  'নতুন Password': 'New Password',
  'Payment ও QR Token': 'Payment and QR Token',
  'Payment নিশ্চিত করুন': 'Confirm Payment',
  'ধাপ ৩: Payment করুন': 'Step 3: Make Payment',
  'Queue সাময়িক বন্ধ (mock)': 'Queue temporarily paused (mock)',
  'অন্য কারণ': 'Other reason',
  'অন্য রোগীর নাম দেখানো হয় না — শুধু token নম্বর।': 'Other patients\' names are not shown — only token numbers.',
  'অপেক্ষা কম ছিল': 'Wait was short',
  'আনুমানিক অপেক্ষা': 'Estimated wait',
  'আনুমানিক সময় ১৫ মিনিট বেড়েছে।': 'Estimated time has increased by 15 minutes.',
  'অপেক্ষা': 'Waiting',
  'অসুস্থ': 'Sick',
  'কাজ আছে': 'Busy with work',
  'ভুল করে বুক করেছি': 'Booked by mistake',
  'অ্যাকাউন্ট তৈরি করুন': 'Create Account',
  'নতুন অ্যাকাউন্ট খুলুন': 'Create a New Account',
  'নতুন অ্যাকাউন্ট': 'New Account',
  'অ্যাডমিন প্যানেল': 'Admin Panel',
  'অ্যাডমিন': 'Admin',
  'আপনার পালা এসেছে!': 'Your turn has come!',
  'পালা কাছাকাছি': 'Your turn is near',
  'পালা আসার ১০ মিনিট আগে জানানো হবে': 'You will be notified 10 minutes before your turn',
  'আপনার মতামত লিখুন (ঐচ্ছিক)': 'Write your feedback (optional)',
  'মতামত দিন': 'Give Feedback',
  'মতামত পাঠান': 'Send Feedback',
  'পরামর্শ শেষে rating দিন': 'Rate after the consultation',
  'পরামর্শ শেষ': 'Consultation done',
  'সেবা কেমন ছিল?': 'How was the service?',
  'ধন্যবাদ!': 'Thank you!',
  ' star মতামত পাঠানো হয়েছে (mock)': '-star feedback sent (mock)',
  'সময়মতো ডেকেছেন': 'Called on time',
  'ভালো করে বুঝিয়েছেন': 'Explained well',
  'আরও ভালো হতে পারে': 'Could be better',
  'আবার চেষ্টা করা হচ্ছে (mock)': 'Retrying (mock)',
  'আবার চেষ্টা করুন': 'Try Again',
  'নাম বা বিভাগ বদলে আবার খুঁজুন।': 'Change the name or department and search again.',
  'আমার token': 'My token',
  'আমার প্রোফাইল': 'My Profile',
  'আমার সিরিয়াল': 'My Serial',
  'আমি': 'Me',
  'ইন্টারনেট নেই': 'No Internet',
  'শেষ দেখা সিরিয়াল: C-101 চলছে, আপনার': 'Last seen serial: C-101 is serving, yours is',
  '।\nNet ফিরলেই live update হবে।': '.\nLive updates will resume when the net returns.',
  'একটি বড় হাতের অক্ষর': 'One uppercase letter',
  'একটি সংখ্যা': 'One number',
  'কমপক্ষে': 'At least',
  'অক্ষর': 'characters',
  'এখন চলছে': 'Now serving',
  'এখন দেখছেন': 'Now Seeing',
  'চলছে —': 'In progress —',
  'চলছে': 'In progress',
  'চলমান': 'Active',
  'এখন': 'Now',
  'কিছু ভুল হয়েছে': 'Something went wrong',
  'তথ্য আনা যায়নি। আবার চেষ্টা করুন, না হলে রিসেপশনে যোগাযোগ করুন।': 'Could not load information. Try again, or contact reception.',
  'কোনো ডাক্তার পাওয়া যায়নি': 'No doctors found',
  'কোনো Appointment নেই': 'No Appointments',
  'ডাক্তার খুঁজুন': 'Find a Doctor',
  'ডাক্তার বা বিভাগের নাম লিখুন': 'Type a doctor or department name',
  'ডাক্তারের কনসোল': 'Doctor Console',
  'ডাক্তারের ফি': 'Doctor\'s fee',
  'ডাক্তার ১৫ মিনিট দেরি করবেন (demo)': 'Doctor will be 15 minutes late (demo)',
  'ডাক্তার দেরি করছেন': 'Doctor is running late',
  '● ডাক্তার দেখছেন': '● Doctor is seeing patients',
  'ডাক্তার': 'Doctor',
  'রোগী শেষ': 'Finish Patient',
  'পরবর্তী রোগী': 'Next Patient',
  'পরের রোগী ডাকুন (demo)': 'Call Next Patient (demo)',
  'রোগী': 'Patient',
  'দেরি জানানো হয়েছে (mock)': 'Delay has been notified (mock)',
  'দেরি': 'delay',
  'তারিখ:': 'Date:',
  'তারিখ': 'Date',
  'ডিসেম্বর': 'December',
  'নভেম্বর': 'November',
  'সকাল ৯টা–১টা': '9 AM–1 PM',
  'বিকাল ৪টা–৮টা': '4 PM–8 PM',
  'সকাল ১০টা–২টা': '10 AM–2 PM',
  'সকাল ৯টা–১২টা': '9 AM–12 PM',
  'সকাল': 'Morning',
  'বিকাল': 'Afternoon',
  'নতুন সময় বেছে নিন': 'Choose a new time',
  'সময় বদলান': 'Change Time',
  'সময় বদলে নিশ্চিত করুন': 'Confirm Time Change',
  'সময় আবার হিসাব হয়েছে': 'Time has been recalculated',
  'মিনিট গড় সময়': 'minutes average time',
  'সময়:': 'Time:',
  'সময়': 'Time',
  'মোবাইল নম্বর': 'Mobile Number',
  'পুরো নাম': 'Full Name',
  'নম্বর': 'Number',
  'শর্তাবলীতে সম্মত আছি': 'I agree to the terms',
  'না, থাকুক': 'No, Keep It',
  'পরিবারকে link পাঠান': 'Send Link to Family',
  'সীমিত তথ্যের link তৈরি (mock)': 'Limited-information link created (mock)',
  'প্রোফাইল': 'Profile',
  'হোম': 'Home',
  'বুকিং': 'Booking',
  'কিউ': 'Queue',
  'বার্তা': 'Messages',
  'বিরতি চালু (mock)': 'Break started (mock)',
  'মিনিট বিরতি': 'minute break',
  'মোট': 'Total',
  'রিসেপশন ডেস্ক': 'Reception Desk',
  'রিসেপশন': 'Reception',
  'লগইন করুন': 'Log In',
  'লগইন': 'Login',
  'লাইভ সিরিয়াল দেখুন': 'View Live Serial',
  'লাইভ সিরিয়াল': 'Live Serial',
  'সিরিয়ালের তথ্য আনা হচ্ছে, একটু অপেক্ষা করুন।': 'Loading serial information, please wait a moment.',
  'লোড হচ্ছে...': 'Loading...',
  'সিরিয়াল এগিয়েছে —': 'Serial advanced —',
  'সিরিয়াল': 'serial',
  'টি সম্পন্ন': ' completed',
  'সম্পন্ন': 'Completed',
  'হিসাব: চলতি রোগীর বাকি': 'Calculation: current patient remaining',
  'সামনের': 'Ahead:',
  'সামনে': 'Ahead:',
  'বেছে নেওয়া হয়েছে': 'has been selected',
  'বেছে নিন': 'Select',
  'টাকা পরিশোধিত।': 'taka paid.',
  'পরিশোধিত ✓': 'Paid ✓',
  'পরিশোধিত': 'Paid',
  'শেষ হয়েছে (mock)': 'has finished (mock)',
  'রাজশাহী': 'Rajshahi',
  'বিভাগ': 'Department',
  'রুম': 'Room',
  'হাসপাতাল': 'Hospital',
  'ফি': 'Fee',
  'টাকা': 'taka',
  'মিনিট আগে': 'minutes ago',
  'ঘণ্টা আগে': 'hour ago',
  'মিনিট': 'minutes',
  'জন': 'people',
  'ভাষা': 'Language',
  'আপনার': 'your',
  'আমার': 'my',
  'নতুন': 'new',
  'আবার': 'again',
  'করুন': 'do',
  'দিন': 'give',
  'নিন': 'take',
  'দেখুন': 'see',
  'খুঁজুন': 'search',
  'লিখুন': 'write',
  'পাঠান': 'send',
  'আনুন': 'bring',
  'বদলান': 'change',
  'হয়েছে': 'done',
  'হবে': 'will be',
  'আছে': 'is',
  'নেই': 'none',
  'ছিল': 'was',
  'কেমন': 'how',
  'দিয়ে': 'via',
  'করে': 'by',
  'থেকে': 'from',
  'আগে': 'ago',
  'শেষ': 'end',
  'কারণ': 'reason',
  'নাম': 'name',
  'সার্ভার জাগছে, একটু অপেক্ষা করুন (৫০ সেকেন্ড পর্যন্ত লাগতে পারে)': 'Server is waking up, please wait (may take up to 50 seconds)',
  'লগইন হচ্ছে...': 'Logging in...',
  'লগইন সফল — live server': 'Login successful — live server',
  'সার্ভারে পৌঁছানো যায়নি, mock demo চলছে': 'Could not reach server, running mock demo',
  'ভুল email বা password': 'Wrong email or password',
  'Email': 'Email',
  'Demo login দেওয়া আছে, শুধু লগইন করুন চাপুন': 'Demo login is prefilled, just tap Log In',
  'Live server থেকে ডাক্তার আনা হচ্ছে...': 'Loading doctors from live server...',
  'Live ডাক্তার তালিকা': 'Live doctor list',
  'সার্ভার পাওয়া যায়নি, mock তালিকা': 'Server unreachable, mock list',
  'Appointment বুক হচ্ছে...': 'Booking appointment...',
  'Appointment বুক হয়েছে (live)': 'Appointment booked (live)',
  'বুকিং হয়নি, আবার চেষ্টা করুন': 'Booking failed, please try again',
  'আজ': 'Today',
  'আগামীকাল': 'Tomorrow',
  'Check-in হচ্ছে...': 'Checking in...',
  'Check-in সম্পন্ন — live সিরিয়ালে যোগ হয়েছে': 'Check-in complete — added to the live queue',
  'Check-in হয়নি': 'Check-in failed',
  'Demo check-in (reception)': 'Demo check-in (reception)',
  'আপনার token এখনো তৈরি হয়নি। Appointment বুক করে check-in করুন।': 'Your token is not created yet. Book an appointment and check in.',
  'Live তথ্য': 'Live data',
  'Mock তথ্য (server পাওয়া যায়নি)': 'Mock data (server unreachable)',
  'Appointment তালিকা আনা হচ্ছে...': 'Loading appointments...',
  'বাতিল হচ্ছে...': 'Cancelling...',
  'Appointment বাতিল হয়েছে (live)': 'Appointment cancelled (live)',
  'অ্যাকাউন্ট তৈরি হচ্ছে...': 'Creating account...',
  'অ্যাকাউন্ট তৈরি হয়েছে (live)': 'Account created (live)',
  'অ্যাকাউন্ট তৈরি হয়নি': 'Account creation failed',
  'Payment এখনো mock, টাকা কাটবে না': 'Payment is still mock, no money will be charged',
};

final List<MapEntry<String, String>> _enSorted = _en.entries.toList()
  ..sort((a, b) => b.key.length.compareTo(a.key.length));

const Map<String, String> _bnDigits = {
  '০': '0', '১': '1', '২': '2', '৩': '3', '৪': '4',
  '৫': '5', '৬': '6', '৭': '7', '৮': '8', '৯': '9',
};

/// Bangla mode-e string oporibortito; English mode-e dictionary diye
/// onubad + Bangla songkhya English songkhya hoy.
String t(String s) {
  if (banglaMode.value) return s;
  var out = s;
  for (final e in _enSorted) {
    if (out.contains(e.key)) out = out.replaceAll(e.key, e.value);
  }
  _bnDigits.forEach((k, v) => out = out.replaceAll(k, v));
  return out;
}

// ---------- Mock data (design file er data, sob screen-e ek) ----------
class Mock {
  static String get patientName => t('মোঃ মারুফ ইসলাম');
  static const phone = '01712345678';
  static String get doctor => t('ডা. ফারহানা রহমান');
  static String get department => t('কার্ডিওলজি বিভাগ');
  static String get room => t('রুম ২০৪');
  static String get hospital => t('রাজশাহী মেডিকেল কলেজ হাসপাতাল');
  static const fee = 400;
  static const aptRef = 'APT-2026-0412';
  static const myToken = 104;
  static const avgMinutes = 9;
}


// ---------- Live API (V7) ----------
class Api {
  static const base = 'https://mediq-backend-mmxh.onrender.com/api/v1';
  static String? token;
  static Map<String, dynamic>? user;
  static List<dynamic> doctors = [];
  static Map<String, dynamic>? selectedDoctor;
  static Map<String, dynamic>? lastAppointment;
  static Map<String, dynamic>? queue;
  static bool online = false;

  static bool get loggedIn => token != null;
  static String get userName =>
      (user?['name'] ?? Mock.patientName).toString();
  static String get userPhone =>
      (user?['phone'] ?? Mock.phone).toString();

  static Future<dynamic> call(String method, String path,
      [Map<String, dynamic>? body, String? useToken]) async {
    final res = await apiRequest(method, '$base$path',
        body: body, token: useToken ?? token);
    final status = res['_status'] as int? ?? 0;
    if (status >= 400) {
      throw Exception((res['error']?['message'] ?? res['message'] ?? 'HTTP $status').toString());
    }
    online = true;
    return res['data'];
  }

  static Future<void> login(String email, String password) async {
    final data = await call('POST', '/auth/login',
        {'email': email.trim(), 'password': password}, '');
    token = data['token']?.toString();
    user = Map<String, dynamic>.from(data['user'] as Map);
  }

  static Future<void> register(
      String name, String email, String phone, String password) async {
    await call('POST', '/auth/register', {
      'name': name.trim(),
      'email': email.trim(),
      'phone': phone.trim(),
      'password': password,
    }, '');
    await login(email, password);
  }

  static Future<List<dynamic>> loadDoctors() async {
    final data = await call('GET', '/doctors');
    doctors = List<dynamic>.from(data as List);
    if (selectedDoctor == null && doctors.isNotEmpty) {
      selectedDoctor = Map<String, dynamic>.from(doctors.first as Map);
    }
    return doctors;
  }

  static Future<Map<String, dynamic>> book(
      int doctorId, String date, String time) async {
    final data = await call('POST', '/appointments',
        {'doctorId': doctorId, 'date': date, 'time': time});
    lastAppointment = Map<String, dynamic>.from(data as Map);
    return lastAppointment!;
  }

  static Future<List<dynamic>> myAppointments() async {
    final data = await call('GET', '/appointments/me');
    return List<dynamic>.from(data as List);
  }

  static Future<void> cancel(int id) async {
    await call('PATCH', '/appointments/$id/cancel');
  }

  static Future<Map<String, dynamic>?> loadQueue() async {
    if (!loggedIn) return null;
    final data = await call('GET', '/queue/me');
    queue = Map<String, dynamic>.from(data as Map);
    return queue;
  }

  /// Check-in backend-e receptionist-only. Demo-r jonno reception demo
  /// account diye check-in kore patient token firiye ana hoy.
  static Future<Map<String, dynamic>> demoCheckIn(int appointmentId) async {
    final loginData = await call('POST', '/auth/login',
        {'email': 'reception@mediq.demo', 'password': 'Recep12345'}, '');
    final recepToken = loginData['token']?.toString();
    final data = await call(
        'POST', '/appointments/$appointmentId/check-in', null, recepToken);
    return Map<String, dynamic>.from(data as Map);
  }

  static String dateString(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

void main() => runApp(const MediQApp());

class MediQApp extends StatelessWidget {
  const MediQApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: banglaMode,
      builder: (context, bangla, _) => MaterialApp(
        title: 'MediQ',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: teal),
        scaffoldBackgroundColor: bg,
        useMaterial3: true,
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFFD7E9E5)),
          ),
        ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}

// ---------- Common widgets ----------
Widget bigButton(String text, VoidCallback onTap, {Color color = teal}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: SizedBox(
      width: double.infinity,
      child: FilledButton(
        style: FilledButton.styleFrom(
            backgroundColor: color, padding: const EdgeInsets.all(16)),
        onPressed: onTap,
        child: Text(t(text), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      ),
    ),
  );
}

Widget softButton(String text, VoidCallback onTap) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        onPressed: onTap,
        child: Text(t(text), style: const TextStyle(fontSize: 16)),
      ),
    ),
  );
}

void toast(BuildContext context, String msg) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t(msg))));
}

Widget field(String label, {String? value, bool obscure = false, IconData? icon}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: TextField(
      obscureText: obscure,
      controller: TextEditingController(text: value == null ? null : t(value)),
      decoration: InputDecoration(
        labelText: t(label),
        prefixIcon: icon == null ? null : Icon(icon, color: teal),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );
}

/// Design er moto 6 ta alada OTP box
Widget otpBoxes() {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final d in ['1', '2', '3', '4', '5', '6'])
          SizedBox(
            width: 48,
            child: TextField(
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              maxLength: 1,
              controller: TextEditingController(text: d),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                counterText: '',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
      ],
    ),
  );
}

Widget statusChip(String text, Color color, Color back) =>
    Chip(label: Text(t(text), style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        backgroundColor: back, side: BorderSide.none);

AppBar appBar(String title, {bool enToggle = false}) => AppBar(
      title: Row(children: [
        const Icon(Icons.health_and_safety, color: teal),
        const SizedBox(width: 8),
        Text(t(title), style: const TextStyle(fontWeight: FontWeight.bold)),
      ]),
      backgroundColor: Colors.white,
      foregroundColor: const Color(0xFF12312D),
      elevation: 0,
      actions: enToggle
          ? [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: GestureDetector(
                  onTap: () => banglaMode.value = !banglaMode.value,
                  child: Chip(
                    label: Text(banglaMode.value ? 'EN' : 'BN',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: teal)),
                    backgroundColor: const Color(0xFFE0F2EF),
                    side: BorderSide.none,
                  ),
                ),
              ),
            ]
          : null,
    );

// ---------- Splash (design: full teal, sada logo card, language pill) ----------
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: banglaMode,
      builder: (context, bangla, _) => Scaffold(
      backgroundColor: teal,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: const Icon(Icons.health_and_safety, size: 84, color: teal),
          ),
          const SizedBox(height: 20),
          Text('MediQ',
              style: TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: Colors.white)),
          Text(t('সিরিয়াল এখন হাতের মুঠোয়'),
              style: TextStyle(fontSize: 18, color: Colors.white70)),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              for (final b in [true, false])
                GestureDetector(
                  onTap: () => banglaMode.value = b,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                    decoration: BoxDecoration(
                      color: banglaMode.value == b ? Colors.white : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(b ? 'বাংলা' : 'English',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: banglaMode.value == b ? teal : Colors.white)),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: teal,
                padding: const EdgeInsets.all(16),
              ),
              onPressed: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => const LoginScreen())),
              child: Text(t('শুরু করুন'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 16),
          Text('Version 1.0.0', style: TextStyle(color: Colors.white60)),
        ]),
      ),
    ),
    );
  }
}

// ---------- Login (design: segmented OTP/Password) ----------
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailCtrl = TextEditingController(text: 'patient@mediq.demo');
  final passCtrl = TextEditingController(text: 'Patient12345');
  bool busy = false;

  Future<void> doLogin() async {
    setState(() => busy = true);
    toast(context, t('সার্ভার জাগছে, একটু অপেক্ষা করুন (৫০ সেকেন্ড পর্যন্ত লাগতে পারে)'));
    try {
      await Api.login(emailCtrl.text, passCtrl.text);
      if (!mounted) return;
      toast(context, t('লগইন সফল — live server'));
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => const PatientHome()));
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString();
      if (msg.contains('401') || msg.toLowerCase().contains('password') ||
          msg.toLowerCase().contains('credential')) {
        toast(context, t('ভুল email বা password'));
      } else {
        // Offline / web build: mock demo, clear message soho
        Api.online = false;
        toast(context, t('সার্ভারে পৌঁছানো যায়নি, mock demo চলছে'));
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => const PatientHome()));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    void go(Widget page) =>
        Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    return ValueListenableBuilder<bool>(
      valueListenable: banglaMode,
      builder: (context, bangla, _) => Scaffold(
      appBar: appBar('MediQ', enToggle: true),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Text(t('লগইন'), style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(t('Demo login দেওয়া আছে, শুধু লগইন করুন চাপুন'),
            style: const TextStyle(color: Colors.grey)),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: TextField(
            controller: emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: t('Email'),
              prefixIcon: const Icon(Icons.email, color: teal),
              filled: true, fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: TextField(
            controller: passCtrl,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock, color: teal),
              filled: true, fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        if (busy) const LinearProgressIndicator(color: teal),
        bigButton(busy ? t('লগইন হচ্ছে...') : t('লগইন করুন'),
            busy ? () {} : doLogin),
        softButton(t('নতুন অ্যাকাউন্ট খুলুন'), () => go(const RegisterScreen())),
        softButton(t('Password ভুলে গেছি'), () => go(const ForgotScreen())),
        const SizedBox(height: 16),
        Text('Demo role (mock)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Row(children: [
          Expanded(child: softButton(t('রোগী'), () => go(const PatientHome()))),
          const SizedBox(width: 10),
          Expanded(child: softButton(t('ডাক্তার'), () => go(const DoctorScreen()))),
        ]),
        Row(children: [
          Expanded(child: softButton(t('রিসেপশন'), () => go(const ReceptionScreen()))),
          const SizedBox(width: 10),
          Expanded(child: softButton(t('অ্যাডমিন'), () => go(const AdminScreen()))),
        ]),
      ]),
    ),
    );
  }
}

// ---------- Register ----------
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool agreed = true;
  bool busy = false;
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  Widget ctrlField(TextEditingController c, String label, IconData icon,
      {bool obscure = false, TextInputType? keyboard}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: c,
        obscureText: obscure,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: t(label),
          prefixIcon: Icon(icon, color: teal),
          filled: true, fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }

  Future<void> doRegister() async {
    setState(() => busy = true);
    try {
      await Api.register(
          nameCtrl.text, emailCtrl.text, phoneCtrl.text, passCtrl.text);
      if (!mounted) return;
      toast(context, t('অ্যাকাউন্ট তৈরি হয়েছে (live)'));
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const PatientHome()));
    } catch (e) {
      if (mounted) toast(context, t('অ্যাকাউন্ট তৈরি হয়নি'));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: banglaMode,
      builder: (context, bangla, _) => Scaffold(
      appBar: appBar(t('নতুন অ্যাকাউন্ট')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        ctrlField(nameCtrl, 'পুরো নাম', Icons.person),
        ctrlField(emailCtrl, 'Email', Icons.email,
            keyboard: TextInputType.emailAddress),
        ctrlField(phoneCtrl, 'মোবাইল নম্বর', Icons.phone,
            keyboard: TextInputType.phone),
        ctrlField(passCtrl, 'Password', Icons.lock, obscure: true),
        CheckboxListTile(
          value: agreed,
          onChanged: (v) => setState(() => agreed = v ?? false),
          title: Text(t('শর্তাবলীতে সম্মত আছি')),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        if (busy) const LinearProgressIndicator(color: teal),
        bigButton(busy ? t('অ্যাকাউন্ট তৈরি হচ্ছে...') : t('অ্যাকাউন্ট তৈরি করুন'),
            busy ? () {} : doRegister),
      ]),
    ),
    );
  }
}

// ---------- Forgot password (design: 3-step progress + password rules) ----------
class ForgotScreen extends StatelessWidget {
  const ForgotScreen({super.key});
  @override
  Widget build(BuildContext context) {
    Widget step(int n, String label, bool done) => Column(children: [
          CircleAvatar(
            backgroundColor: done ? teal : const Color(0xFFD7E9E5),
            foregroundColor: done ? Colors.white : teal,
            child: Text('$n', style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12)),
        ]);
    Widget rule(String text) => Row(children: [
          const Icon(Icons.check_circle, color: emerald, size: 18),
          const SizedBox(width: 8),
          Text(text),
        ]);
    return ValueListenableBuilder<bool>(
      valueListenable: banglaMode,
      builder: (context, bangla, _) => Scaffold(
      appBar: appBar(t('Password ফিরে পান')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          step(1, t('নম্বর'), true), step(2, 'OTP', true), step(3, t('নতুন Password'), false),
        ]),
        const SizedBox(height: 12),
        field(t('মোবাইল নম্বর'), value: Mock.phone, icon: Icons.phone),
        Text(t('OTP কোড'), style: TextStyle(fontWeight: FontWeight.bold)),
        otpBoxes(),
        field(t('নতুন Password'), obscure: true, icon: Icons.lock),
        rule(t('কমপক্ষে ৮ অক্ষর')),
        rule(t('একটি বড় হাতের অক্ষর')),
        rule(t('একটি সংখ্যা')),
        const SizedBox(height: 8),
        bigButton(t('Password বদলে লগইন করুন'), () => Navigator.pop(context)),
      ]),
    ),
    );
  }
}

// ---------- Patient home (design: 5-tab bottom nav) ----------
class PatientHome extends StatefulWidget {
  const PatientHome({super.key});
  @override
  State<PatientHome> createState() => _PatientHomeState();
}

class _PatientHomeState extends State<PatientHome> {
  int index = 0;
  int current = 101;
  int delay = 0;
  Timer? _poll;

  bool get hasLiveToken => Api.queue?['hasToken'] == true;
  String get myLabel => hasLiveToken
      ? (Api.queue!['token']?['tokenLabel'] ?? 'C-${Api.queue!['tokenNumber']}').toString()
      : 'C-${Mock.myToken}';
  String get servingLabel => hasLiveToken
      ? (Api.queue!['currentServing']?['tokenLabel'] ?? '—').toString()
      : 'C-$current';
  int get liveAhead => hasLiveToken
      ? (Api.queue!['patientsAhead'] as num? ?? 0).toInt()
      : ahead;
  int get liveWait => hasLiveToken
      ? (Api.queue!['estimatedWaitMin'] as num? ?? 0).toInt()
      : wait;

  @override
  void initState() {
    super.initState();
    if (Api.loggedIn) {
      _refreshQueue();
      // Live tracker: proti 10 second-e server theke notun obostha
      _poll = Timer.periodic(const Duration(seconds: 10), (_) => _refreshQueue());
    }
  }

  Future<void> _refreshQueue() async {
    try {
      await Api.loadQueue();
      if (mounted) setState(() {});
    } catch (_) {
      // Server ghumiye thakle porer poll-e abar chesta hobe
    }
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  int get ahead => (Mock.myToken - current - 1).clamp(0, 99);
  int get wait => current >= Mock.myToken ? 0 : 5 + ahead * Mock.avgMinutes + delay;

  void advance() {
    if (current < Mock.myToken) {
      setState(() { current++; delay = 0; });
      toast(context, current == Mock.myToken ? t('আপনার পালা এসেছে!') : t('সিরিয়াল এগিয়েছে — এখন C-$current'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _homeTab(context),
      const BookingScreen(),
      _trackerTab(context),
      const NotificationsScreen(),
      const ProfileScreen(),
    ];
    return ValueListenableBuilder<bool>(
      valueListenable: banglaMode,
      builder: (context, bangla, _) => Scaffold(
      appBar: appBar('MediQ', enToggle: true),
      body: pages[index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: [
          NavigationDestination(icon: Icon(Icons.home), label: t('হোম')),
          NavigationDestination(icon: Icon(Icons.calendar_month), label: t('বুকিং')),
          NavigationDestination(icon: Icon(Icons.format_list_numbered), label: t('কিউ')),
          NavigationDestination(icon: Icon(Icons.notifications), label: t('বার্তা')),
          NavigationDestination(icon: Icon(Icons.person), label: t('প্রোফাইল')),
        ],
      ),
    ),
    );
  }

  Widget _homeTab(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: banglaMode,
      builder: (context, bangla, _) => ListView(padding: const EdgeInsets.all(20), children: [
      Text(Api.loggedIn ? t('আসসালামু আলাইকুম') + ', ' + Api.userName : t('আসসালামু আলাইকুম, মারুফ'),
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      Text(t('আজকের Appointment'), style: TextStyle(color: Colors.grey)),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              statusChip(t('● ডাক্তার দেখছেন'), const Color(0xFF065F46), const Color(0xFFD1FAE5)),
              Text(Mock.room, style: TextStyle(fontWeight: FontWeight.bold, color: teal)),
            ]),
            const SizedBox(height: 8),
            Text('${Mock.doctor}\n${Mock.department} • ${Mock.hospital}'),
            const SizedBox(height: 12),
            if (Api.loggedIn && !hasLiveToken)
              Text(t('আপনার token এখনো তৈরি হয়নি। Appointment বুক করে check-in করুন।')),
            Row(children: [
              Expanded(child: Column(children: [
                Text(t('এখন চলছে')),
                Text(servingLabel,
                    style: const TextStyle(fontSize: 38, fontWeight: FontWeight.bold, color: teal)),
              ])),
              Expanded(child: Column(children: [
                Text(t('আমার সিরিয়াল')),
                Text(myLabel,
                    style: TextStyle(fontSize: 38, fontWeight: FontWeight.bold, color: teal)),
              ])),
            ]),
            LinearProgressIndicator(
              value: current >= Mock.myToken ? 1 : (current - 100) / (Mock.myToken - 100),
              color: emerald,
              backgroundColor: const Color(0xFFD7E9E5),
              minHeight: 8,
              borderRadius: BorderRadius.circular(999),
            ),
            const SizedBox(height: 8),
            Text(t('আনুমানিক অপেক্ষা: $liveWait মিনিট • সামনে $liveAhead জন'),
                style: const TextStyle(fontSize: 16)),
            bigButton(t('লাইভ সিরিয়াল দেখুন'), () => setState(() => index = 2)),
          ]),
        ),
      ),
      bigButton(t('＋ নতুন Appointment নিন'), () => setState(() => index = 1)),
      Row(children: [
        Expanded(child: softButton(t('সময় বদলান'), () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const ManageAppointmentScreen())))),
        const SizedBox(width: 10),
        Expanded(child: softButton(t('বাতিল করুন'), () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const ManageAppointmentScreen())))),
      ]),
    ]),
    );
  }

  Widget _trackerTab(BuildContext context) {
    // Design er privacy-safe list: C-101, C-102, W-103 (walk-in), C-104 (ami)
    final tokens = <(String, String)>[
      ('C-$current', t('চলছে')),
      if (current < 102) ('C-102', t('অপেক্ষা')),
      if (current < 104) ('W-103', 'Walk-in'),
      ('C-${Mock.myToken}', t('আমি')),
      ('C-105', t('অপেক্ষা')),
    ];
    return ValueListenableBuilder<bool>(
      valueListenable: banglaMode,
      builder: (context, bangla, _) => ListView(padding: const EdgeInsets.all(20), children: [
      Text(t('লাইভ সিরিয়াল'), style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t('আমার token: $myLabel • এখন চলছে: $servingLabel • ${Mock.room}'),
                style: const TextStyle(fontSize: 16)),
            Text(hasLiveToken ? t('Live তথ্য') : t('Mock তথ্য (server পাওয়া যায়নি)'),
                style: const TextStyle(color: Colors.grey, fontSize: 13)),
            Text(t('অপেক্ষা: $liveWait মিনিট'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            Text(t('হিসাব: চলতি রোগীর বাকি ৫ মিনিট + সামনের $ahead জন × ${Mock.avgMinutes} মিনিট গড় সময়') +
                (delay > 0 ? t(' + দেরি $delay মিনিট') : '')),
            const Divider(),
            for (final tok in tokens)
              ListTile(
                dense: true,
                leading: Icon(
                  tok.$2 == t('আমি') ? Icons.person : Icons.confirmation_number,
                  color: tok.$2 == t('আমি') ? teal : Colors.grey,
                ),
                title: Text(tok.$1,
                    style: TextStyle(
                        fontWeight: tok.$2 == t('আমি') ? FontWeight.bold : FontWeight.normal)),
                trailing: statusChip(
                  tok.$2,
                  tok.$2 == t('চলছে')
                      ? const Color(0xFF065F46)
                      : tok.$2 == t('আমি')
                          ? teal
                          : const Color(0xFF92400E),
                  tok.$2 == t('চলছে')
                      ? const Color(0xFFD1FAE5)
                      : tok.$2 == t('আমি')
                          ? const Color(0xFFE0F2EF)
                          : const Color(0xFFFEF3C7),
                ),
              ),
            Text(t('অন্য রোগীর নাম দেখানো হয় না — শুধু token নম্বর।'),
                style: TextStyle(color: Colors.grey, fontSize: 13)),
          ]),
        ),
      ),
      if (!hasLiveToken) ...[
        bigButton(t('পরের রোগী ডাকুন (demo)'), advance, color: emerald),
        bigButton(t('ডাক্তার ১৫ মিনিট দেরি করবেন (demo)'), () {
          setState(() => delay += 15);
          toast(context, t('সময় আবার হিসাব হয়েছে'));
        }, color: amber),
      ],
      softButton(t('পরিবারকে link পাঠান'), () => toast(context, t('সীমিত তথ্যের link তৈরি (mock)'))),
    ]),
    );
  }
}

// ---------- Notifications (design er বার্তা tab) ----------
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.schedule, t('পালা কাছাকাছি'), t('আপনার সামনে মাত্র ২ জন। ${Mock.room}-এর কাছে থাকুন।'), t('৫ মিনিট আগে')),
      (Icons.warning_amber, t('ডাক্তার দেরি করছেন'), t('আনুমানিক সময় ১৫ মিনিট বেড়েছে।'), t('২০ মিনিট আগে')),
      (Icons.check_circle, t('Appointment নিশ্চিত'), t('${Mock.aptRef} • ${Mock.doctor} • ফি ${Mock.fee} টাকা পরিশোধিত।'), t('১ ঘণ্টা আগে')),
    ];
    return ValueListenableBuilder<bool>(
      valueListenable: banglaMode,
      builder: (context, bangla, _) => ListView(padding: const EdgeInsets.all(20), children: [
      Text(t('বার্তা'), style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      for (final it in items)
        Card(child: ListTile(
          leading: CircleAvatar(
              backgroundColor: const Color(0xFFE0F2EF),
              child: Icon(it.$1, color: teal)),
          title: Text(it.$2, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('${it.$3}\n${it.$4}'),
          isThreeLine: true,
        )),
    ]),
    );
  }
}

// ---------- Booking ----------
class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});
  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  String slot = '10:30';
  bool tomorrow = false;
  bool busy = false;
  bool loadingDoctors = false;

  Map<String, dynamic>? get doctor => Api.selectedDoctor;
  String get dateStr => Api.dateString(
      DateTime.now().add(Duration(days: tomorrow ? 1 : 0)));

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (Api.doctors.isNotEmpty) return;
    setState(() => loadingDoctors = true);
    try {
      await Api.loadDoctors();
    } catch (_) {
      Api.online = false;
    }
    if (mounted) setState(() => loadingDoctors = false);
  }

  Future<void> doBook() async {
    if (!Api.loggedIn || doctor == null) {
      // Mock fallback (offline/web)
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => const PaymentScreen()));
      return;
    }
    setState(() => busy = true);
    toast(context, t('Appointment বুক হচ্ছে...'));
    try {
      final appt = await Api.book(
          (doctor!['id'] as num).toInt(), dateStr, slot);
      if (!mounted) return;
      toast(context, t('Appointment বুক হয়েছে (live)'));
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => PaymentScreen(appointment: appt)));
    } catch (e) {
      if (mounted) toast(context, t('বুকিং হয়নি, আবার চেষ্টা করুন'));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget stepDot(int n, String label, bool active) => Column(children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: active ? teal : const Color(0xFFD7E9E5),
            foregroundColor: active ? Colors.white : teal,
            child: Text('$n', style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Text(label, style: const TextStyle(fontSize: 12)),
        ]);
    final d = doctor;
    return ValueListenableBuilder<bool>(
      valueListenable: banglaMode,
      builder: (context, bangla, _) => ListView(padding: const EdgeInsets.all(20), children: [
      Text(t('Appointment বুকিং'), style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        stepDot(1, t('ডাক্তার'), true), stepDot(2, t('সময়'), true), stepDot(3, 'Payment', false),
      ]),
      const SizedBox(height: 8),
      if (loadingDoctors) ...[
        const LinearProgressIndicator(color: teal),
        Text(t('Live server থেকে ডাক্তার আনা হচ্ছে...')),
      ],
      softButton(t('ডাক্তার খুঁজুন'), () async {
        await Navigator.push(context,
            MaterialPageRoute(builder: (_) => const DoctorSearchScreen()));
        if (mounted) setState(() {});
      }),
      Card(child: ListTile(
        leading: CircleAvatar(
            backgroundColor: Color(0xFFE0F2EF),
            child: Icon(Icons.medical_services, color: teal)),
        title: Text(d?['name']?.toString() ?? Mock.doctor,
            style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(d == null
            ? t('কার্ডিওলজি বিশেষজ্ঞ • ${Mock.room} • সকাল ৯টা–১টা • ফি ${Mock.fee} টাকা')
            : '${d['department']} • ${t('রুম')} ${d['roomNo']} • ${d['facilityName']}\n${t('ফি')} ${d['fee']} ${t('টাকা')}'),
        isThreeLine: d != null,
      )),
      Row(children: [
        Expanded(child: ChoiceChip(
          label: Text(t('আজ')),
          selected: !tomorrow,
          selectedColor: const Color(0xFFE0F2EF),
          onSelected: (_) => setState(() => tomorrow = false),
        )),
        const SizedBox(width: 10),
        Expanded(child: ChoiceChip(
          label: Text(t('আগামীকাল')),
          selected: tomorrow,
          selectedColor: const Color(0xFFE0F2EF),
          onSelected: (_) => setState(() => tomorrow = true),
        )),
      ]),
      const SizedBox(height: 6),
      Text('${t('তারিখ')}: $dateStr'),
      Row(children: [
        for (final sl in ['10:30', '11:00', '11:30'])
          Expanded(child: Padding(
            padding: const EdgeInsets.all(4),
            child: ChoiceChip(
              label: Text(sl),
              selected: slot == sl,
              selectedColor: const Color(0xFFE0F2EF),
              onSelected: (_) => setState(() => slot = sl),
            ),
          )),
      ]),
      if (busy) const LinearProgressIndicator(color: teal),
      bigButton(busy ? t('Appointment বুক হচ্ছে...') : t('ধাপ ৩: Payment করুন'),
          busy ? () {} : doBook),
    ]),
    );
  }
}

// ---------- Payment + QR token (design er data) ----------
class PaymentScreen extends StatefulWidget {
  final Map<String, dynamic>? appointment;
  const PaymentScreen({super.key, this.appointment});
  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String method = 'bKash';
  bool paid = false;
  bool busy = false;
  String? tokenLabel;

  Map<String, dynamic>? get appt => widget.appointment ?? Api.lastAppointment;
  int get fee => (Api.selectedDoctor?['fee'] as num? ?? Mock.fee).toInt();
  String get doctorName =>
      Api.selectedDoctor?['name']?.toString() ?? Mock.doctor;
  String get roomText => Api.selectedDoctor == null
      ? Mock.room
      : '${t('রুম')} ${Api.selectedDoctor!['roomNo']}';

  Future<void> doCheckIn() async {
    final a = appt;
    if (a == null || !Api.loggedIn) {
      toast(context, t('Check-in সম্পন্ন — সিরিয়ালে যোগ হয়েছে (mock)'));
      return;
    }
    setState(() => busy = true);
    toast(context, t('Check-in হচ্ছে...'));
    try {
      final data = await Api.demoCheckIn((a['id'] as num).toInt());
      await Api.loadQueue();
      if (!mounted) return;
      setState(() => tokenLabel =
          (data['tokenLabel'] ?? data['token']?['tokenLabel'])?.toString());
      toast(context, t('Check-in সম্পন্ন — live সিরিয়ালে যোগ হয়েছে'));
    } catch (e) {
      if (mounted) toast(context, t('Check-in হয়নি'));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = appt;
    return ValueListenableBuilder<bool>(
      valueListenable: banglaMode,
      builder: (context, bangla, _) => Scaffold(
      appBar: appBar(t('Payment ও QR Token')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Card(child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [Text(t('ডাক্তারের ফি')), Text(t('$fee টাকা'))]),
            Divider(),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(t('মোট'), style: TextStyle(fontWeight: FontWeight.bold)),
              Text(t('$fee টাকা'), style: TextStyle(fontWeight: FontWeight.bold)),
            ]),
            Text(t('Payment এখনো mock, টাকা কাটবে না'),
                style: const TextStyle(color: Colors.grey, fontSize: 13)),
          ]),
        )),
        Wrap(spacing: 8, children: [
          for (final m in ['bKash', 'Nagad', 'Card', 'Counter'])
            ChoiceChip(
              label: Text(m),
              selected: method == m,
              selectedColor: const Color(0xFFE0F2EF),
              onSelected: (_) => setState(() => method = m),
            ),
        ]),
        bigButton(paid ? t('পরিশোধিত ✓') : t('Payment নিশ্চিত করুন'), () {
          setState(() => paid = true);
          toast(context, t('$method দিয়ে $fee টাকা পরিশোধিত (mock)'));
        }, color: emerald),
        Card(child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              statusChip(a == null ? Mock.aptRef : 'APT-${a['id']}',
                  teal, const Color(0xFFE0F2EF)),
              if (paid)
                statusChip(t('পরিশোধিত'), const Color(0xFF065F46), const Color(0xFFD1FAE5)),
            ]),
            if (a != null)
              Text('${t('তারিখ')}: ${a['date']} • ${t('সময়')}: ${a['time']} • ${a['status']}'),
            const SizedBox(height: 12),
            Container(
              width: 170, height: 170,
              decoration: BoxDecoration(
                  border: Border.all(width: 3), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.qr_code_2, size: 160),
            ),
            Text(tokenLabel ?? (a == null ? 'C-${Mock.myToken}' : '—'),
                style: TextStyle(fontSize: 38, fontWeight: FontWeight.bold, color: teal)),
            Text('$doctorName • $roomText'),
            Text(t('হাসপাতালে এসে এই QR scan করে check-in করুন')),
          ]),
        )),
        if (busy) const LinearProgressIndicator(color: teal),
        bigButton(busy ? t('Check-in হচ্ছে...') : t('Demo check-in (reception)'),
            busy ? () {} : doCheckIn),
      ]),
    ),
    );
  }
}

// ---------- Profile (design: bottom-sheet logout) ----------
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: banglaMode,
      builder: (context, bangla, _) => ListView(padding: const EdgeInsets.all(20), children: [
      Text(t('আমার প্রোফাইল'), style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      Card(child: ListTile(
        leading: CircleAvatar(
            backgroundColor: Color(0xFFE0F2EF), child: Icon(Icons.person, color: teal)),
        title: Text(Api.userName, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(t('${Api.userPhone} • রাজশাহী')),
      )),
      Card(child: ListTile(
        leading: Icon(Icons.notifications, color: teal),
        title: Text('Notification'),
        subtitle: Text(t('পালা আসার ১০ মিনিট আগে জানানো হবে')),
      )),
      Card(child: ListTile(
        leading: const Icon(Icons.history, color: teal),
        title: Text(t('আগের Appointment')),
        subtitle: Text(t('২টি সম্পন্ন')),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const HistoryScreen())),
      )),
      Card(child: ListTile(
        leading: const Icon(Icons.star, color: amber),
        title: Text(t('মতামত দিন')),
        subtitle: Text(t('পরামর্শ শেষে rating দিন')),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const FeedbackScreen())),
      )),
      Card(child: ListTile(
        leading: const Icon(Icons.wifi_off, color: teal),
        title: Text(t('App-এর অবস্থা (demo)')),
        subtitle: Text(t('Loading, খালি, offline screen')),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const AppStatesScreen())),
      )),
      Card(child: ListTile(
        leading: const Icon(Icons.language, color: teal),
        title: Text(t('ভাষা')),
        subtitle: Text(banglaMode.value ? 'বাংলা' : 'English'),
        trailing: Switch(
          value: !banglaMode.value,
          onChanged: (v) => banglaMode.value = !v,
        ),
      )),
      bigButton('Logout', () {
        showModalBottomSheet(
          context: context,
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
          builder: (sheetContext) => Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.logout, size: 44, color: crimson),
              const SizedBox(height: 8),
              Text(t('Logout করবেন?'),
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text(t('আবার লগইন করতে OTP লাগবে।')),
              const SizedBox(height: 12),
              bigButton(t('হ্যাঁ, Logout করুন'), () {
                Api.token = null;
                Api.user = null;
                Api.queue = null;
                Navigator.pop(sheetContext);
                Navigator.pushAndRemoveUntil(context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
              }, color: crimson),
              softButton(t('বাতিল'), () => Navigator.pop(sheetContext)),
            ]),
          ),
        );
      }, color: crimson),
    ]),
    );
  }
}


// ---------- Doctor search list ----------
class DoctorSearchScreen extends StatefulWidget {
  const DoctorSearchScreen({super.key});
  @override
  State<DoctorSearchScreen> createState() => _DoctorSearchScreenState();
}

class _DoctorSearchScreenState extends State<DoctorSearchScreen> {
  String query = '';
  bool loading = false;
  bool live = false;
  final mockDoctors = [
    (t('ডা. ফারহানা রহমান'), t('কার্ডিওলজি'), t('রুম ২০৪'), t('৪০০ টাকা'), t('সকাল ৯টা–১টা')),
    (t('ডা. আরিফুল ইসলাম'), t('কার্ডিওলজি'), t('রুম ২০৬'), t('৫০০ টাকা'), t('বিকাল ৪টা–৮টা')),
    (t('ডা. নুসরাত জাহান'), t('মেডিসিন'), t('রুম ১১২'), t('৩০০ টাকা'), t('সকাল ১০টা–২টা')),
    (t('ডা. তানভীর আহমেদ'), t('শিশু বিভাগ'), t('রুম ১১৮'), t('৩৫০ টাকা'), t('সকাল ৯টা–১২টা')),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    try {
      await Api.loadDoctors();
      live = true;
    } catch (_) {
      live = false;
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final q = query.toLowerCase();
    final liveList = Api.doctors.where((d) {
      final m = d as Map;
      return m['name'].toString().toLowerCase().contains(q) ||
          m['department'].toString().toLowerCase().contains(q);
    }).toList();
    final mockList = mockDoctors
        .where((d) => d.$1.contains(query) || d.$2.contains(query))
        .toList();
    return ValueListenableBuilder<bool>(
      valueListenable: banglaMode,
      builder: (context, bangla, _) => Scaffold(
      appBar: appBar(t('ডাক্তার খুঁজুন')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        TextField(
          onChanged: (v) => setState(() => query = v),
          decoration: InputDecoration(
            hintText: t('ডাক্তার বা বিভাগের নাম লিখুন'),
            prefixIcon: const Icon(Icons.search, color: teal),
            filled: true, fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        const SizedBox(height: 10),
        if (loading) ...[
          const LinearProgressIndicator(color: teal),
          Text(t('Live server থেকে ডাক্তার আনা হচ্ছে...')),
        ] else
          Text(live ? t('Live ডাক্তার তালিকা') : t('সার্ভার পাওয়া যায়নি, mock তালিকা'),
              style: const TextStyle(color: Colors.grey, fontSize: 13)),
        if (!loading && live && liveList.isEmpty)
          Card(child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(children: [
              Icon(Icons.search_off, size: 52, color: Colors.grey),
              Text(t('কোনো ডাক্তার পাওয়া যায়নি'),
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              Text(t('নাম বা বিভাগ বদলে আবার খুঁজুন।')),
            ]),
          )),
        if (live)
          for (final d in liveList)
            Card(child: ListTile(
              leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE0F2EF),
                  child: Icon(Icons.medical_services, color: teal)),
              title: Text((d as Map)['name'].toString(),
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                  '${d['department']} • ${t('রুম')} ${d['roomNo']}\n${d['facilityName']} • ${t('ফি')} ${d['fee']} ${t('টাকা')}'),
              isThreeLine: true,
              trailing: FilledButton(
                onPressed: () {
                  Api.selectedDoctor = Map<String, dynamic>.from(d);
                  toast(context, t('${d['name']} বেছে নেওয়া হয়েছে'));
                  Navigator.pop(context);
                },
                child: Text(t('বেছে নিন')),
              ),
            ))
        else
          for (final d in mockList)
            Card(child: ListTile(
              leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE0F2EF),
                  child: Icon(Icons.medical_services, color: teal)),
              title: Text(d.$1, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(t('${d.$2} • ${d.$3}\n${d.$5} • ফি ${d.$4}')),
              isThreeLine: true,
              trailing: FilledButton(
                onPressed: () {
                  toast(context, t('${d.$1} বেছে নেওয়া হয়েছে (mock)'));
                  Navigator.pop(context);
                },
                child: Text(t('বেছে নিন')),
              ),
            )),
      ]),
    ),
    );
  }
}

// ---------- Cancel / reschedule ----------
class ManageAppointmentScreen extends StatefulWidget {
  const ManageAppointmentScreen({super.key});
  @override
  State<ManageAppointmentScreen> createState() => _ManageAppointmentScreenState();
}

class _ManageAppointmentScreenState extends State<ManageAppointmentScreen> {
  String newSlot = t('১২:০০');
  bool cancelled = false;
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: banglaMode,
      builder: (context, bangla, _) => Scaffold(
      appBar: appBar(t('Appointment বদলান / বাতিল')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Card(child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              statusChip(Mock.aptRef, teal, const Color(0xFFE0F2EF)),
              statusChip(cancelled ? t('বাতিল হয়েছে') : t('চলমান'),
                  cancelled ? const Color(0xFF991B1B) : const Color(0xFF065F46),
                  cancelled ? const Color(0xFFFEE2E2) : const Color(0xFFD1FAE5)),
            ]),
            const SizedBox(height: 8),
            Text('${Mock.doctor} • ${Mock.department} • ${Mock.room}'),
            Text(t('তারিখ: ২২ ডিসেম্বর ২০২৬ • সময়: সকাল ১০:৩০ • Token: C-${Mock.myToken}')),
          ]),
        )),
        Text(t('নতুন সময় বেছে নিন'),
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        Wrap(spacing: 8, children: [
          for (final s in [t('১২:০০'), t('১২:৩০'), t('বিকাল ৪:০০'), t('বিকাল ৪:৩০')])
            ChoiceChip(
              label: Text(s),
              selected: newSlot == s,
              selectedColor: const Color(0xFFE0F2EF),
              onSelected: (_) => setState(() => newSlot = s),
            ),
        ]),
        bigButton(t('সময় বদলে নিশ্চিত করুন'), () =>
            toast(context, t('Appointment $newSlot-এ বদলে গেছে (mock)'))),
        const Divider(height: 32),
        Text(t('বাতিল করতে চাইলে কারণ বেছে নিন (ঐচ্ছিক)')),
        Wrap(spacing: 8, children: [
          for (final r in [t('অসুস্থ'), t('কাজ আছে'), t('ভুল করে বুক করেছি'), t('অন্য কারণ')])
            Chip(label: Text(r)),
        ]),
        bigButton(t('Appointment বাতিল করুন'), () {
          showModalBottomSheet(
            context: context,
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
            builder: (sheetContext) => Padding(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.warning_amber, size: 44, color: crimson),
                Text(t('সত্যিই বাতিল করবেন?'),
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text(t('Token C-${Mock.myToken} বাতিল হয়ে যাবে, সিরিয়াল আবার হিসাব হবে।')),
                const SizedBox(height: 12),
                bigButton(t('হ্যাঁ, বাতিল করুন'), () async {
                  Navigator.pop(sheetContext);
                  final a = Api.lastAppointment;
                  if (a != null && Api.loggedIn) {
                    try {
                      await Api.cancel((a['id'] as num).toInt());
                      if (mounted) {
                        setState(() => cancelled = true);
                        toast(context, t('Appointment বাতিল হয়েছে (live)'));
                      }
                    } catch (e) {
                      if (mounted) toast(context, t('বুকিং হয়নি, আবার চেষ্টা করুন'));
                    }
                  } else {
                    setState(() => cancelled = true);
                    toast(context, t('Appointment বাতিল হয়েছে (mock)'));
                  }
                }, color: crimson),
                softButton(t('না, থাকুক'), () => Navigator.pop(sheetContext)),
              ]),
            ),
          );
        }, color: crimson),
      ]),
    ),
    );
  }
}

// ---------- Appointment history ----------
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool loading = false;
  List<dynamic>? items;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!Api.loggedIn) return;
    setState(() => loading = true);
    try {
      items = await Api.myAppointments();
    } catch (_) {
      items = null;
    }
    if (mounted) setState(() => loading = false);
  }

  String doctorName(dynamic doctorId) {
    for (final d in Api.doctors) {
      if ((d as Map)['id'].toString() == doctorId.toString()) {
        return d['name'].toString();
      }
    }
    return '${t('ডাক্তার')} #$doctorId';
  }

  Future<void> doCancel(int id) async {
    toast(context, t('বাতিল হচ্ছে...'));
    try {
      await Api.cancel(id);
      if (!mounted) return;
      toast(context, t('Appointment বাতিল হয়েছে (live)'));
      _load();
    } catch (e) {
      if (mounted) toast(context, t('বুকিং হয়নি, আবার চেষ্টা করুন'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final mockItems = [
      (t('ডা. ফারহানা রহমান'), t('কার্ডিওলজি • ১৫ ডিসেম্বর ২০২৬'), t('সম্পন্ন')),
      (t('ডা. নুসরাত জাহান'), t('মেডিসিন • ২৮ নভেম্বর ২০২৬'), t('সম্পন্ন')),
      (t('ডা. আরিফুল ইসলাম'), t('কার্ডিওলজি • ১০ নভেম্বর ২০২৬'), t('বাতিল হয়েছে')),
    ];
    return ValueListenableBuilder<bool>(
      valueListenable: banglaMode,
      builder: (context, bangla, _) => Scaffold(
      appBar: appBar(t('আগের Appointment')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        if (loading) ...[
          const LinearProgressIndicator(color: teal),
          Text(t('Appointment তালিকা আনা হচ্ছে...')),
        ],
        if (items != null)
          for (final a in items!)
            Card(child: ListTile(
              leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE0F2EF),
                  child: Icon(Icons.event_available, color: teal)),
              title: Text(doctorName((a as Map)['doctorId']),
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                  'APT-${a['id']} • ${a['date']} • ${a['time']}\n${a['status']}'),
              isThreeLine: true,
              trailing: a['status'] == 'booked'
                  ? FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: crimson),
                      onPressed: () => doCancel((a['id'] as num).toInt()),
                      child: Text(t('বাতিল করুন')),
                    )
                  : statusChip(a['status'].toString(), teal,
                      const Color(0xFFE0F2EF)),
            ))
        else if (!loading)
          for (final it in mockItems)
            Card(child: ListTile(
              leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE0F2EF),
                  child: Icon(Icons.event_available, color: teal)),
              title: Text(it.$1, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(it.$2),
              trailing: statusChip(
                it.$3,
                it.$3 == t('সম্পন্ন') ? const Color(0xFF065F46) : const Color(0xFF991B1B),
                it.$3 == t('সম্পন্ন') ? const Color(0xFFD1FAE5) : const Color(0xFFFEE2E2),
              ),
            )),
        softButton(t('মতামত দিন'), () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const FeedbackScreen()))),
      ]),
    ),
    );
  }
}

// ---------- Feedback / rating (design page 5) ----------
class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});
  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  int rating = 5;
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: banglaMode,
      builder: (context, bangla, _) => Scaffold(
      appBar: appBar(t('মতামত দিন')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Card(child: ListTile(
          leading: CircleAvatar(
              backgroundColor: Color(0xFFE0F2EF),
              child: Icon(Icons.medical_services, color: teal)),
          title: Text(Mock.doctor, style: TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(t('${Mock.department} • ${Mock.room} • পরামর্শ শেষ')),
        )),
        Text(t('সেবা কেমন ছিল?'),
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (int i = 1; i <= 5; i++)
            IconButton(
              iconSize: 44,
              onPressed: () => setState(() => rating = i),
              icon: Icon(i <= rating ? Icons.star : Icons.star_border,
                  color: amber),
            ),
        ]),
        Center(child: Text(t('$rating / ৫'),
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
        const SizedBox(height: 10),
        Wrap(spacing: 8, children: [
          for (final t in [t('সময়মতো ডেকেছেন'), t('ভালো করে বুঝিয়েছেন'), t('অপেক্ষা কম ছিল'), t('আরও ভালো হতে পারে')])
            Chip(label: Text(t)),
        ]),
        field(t('আপনার মতামত লিখুন (ঐচ্ছিক)')),
        bigButton(t('মতামত পাঠান'), () {
          toast(context, t('ধন্যবাদ! $rating star মতামত পাঠানো হয়েছে (mock)'));
          Navigator.pop(context);
        }),
      ]),
    ),
    );
  }
}

// ---------- Loading / empty / offline states ----------
class AppStatesScreen extends StatelessWidget {
  const AppStatesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    Widget stateCard(IconData icon, String title, String sub, Widget action) =>
        Card(child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(children: [
            Icon(icon, size: 56, color: teal),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(sub, textAlign: TextAlign.center),
            const SizedBox(height: 10),
            action,
          ]),
        ));
    return ValueListenableBuilder<bool>(
      valueListenable: banglaMode,
      builder: (context, bangla, _) => Scaffold(
      appBar: appBar(t('App-এর অবস্থা')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        stateCard(Icons.hourglass_top, t('লোড হচ্ছে...'),
            t('সিরিয়ালের তথ্য আনা হচ্ছে, একটু অপেক্ষা করুন।'),
            const CircularProgressIndicator(color: teal)),
        stateCard(Icons.event_busy, t('কোনো Appointment নেই'),
            t('আপনার এখন কোনো Appointment নেই। নতুন Appointment নিন।'),
            bigButton(t('Appointment নিন'), () => Navigator.pop(context))),
        stateCard(Icons.wifi_off, t('ইন্টারনেট নেই'),
            t('শেষ দেখা সিরিয়াল: C-101 চলছে, আপনার C-${Mock.myToken}।\nNet ফিরলেই live update হবে।'),
            bigButton(t('আবার চেষ্টা করুন'), () =>
                toast(context, t('আবার চেষ্টা করা হচ্ছে (mock)')), color: amber)),
        stateCard(Icons.error_outline, t('কিছু ভুল হয়েছে'),
            t('তথ্য আনা যায়নি। আবার চেষ্টা করুন, না হলে রিসেপশনে যোগাযোগ করুন।'),
            softButton(t('আবার চেষ্টা করুন'), () =>
                toast(context, t('আবার চেষ্টা করা হচ্ছে (mock)')))),
      ]),
    ),
    );
  }
}

// ---------- Doctor (design: queue list + finish/next) ----------
class DoctorScreen extends StatefulWidget {
  const DoctorScreen({super.key});
  @override
  State<DoctorScreen> createState() => _DoctorScreenState();
}

class _DoctorScreenState extends State<DoctorScreen> {
  int current = 101;
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: banglaMode,
      builder: (context, bangla, _) => Scaffold(
      appBar: appBar(t('ডাক্তারের কনসোল')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Text(t('${Mock.doctor} • ${Mock.department} • ${Mock.room}\nআজ check-in করেছেন ১৮ জন')),
        Card(child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            Text(t('এখন দেখছেন')),
            Text('C-$current',
                style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: teal)),
            statusChip(t('চলছে — ৪ মিনিট'), const Color(0xFF065F46), const Color(0xFFD1FAE5)),
          ]),
        )),
        Row(children: [
          Expanded(child: bigButton(t('রোগী শেষ'), () =>
              toast(context, t('C-$current শেষ হয়েছে (mock)')))),
          const SizedBox(width: 10),
          Expanded(child: bigButton(t('পরবর্তী রোগী'), () {
            if (current < 106) setState(() => current++);
            toast(context, t('এখন C-$current'));
          }, color: emerald)),
        ]),
        Text(t('Check-in করা সিরিয়াল'),
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        for (int tok = current; tok <= current + 4; tok++)
          Card(child: ListTile(
            dense: true,
            leading: const Icon(Icons.confirmation_number, color: teal),
            title: Text(tok == 103 ? 'W-103 (Walk-in)' : 'C-$tok'),
            trailing: statusChip(
              tok == current ? t('চলছে') : t('অপেক্ষা'),
              tok == current ? const Color(0xFF065F46) : const Color(0xFF92400E),
              tok == current ? const Color(0xFFD1FAE5) : const Color(0xFFFEF3C7),
            ),
          )),
        Row(children: [
          Expanded(child: bigButton(t('১০ মিনিট বিরতি'), () =>
              toast(context, t('বিরতি চালু (mock)')), color: amber)),
          const SizedBox(width: 10),
          Expanded(child: bigButton(t('+১৫ মিনিট দেরি'), () =>
              toast(context, t('দেরি জানানো হয়েছে (mock)')), color: amber)),
        ]),
        softButton('Queue Pause', () => toast(context, t('Queue সাময়িক বন্ধ (mock)'))),
      ]),
    ),
    );
  }
}

// ---------- Reception (design: walk-in/emergency upore, QR card, missed) ----------
class ReceptionScreen extends StatelessWidget {
  const ReceptionScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: banglaMode,
      builder: (context, bangla, _) => Scaffold(
      appBar: appBar(t('রিসেপশন ডেস্ক')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Row(children: [
          Expanded(child: bigButton('Walk-in Token', () =>
              toast(context, 'Walk-in token W-207 (mock)'))),
          const SizedBox(width: 10),
          Expanded(child: bigButton('Emergency', () =>
              toast(context, t('কারণ লিখে priority দিন (mock)')), color: crimson)),
        ]),
        Card(child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            const Icon(Icons.qr_code_scanner, size: 64, color: teal),
            Text(t('QR Scan করে Check-in'),
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(t('সর্বশেষ scan: C-105 • ${Mock.aptRef}')),
            bigButton(t('Scan করুন'), () =>
                toast(context, t('QR scan সফল — C-105 check-in (mock)'))),
          ]),
        )),
        Card(child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            statusChip(t('জরুরি'), const Color(0xFF991B1B), const Color(0xFFFEE2E2)),
            Text(t('Emergency priority দিতে কারণ লিখতে হবে, কে দিল তা log-এ থাকবে।')),
            field(t('জরুরি কারণ')),
            bigButton(t('Emergency Priority দিন'), () =>
                toast(context, t('Emergency priority + log হয়েছে (mock)')), color: crimson),
          ]),
        )),
        Card(child: ListTile(
          leading: const Icon(Icons.history, color: amber),
          title: Text('Missed token: C-102'),
          subtitle: Text(t('+2 সিরিয়াল পেছনে ফিরিয়ে আনা হবে')),
          trailing: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: amber),
            onPressed: () => toast(context, t('C-102 কে +2 করে ফিরিয়ে আনা হয়েছে (mock)')),
            child: Text(t('ফিরিয়ে আনুন')),
          ),
        )),
      ]),
    ),
    );
  }
}

// ---------- Admin (design er stats) ----------
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});
  @override
  Widget build(BuildContext context) {
    Widget stat(String label, String value) => Expanded(
          child: Card(child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(children: [
              Text(value,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: teal)),
              Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13)),
            ]),
          )),
        );
    Widget row(String a, String b) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Text(a), Text(b, style: const TextStyle(fontWeight: FontWeight.bold))]),
        );
    return ValueListenableBuilder<bool>(
      valueListenable: banglaMode,
      builder: (context, bangla, _) => Scaffold(
      appBar: appBar(t('অ্যাডমিন প্যানেল')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Row(children: [
          stat(t('গড় অপেক্ষা (মিনিট)'), t('১৮.৪')),
          stat(t('অনুমানের সঠিকতা'), t('৮৬.২%')),
        ]),
        Row(children: [
          stat(t('আজকের Appointment'), t('১২৪')),
          stat('Missed token', t('৭')),
        ]),
        Card(child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            row('Check-in window', t('৩০ মিনিট আগে')),
            row('Missed token policy', t('+2 সিরিয়াল পেছনে')),
            row(t('জরুরি priority'), t('অনুমোদন লাগবে')),
          ]),
        )),
        Card(child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Staff Audit Log', style: TextStyle(fontWeight: FontWeight.bold)),
            Text(t('১০:১২ — রিসেপশন C-102 missed থেকে ফিরিয়েছেন')),
            Text(t('১০:০৫ — ডাক্তার ১৫ মিনিট দেরি জানিয়েছেন')),
          ]),
        )),
      ]),
    ),
    );
  }
}
