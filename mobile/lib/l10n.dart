import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Very small i18n layer: English text is the key, Arabic translations live in [_ar].
/// `t('Login')` → 'تسجيل الدخول' when Arabic is selected.
/// `tf('{n} days left', {'n': 3})` fills placeholders after translating.
final appLang = ValueNotifier<String>('en');

bool get isAr => appLang.value == 'ar';

Future<void> loadLanguage() async {
  final p = await SharedPreferences.getInstance();
  appLang.value = p.getString('lang') ?? 'en';
}

Future<void> setLanguage(String code) async {
  appLang.value = code;
  // Rebuild every widget so all texts pick up the new language.
  void rebuild(Element e) {
    e.markNeedsBuild();
    e.visitChildren(rebuild);
  }
  WidgetsBinding.instance.addPostFrameCallback((_) => WidgetsBinding.instance.rootElement?.visitChildren(rebuild));
  final p = await SharedPreferences.getInstance();
  await p.setString('lang', code);
}

String t(String en) => isAr ? (_ar[en] ?? en) : en;

String tf(String en, Map<String, Object?> values) {
  var s = t(en);
  values.forEach((k, v) => s = s.replaceAll('{$k}', '$v'));
  return s;
}

/// Language switch button (EN / ع)
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => setLanguage(isAr ? 'en' : 'ar'),
      icon: const Icon(Icons.translate, size: 18),
      label: Text(isAr ? 'English' : 'العربية'),
    );
  }
}

const Map<String, String> _ar = {
  // ---------- common ----------
  'Waste2Worth': 'Waste2Worth',
  'Cancel': 'إلغاء', 'Confirm': 'تأكيد', 'Save': 'حفظ', 'Saved': 'اتحفظ', 'OK': 'تمام', 'Continue': 'كمّل',
  'Try again': 'جرّب تاني', 'Could not load data': 'مقدرناش نحمّل البيانات', 'Could not load branches': 'مقدرناش نحمّل الفروع',
  'Required': 'مطلوب', 'Invalid': 'مش صح', 'View all': 'شوف الكل', 'Today': 'النهارده', 'Active': 'شغّال', 'Urgent': 'مستعجل',
  'History': 'اللي فات', 'Status': 'الحالة', 'EGP': 'ج', 'kg': 'كيلو',
  'Home': 'الرئيسية', 'Inventory': 'المخزن', 'Donations': 'التبرعات', 'Reports': 'التقارير', 'Profile': 'حسابي',
  'Notifications': 'الإشعارات', 'Sign out': 'خروج', 'Sign out?': 'عايز تخرج؟', 'You will need to log in again.': 'هتحتاج تسجّل دخول تاني.',
  'Your profile is not ready yet.': 'حسابك لسه مش جاهز.',
  // ---------- categories ----------
  'Bakery': 'عيش ومخبوزات', 'Dairy': 'ألبان', 'Fruits': 'فاكهة', 'Meat': 'لحوم', 'Vegetables': 'خضار', 'Prepared Food': 'أكل جاهز',
  // ---------- statuses / codes ----------
  'Expired': 'خلصت صلاحيته', 'Critical': 'خطر', 'Warning': 'خلّي بالك', 'Ok': 'تمام', 'Fresh': 'فريش', 'All': 'الكل',
  'Available': 'متاح', 'Matched': 'اتوصّل لجمعية', 'Picked up': 'اتاستلم', 'Delivered': 'وصل', 'Cancelled': 'اتلغى',
  'Proposed': 'مستني الرد', 'Accepted': 'اتقبل', 'Rejected': 'اترفض', 'Completed': 'خلص', 'Suggested': 'مقترح', 'Approved': 'اتوافق عليه',
  'Scheduled': 'متجدول', 'In transit': 'في السكة', 'Failed': 'فشل', 'Pending': 'تحت المراجعة', 'Verified': 'موثّقة',
  'Suspended': 'موقوف', 'Open': 'فاتح', 'Closed': 'قافل', 'Inactive': 'مش شغّال', 'On leave': 'أجازة', 'Terminated': 'ساب الشغل',
  'Passed': 'عدّى', 'Good': 'كويس', 'Acceptable': 'مقبول', 'Damaged': 'بايظ', 'Unsafe': 'مش آمن',
  'Overproduction': 'اتعمل زيادة', 'Low demand': 'محدش طلبه', 'Storage issue': 'مشكلة في التخزين', 'Spoiled': 'باظ',
  'Plate waste': 'بواقي أطباق', 'Other': 'حاجة تانية', 'Restaurant': 'مطعم', 'Hotel': 'فندق', 'Supermarket': 'سوبر ماركت',
  'Cafeteria': 'كافيتريا', 'Cloud kitchen': 'مطبخ أونلاين', 'Household': 'بيت', 'Admin': 'أدمن', 'Food provider': 'مقدّم أكل',
  'Staff': 'موظف', 'Charity': 'جمعية خيرية', 'Driver': 'سواق',
  // ---------- auth ----------
  'Welcome back': 'أهلاً بيك تاني', 'Sign in to keep good food out of the bin': 'سجّل دخول وخلّينا ننقذ الأكل من الزبالة',
  'Email': 'الإيميل', 'Password': 'الباسورد', 'Forgot password?': 'نسيت الباسورد؟', 'Login': 'دخول',
  "Don't have an account?": 'معندكش حساب؟', 'Register': 'اعمل حساب', 'Enter a valid email': 'اكتب إيميل صح',
  'At least 6 characters': '6 حروف على الأقل', 'At least 8 characters': '8 حروف على الأقل',
  'Reset your password': 'غيّر الباسورد',
  'Enter the email you registered with and we will send you a reset link.': 'اكتب الإيميل اللي سجلت بيه وهنبعتلك لينك تغيّر بيه الباسورد.',
  'Check your inbox – we sent you a link to choose a new password.': 'بص على الإيميل – بعتنالك لينك تختار بيه باسورد جديد.',
  'Send reset link': 'ابعت اللينك', 'Back to login': 'ارجع لتسجيل الدخول',
  'Step {n} of 2': 'خطوة {n} من 2', 'Join Waste2Worth': 'انضم لـ Waste2Worth',
  'Choose how you want to make an impact': 'اختار هتساعد إزاي',
  'Food Provider': 'مقدّم أكل', 'Charity Organization': 'جمعية خيرية', 'Delivery Driver': 'سواق توصيل',
  'Track inventory and surplus, forecast demand and donate before food goes to waste.':
      'تابع المخزن والأكل الزيادة، واعرف الطلب هيبقى قد إيه، واتبرع قبل ما الأكل يترمي.',
  'Receive ready-to-pickup food donations and support people in need.': 'استقبل تبرعات أكل جاهزة وساعد الناس اللي محتاجة.',
  'Pick up surplus food and deliver it safely to charities.': 'استلم الأكل الزيادة ووصّله للجمعيات بأمان.',
  'Restaurants': 'مطاعم', 'Supermarkets': 'سوبر ماركت', 'Hotels & Cafes': 'فنادق وكافيهات', 'Homes': 'بيوت', 'Food banks': 'بنوك طعام',
  'Shelters': 'دور رعاية', 'NGOs': 'جمعيات أهلية', 'Volunteers': 'متطوعين', 'Couriers': 'مناديب توصيل',
  'Create your account': 'اعمل حسابك', 'First name': 'الاسم الأول', 'Last name': 'اسم العيلة', 'Charity name': 'اسم الجمعية',
  'Phone (e.g. +201012345678)': 'الموبايل (مثلاً 01012345678)', 'Digits only, 8–15': 'أرقام بس، من 8 لـ 15 رقم',
  'Create account': 'اعمل الحساب', 'Confirm your email': 'أكّد الإيميل بتاعك',
  'We sent a confirmation link to {email}. Open it, then log in.': 'بعتنا لينك تأكيد على {email}. افتحه وبعدين سجّل دخول.',
  // ---------- dashboard ----------
  'Good morning': 'صباح الخير', 'Good afternoon': 'مساء الخير', 'Good evening': 'مساء الخير',
  'Unusual waste spike': 'الهدر زاد فجأة',
  '{kg} kg wasted on {date} (normal limit {limit} kg). Check storage & preparation.':
      'اترمى {kg} كيلو يوم {date} (العادي لحد {limit} كيلو). بص على التخزين والتحضير.',
  'Batches in stock': 'دفعات في المخزن', 'Available quantity': 'الكمية المتاحة', 'Expiring soon': 'صلاحيتها قربت تخلص',
  'CO₂ avoided (all)': 'CO₂ اتوفّر (الكل)', 'Add stock': 'زوّد مخزن', 'Donate': 'اتبرع', 'Expiry alerts': 'تنبيهات الصلاحية',
  'Nothing is close to expiry 👏': 'مفيش حاجة صلاحيتها قربت تخلص 👏', '{n} days left': 'فاضل {n} يوم',
  'Waste trend (this branch)': 'الهدر ماشي إزاي (الفرع ده)', 'Where does waste come from?': 'الهدر جاي منين؟',
  'No waste recorded yet': 'لسه مفيش هدر متسجل', 'Impact': 'الأثر', '{kg} kg rescued': 'اتنقذ {kg} كيلو',
  '{p}% of surplus diverted from the bin': '{p}% من الأكل الزيادة مراحش الزبالة',
  'Rescued vs. wasted across all organizations · {n} verified charities': 'اللي اتنقذ مقابل اللي اترمى في كل الأماكن · {n} جمعيات موثّقة',
  'AI models active': 'الذكاء الاصطناعي شغّال',
  'Waste-risk accuracy {a}% · Demand forecast error {e}%': 'دقة توقع الهدر {a}% · خطأ توقع الطلب {e}%',
  'Tested on 456k real orders: {p}% less over-preparation': 'اتجرّب على 456 ألف أوردر حقيقي: تحضير زيادة أقل بـ {p}%',
  // ---------- inventory ----------
  'Expiry Alerts': 'تنبيهات الصلاحية', 'Take action before food goes to waste.': 'اتصرّف قبل ما الأكل يترمي.',
  'Search item, batch or category': 'دوّر بالصنف أو الدفعة أو النوع', 'No items here': 'مفيش أصناف هنا',
  'Remaining: ': 'الباقي: ', 'Expiry: {date}': 'الصلاحية: {date}', 'Record waste': 'سجّل هدر', 'Waste recorded': 'الهدر اتسجل',
  '{qty} {unit} in stock': '{qty} {unit} في المخزن', 'Quantity wasted': 'الكمية اللي اترمت', 'Notes (optional)': 'ملاحظات (لو حابب)',
  'Enter a quantity greater than 0': 'اكتب كمية أكبر من صفر', 'Quantity is more than what is in stock': 'الكمية أكتر من اللي في المخزن',
  'Add inventory': 'زوّد مخزن', 'Food item': 'الصنف', 'Choose an item': 'اختار صنف', 'Batch number': 'رقم الدفعة',
  'Quantity': 'الكمية', 'Unit price': 'سعر الوحدة', 'Must be > 0': 'لازم أكبر من صفر', 'Received': 'اتاستلم يوم',
  'Expiry': 'بيخلص يوم', 'Save batch': 'احفظ الدفعة', 'Stock added': 'المخزن اتزوّد',
  'Expiry date cannot be before the received date': 'تاريخ الصلاحية مينفعش يبقى قبل تاريخ الاستلام',
  // ---------- donations ----------
  'New donation': 'تبرع جديد', 'Food rescued': 'أكل اتنقذ', 'No donations here yet': 'لسه مفيش تبرعات هنا',
  'Pickup by {date}': 'الاستلام قبل {date}', 'Tap to find the best charity': 'دوس عشان نلاقي أنسب جمعية',
  'Create donation': 'اعمل تبرع', 'Pickup window': 'وقت الاستلام', 'Notes for the charity': 'ملاحظات للجمعية',
  'Surplus food in good condition': 'أكل زيادة وحالته كويسة', 'Choose surplus items': 'اختار الأكل الزيادة',
  'Choose at least one item': 'اختار صنف واحد على الأقل', 'Find charities ({n} items)': 'دوّر على جمعيات ({n} أصناف)',
  'Check the quantity of {item} (max {max})': 'راجع كمية {item} (أقصى حاجة {max})', 'expires {date}': 'بيخلص {date}',
  'Donation matching': 'ترشيح الجمعيات', 'ACTIVE MATCHMAKING': 'ترشيح ذكي شغّال',
  'The most suitable charities for this surplus batch': 'أنسب جمعيات للأكل الزيادة ده', 'Batch': 'الدفعة', 'Category': 'النوع',
  'Top recommended ({n})': 'الأكثر ترشيحاً ({n})', 'score = need 40 · distance 35 · capacity 25': 'النقط = الاحتياج 40 · المسافة 35 · السعة 25',
  'No verified charities with a location yet.': 'لسه مفيش جمعيات موثّقة ومتحدد مكانها.', '{km} km away': 'على بُعد {km} كم',
  '{n}% match': 'مناسبة {n}%', '{n} beneficiaries': '{n} مستفيد',
  'Why this match: {reason}; {km} km from the branch.': 'ليه اترشحت: {reason}؛ وبعيدة {km} كم عن الفرع.',
  'close by and has capacity': 'قريبة وعندها مكان', 'needs {cats}': 'محتاجة {cats}', 'Select charity': 'اختار الجمعية',
  'Offer to {name}?': 'نعرض التبرع على {name}؟', 'Offer': 'اعرض',
  '{qty} kg will be offered. The charity confirms and a driver is assigned.': 'هنعرض {qty} كيلو. الجمعية هتأكد وبعدين هيتحدد سواق.',
  'Donation offered to {name}': 'التبرع اتعرض على {name}',
  // ---------- reports ----------
  'Waste analysis': 'تحليل الهدر', 'Forecast': 'التوقعات', 'Discounts': 'الخصومات', 'Last {n} records': 'آخر {n} تسجيل',
  'Top root cause': 'أكبر سبب', 'Waste by reason': 'الهدر حسب السبب', 'Recent waste records': 'آخر هدر اتسجل',
  'No forecast yet': 'لسه مفيش توقعات', 'Forecasts for this branch will appear here.': 'توقعات الفرع ده هتظهر هنا.',
  'SMART LOGISTICS': 'تخطيط ذكي', 'Model {m}': 'الموديل {m}', 'Predict demand and plan your stock smarter.': 'اعرف الطلب هيبقى قد إيه وخطط لمخزنك صح.',
  'Predicted (next days)': 'المتوقع (الأيام الجاية)', 'Model accuracy (test set)': 'دقة الموديل (في الاختبار)',
  'Demand velocity': 'حركة الطلب', ' Predicted   ': ' المتوقع   ', ' Actual': ' الحقيقي', 'Category forecast': 'التوقع حسب النوع',
  'avg. confidence {n}%': 'متوسط الثقة {n}%', 'Prepare about {n} units / day': 'حضّر حوالي {n} وحدة في اليوم',
  'Smart discount suggestions': 'اقتراحات خصم ذكية',
  'Items expiring within 4 days get 15–50% off so they sell before they become waste.':
      'الأصناف اللي صلاحيتها هتخلص خلال 4 أيام ياخدوا خصم من 15 لـ 50% عشان يتباعوا قبل ما يترموا.',
  'Scan inventory now': 'افحص المخزن دلوقتي', '{n} new suggestions': '{n} اقتراحات جديدة',
  'No discount suggestions right now': 'مفيش اقتراحات خصم دلوقتي', 'Reject': 'ارفض', 'Approve': 'وافق', 'Discount approved': 'الخصم اتوافق عليه',
  // ---------- profile / management ----------
  'Edit profile': 'عدّل بياناتك', 'Organizations & branches': 'الأماكن والفروع', 'Staff management': 'إدارة الموظفين',
  'Charity directory': 'دليل الجمعيات', 'Profile updated': 'البيانات اتعدّلت', 'Names cannot be empty': 'الأسامي مينفعش تبقى فاضية',
  'Waste2Worth v1.0 · Phase 3': 'Waste2Worth نسخة 1.0 · المرحلة 3', 'Language': 'اللغة',
  'Opening hours: {h}': 'مواعيد الشغل: {h}', 'Status: {s}': 'الحالة: {s}', 'Reg. {n}': 'سجل {n}',
  'Add staff': 'ضيف موظف', 'Edit staff': 'عدّل موظف', 'Full name': 'الاسم بالكامل', 'Job title': 'الوظيفة',
  'Salary (EGP)': 'المرتب (جنيه)', 'Name and job title are required': 'الاسم والوظيفة مطلوبين', 'since {date}': 'من {date}',
  'Search by name, city or food type': 'دوّر بالاسم أو المدينة أو نوع الأكل', '{n} beneficiaries\nNeeds: {needs}': '{n} مستفيد\nمحتاجة: {needs}',
  'Registration: {n}': 'رقم التسجيل: {n}', 'Contact: {n}': 'التواصل: {n}', 'Address: {n}': 'العنوان: {n}',
  'Capacity: {n} beneficiaries': 'السعة: {n} مستفيد',
  "You're all caught up": 'مفيش جديد', 'Alerts about expiry, waste spikes and donations show here.': 'تنبيهات الصلاحية والهدر والتبرعات هتظهر هنا.',
  // ---------- charity ----------
  'Offers': 'العروض', 'No charity profile': 'مفيش ملف جمعية', 'Your account is not linked to a charity profile yet.': 'حسابك لسه مش مربوط بجمعية.',
  'Food offers': 'عروض الأكل', 'Accept a donation and a driver will deliver it to you.': 'اقبل التبرع وسواق هيوصلهولك.',
  'Your charity is waiting for admin verification. You can see offers but cannot accept them yet.': 'الجمعية لسه مستنية الأدمن يوثّقها. تقدر تشوف العروض بس مش هتقدر تقبلها دلوقتي.',
  'Needs action': 'محتاج تصرّف',
  'Use soon': 'استخدمه قريب',
  'No stock yet. Add your first batch to start tracking expiry dates.': 'لسه مفيش مخزن. زوّد أول دفعة عشان نبدأ نتابع الصلاحية.',
  'Expires today': 'بيخلص النهارده',
  'Expires': 'بيخلص يوم',
  'AI risk: {level}': 'توقع الهدر: {level}',
  'Details': 'التفاصيل',
  'AI waste risk': 'توقع الهدر (AI)',
  'Expected leftover': 'هيفضل من غير بيع',
  'This food has expired, so it cannot be donated. Record it as waste instead.': 'الأكل ده صلاحيته خلصت، فمينفعش يتبرّع بيه. سجّله هدر بدل كده.',
  'Expired food cannot be donated': 'الأكل اللي صلاحيته خلصت مينفعش يتبرّع بيه',
  '{q} of {item} recorded as waste – {left} left': 'اتسجل {q} هدر من {item} – فاضل {left}',
  '{qty} in stock': 'موجود {qty}',
  'All of it': 'كله',
  'Half': 'النص',
  'Quarter': 'الربع',
  'Choose the food item first – start typing its name.': 'اختار الصنف الأول – ابدأ اكتب اسمه.',
  'The expiry date is before the received date. Pick a later expiry date.': 'تاريخ الصلاحية قبل تاريخ الاستلام. اختار تاريخ صلاحية بعده.',
  '{q} of {item} added to stock': 'اتضاف {q} {item} للمخزن',
  'What did you receive?': 'استلمت إيه؟',
  'Start typing, e.g. Tomatoes': 'ابدأ اكتب، مثلًا طماطم',
  'How much?': 'الكمية قد إيه؟',
  'When does it expire?': 'بيخلص إمتى؟',
  'Tomorrow': 'بكرة',
  '{n} days': '{n} يوم',
  'More details (optional)': 'تفاصيل أكتر (اختياري)',
  'Used for discount suggestions': 'بنستخدمه في اقتراح الخصومات',
  'Enter a price of 0 or more': 'اكتب سعر 0 أو أكتر',
  'Save and add another': 'احفظ وزوّد دفعة تانية',
  'Wasted this month': 'هدر الشهر ده',
  '{n} batches expire today or have expired': '{n} دفعات بتخلص النهارده أو خلصت',
  'Waste was unusually high on {date}': 'الهدر زاد عن العادي يوم {date}',
  'Take action': 'اتصرّف',
  'View reports': 'شوف التقارير',
  'Use these first': 'استخدم دول الأول',
  'Only {n} left in this batch – the rest is already in other donations. Lower the quantity.': 'فاضل {n} بس في الدفعة دي – الباقي متوعود بيه في تبرعات تانية. قلّل الكمية.',
  'This batch expires before the pickup time. Choose a shorter pickup time.': 'الدفعة دي هتخلص قبل ميعاد الاستلام. اختار وقت استلام أقرب.',
  'The quantity is more than what is in stock. Lower it.': 'الكمية أكبر من اللي في المخزن. قلّلها.',
  'Record a food-safety check that passes before pickup.': 'سجّل فحص سلامة الأكل ولازم يعدّي قبل الاستلام.',
  'Wrong email or password. Check them and try again.': 'الإيميل أو الباسورد غلط. راجعهم وجرّب تاني.',
  'No internet connection. Check your connection and try again.': 'مفيش إنترنت. اتأكد من الاتصال وجرّب تاني.',
  'Some values are not valid. Check the numbers and dates.': 'فيه قيم مش مظبوطة. راجع الأرقام والتواريخ.',
  'unit:kg': 'كيلو',
  'unit:g': 'جرام',
  'unit:l': 'لتر',
  'unit:ml': 'ملّي',
  'unit:piece': 'قطعة',
  'unit:meal': 'وجبة',
  'unit:box': 'علبة',
  'Donations received': 'تبرعات وصلت', 'Food received': 'أكل وصل', 'Nothing received yet': 'لسه موصلش حاجة',
  'No new offers right now': 'مفيش عروض جديدة دلوقتي', 'Total {qty} kg · pickup by {date}': 'الإجمالي {qty} كيلو · الاستلام قبل {date}',
  'Match score {n}%': 'مناسبة {n}%', 'driver not assigned yet': 'لسه مفيش سواق', 'Decline': 'ارفض', 'Accept': 'اقبل',
  'Accepted – a driver will be assigned': 'اتقبل – هيتحدد سواق قريب',
  'An admin must verify your charity before it appears in donation matching.': 'لازم الأدمن يوثّق الجمعية الأول عشان تظهر في الترشيحات.',
  'What food do you need?': 'محتاجين أكل إيه؟', 'Beneficiaries served': 'عدد المستفيدين', 'Street': 'الشارع', 'City': 'المدينة',
  'Profile saved': 'البيانات اتحفظت',
  // ---------- chef chatbot ----------
  'Ask the Chef': 'اسأل الشيف', 'Recipes from what you have': 'أكلات من الحاجات اللي عندك',
  "Hi! I'm your Waste2Worth chef 👩‍🍳 Tell me what food you have and I'll suggest what you can cook with it, so nothing goes to waste.":
      'أهلاً! أنا شيف Waste2Worth 👩‍🍳 قولّي عندك أكل إيه وأنا أقولك تعمل بيه إيه، عشان مفيش حاجة تترمي.',
  "I didn't recognise any ingredients 🤔 Try something like: eggs, tomatoes and cheese.": 'مفهمتش عندك إيه 🤔 جرّب تكتب مثلاً: بيض وطماطم وجبنة.',
  "I couldn't find a recipe with {items} 😅 Add one or two more ingredients.": 'ملقيتش أكلة بـ {items} 😅 زوّد حاجة أو اتنين كمان.',
  'Here is what you can cook with {items}:': 'دي أكلات تقدر تعملها بـ {items}:',
  'Use what is expiring soon: {items}': 'عايز أستخدم الحاجات اللي صلاحيتها قربت تخلص: {items}',
  'Use what is expiring': 'استخدم اللي قرب يخلص', 'Quick (≤ 30 min)': 'سريع (≤ 30 دقيقة)',
  'Eggs, tomatoes, cheese': 'بيض، طماطم، جبنة', 'Chicken, rice, onion': 'فراخ، رز، بصل', 'Bananas, milk': 'موز، لبن',
  'e.g. I have eggs, potatoes and onion': 'مثلاً: عندي بيض وبطاطس وبصل', 'The chef is thinking…': 'الشيف بيفكر…',
  'min': 'دقيقة', '{n}% you have': 'عندك {n}%', 'You have everything you need ✅': 'عندك كل الحاجات ✅',
  'You still need: {items}': 'ناقصك: {items}', 'Recipe': 'الوصفة', 'Recipe not found': 'الوصفة مش موجودة',
  'Ingredients': 'المكونات', 'Steps': 'الخطوات', 'Recipe source: food.com (via Hugging Face retrieval-cook-50k)': 'مصدر الوصفات: food.com (من Hugging Face)',
  'Ask the chef': 'اسأل الشيف',
  "I don't have recipes with {items} yet – my recipe book is international, so I'll suggest using the rest.": 'لسه معنديش وصفات فيها {items} – الوصفات عندي عالمية، فهقترحلك على الحاجات التانية.',
  '⚠️ Check the food is still good (smell, look, storage) before cooking. Expired food is never suggested.': '⚠️ اتأكد إن الأكل لسه سليم (الريحة والشكل والتخزين) قبل ما تطبخ. الأكل اللي صلاحيته خلصت عمري ما هقترحه.',
  'Recipes with pork or alcohol are hidden, and you can filter by breakfast, main dish, desserts or vegetarian below.': 'الوصفات اللي فيها لحم خنزير أو كحول مش بتظهر، وتقدر تختار تحت: فطار، أكلة أساسية، حلو، أو نباتي.',
  'Breakfast': 'فطار', 'Main dish': 'أكلة أساسية', 'Desserts': 'حلو', 'Vegetarian': 'نباتي',
  'AI waste risk: {level}': 'توقع الهدر: {level}', 'High': 'عالي', 'Medium': 'متوسط', 'Low': 'قليل',
  'Expected leftover: {qty} {unit}': 'هيفضل حوالي {qty} {unit} من غير بيع', 'High AI waste risk': 'خطر هدر عالي (AI)',
  'Refresh forecast': 'حدّث التوقعات', 'Forecast updated': 'التوقعات اتحدّثت',
  'Decision Tree running inside the database · test error {e}%': 'Decision Tree شغال جوه الداتابيز · الخطأ في الاختبار {e}%',
  'Waste-risk model {a}% accurate · demand model {e}% error (running live in the database)': 'موديل الهدر دقته {a}% · موديل الطلب خطؤه {e}% (شغالين لايف في الداتابيز)',
  // ---------- driver ----------
  'Deliveries': 'التوصيلات', 'My deliveries': 'توصيلاتي', 'No open jobs': 'مفيش مشاوير متاحة', 'No deliveries yet': 'لسه مفيش توصيلات',
  'New jobs appear when a charity accepts a donation.': 'المشاوير الجديدة بتظهر لما جمعية تقبل تبرع.',
  'Accept a job from the Available tab.': 'اقبل مشوار من صفحة المتاح.', 'Pick up': 'هتستلم من', 'Deliver to': 'هتوصّل لـ',
  '{qty} kg · pickup by {date}': '{qty} كيلو · الاستلام قبل {date}', 'Route': 'المشوار', '{qty} kg of food': '{qty} كيلو أكل',
  'Keep chilled items below 5 °C during transport': 'خلّي الأكل المتلّج أقل من 5 درجات وإنت في السكة',
  'Food safety checks': 'فحص سلامة الأكل', 'No check recorded yet. Check the food at pickup before loading.': 'لسه مفيش فحص. افحص الأكل وإنت بتستلمه قبل ما تحمّله.',
  'Packaging {p} · food {f} · {date}': 'التغليف {p} · الأكل {f} · {date}', 'Accept this job': 'اقبل المشوار ده', 'Job accepted': 'المشوار اتقبل',
  'Record food safety check': 'سجّل فحص سلامة الأكل', 'Confirm pickup': 'أكّد الاستلام', 'Pass a safety check to pick up': 'لازم الفحص يعدّي الأول عشان تستلم',
  'Start trip': 'ابدأ المشوار', 'Confirm delivery': 'أكّد التوصيل', 'Food safety check': 'فحص سلامة الأكل', 'Temperature': 'درجة الحرارة',
  'Packaging': 'التغليف', 'Food condition': 'حالة الأكل', 'Enter a valid temperature': 'اكتب درجة حرارة صح', 'Check passed': 'الفحص عدّى',
  'Check failed – do not deliver this food': 'الفحص معدّاش – متوصّلش الأكل ده',
};
