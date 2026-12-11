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
  'Cancel': 'إلغاء', 'Confirm': 'تأكيد', 'Save': 'حفظ', 'Saved': 'تم الحفظ', 'OK': 'حسناً', 'Continue': 'متابعة',
  'Try again': 'حاول مرة أخرى', 'Could not load data': 'تعذر تحميل البيانات', 'Could not load branches': 'تعذر تحميل الفروع',
  'Required': 'مطلوب', 'Invalid': 'غير صالح', 'View all': 'عرض الكل', 'Today': 'اليوم', 'Active': 'نشط', 'Urgent': 'عاجل',
  'History': 'السجل', 'Status': 'الحالة', 'EGP': 'ج.م', 'kg': 'كجم',
  'Home': 'الرئيسية', 'Inventory': 'المخزون', 'Donations': 'التبرعات', 'Reports': 'التقارير', 'Profile': 'الملف الشخصي',
  'Notifications': 'الإشعارات', 'Sign out': 'تسجيل الخروج', 'Sign out?': 'تسجيل الخروج؟', 'You will need to log in again.': 'ستحتاج لتسجيل الدخول مرة أخرى.',
  'Your profile is not ready yet.': 'ملفك الشخصي غير جاهز بعد.',
  // ---------- categories ----------
  'Bakery': 'مخبوزات', 'Dairy': 'ألبان', 'Fruits': 'فواكه', 'Meat': 'لحوم', 'Vegetables': 'خضروات', 'Prepared Food': 'وجبات جاهزة',
  // ---------- statuses / codes (used by pretty()) ----------
  'Expired': 'منتهي', 'Critical': 'حرج', 'Warning': 'تحذير', 'Ok': 'سليم', 'Fresh': 'طازج', 'All': 'الكل',
  'Available': 'متاح', 'Matched': 'تمت المطابقة', 'Picked up': 'تم الاستلام', 'Delivered': 'تم التوصيل', 'Cancelled': 'ملغي',
  'Proposed': 'مقترح', 'Accepted': 'مقبول', 'Rejected': 'مرفوض', 'Completed': 'مكتمل', 'Suggested': 'مقترح', 'Approved': 'معتمد',
  'Scheduled': 'مجدول', 'In transit': 'في الطريق', 'Failed': 'فشل', 'Pending': 'قيد المراجعة', 'Verified': 'موثّق',
  'Suspended': 'موقوف', 'Open': 'مفتوح', 'Closed': 'مغلق', 'Inactive': 'غير نشط', 'On leave': 'في إجازة', 'Terminated': 'منتهي الخدمة',
  'Passed': 'ناجح', 'Good': 'جيد', 'Acceptable': 'مقبول', 'Damaged': 'تالف', 'Unsafe': 'غير آمن',
  'Overproduction': 'إنتاج زائد', 'Low demand': 'طلب منخفض', 'Storage issue': 'مشكلة تخزين', 'Spoiled': 'فاسد',
  'Plate waste': 'بواقي الأطباق', 'Other': 'أخرى', 'Restaurant': 'مطعم', 'Hotel': 'فندق', 'Supermarket': 'سوبر ماركت',
  'Cafeteria': 'كافيتريا', 'Cloud kitchen': 'مطبخ سحابي', 'Admin': 'مدير النظام', 'Food provider': 'مقدم طعام',
  'Staff': 'موظف', 'Charity': 'جمعية خيرية', 'Driver': 'سائق',
  // ---------- auth ----------
  'Welcome back': 'مرحباً بعودتك', 'Sign in to keep good food out of the bin': 'سجّل الدخول لننقذ الطعام من الهدر',
  'Email': 'البريد الإلكتروني', 'Password': 'كلمة المرور', 'Forgot password?': 'نسيت كلمة المرور؟', 'Login': 'تسجيل الدخول',
  "Don't have an account?": 'ليس لديك حساب؟', 'Register': 'إنشاء حساب', 'Enter a valid email': 'أدخل بريداً إلكترونياً صحيحاً',
  'At least 6 characters': '6 أحرف على الأقل', 'At least 8 characters': '8 أحرف على الأقل',
  'Reset your password': 'إعادة تعيين كلمة المرور',
  'Enter the email you registered with and we will send you a reset link.': 'أدخل البريد الذي سجلت به وسنرسل لك رابط إعادة التعيين.',
  'Check your inbox – we sent you a link to choose a new password.': 'تفقد بريدك – أرسلنا لك رابطاً لاختيار كلمة مرور جديدة.',
  'Send reset link': 'إرسال الرابط', 'Back to login': 'العودة لتسجيل الدخول',
  'Step {n} of 2': 'الخطوة {n} من 2', 'Join Waste2Worth': 'انضم إلى Waste2Worth',
  'Choose how you want to make an impact': 'اختر كيف تريد أن تُحدث فرقاً',
  'Food Provider': 'مقدم طعام', 'Charity Organization': 'جمعية خيرية', 'Delivery Driver': 'سائق توصيل',
  'Track inventory and surplus, forecast demand and donate before food goes to waste.':
      'تابع المخزون والفائض، وتوقّع الطلب، وتبرّع قبل أن يُهدر الطعام.',
  'Receive ready-to-pickup food donations and support people in need.': 'استقبل تبرعات طعام جاهزة وادعم المحتاجين.',
  'Pick up surplus food and deliver it safely to charities.': 'استلم الطعام الفائض ووصّله بأمان للجمعيات.',
  'Restaurants': 'مطاعم', 'Supermarkets': 'سوبر ماركت', 'Hotels & Cafes': 'فنادق ومقاهٍ', 'Food banks': 'بنوك طعام',
  'Shelters': 'دور رعاية', 'NGOs': 'جمعيات أهلية', 'Volunteers': 'متطوعون', 'Couriers': 'مندوبو توصيل',
  'Create your account': 'أنشئ حسابك', 'First name': 'الاسم الأول', 'Last name': 'اسم العائلة', 'Charity name': 'اسم الجمعية',
  'Phone (e.g. +201012345678)': 'الهاتف (مثال 01012345678)', 'Digits only, 8–15': 'أرقام فقط، من 8 إلى 15',
  'Create account': 'إنشاء الحساب', 'Confirm your email': 'أكّد بريدك الإلكتروني',
  'We sent a confirmation link to {email}. Open it, then log in.': 'أرسلنا رابط تأكيد إلى {email}. افتحه ثم سجّل الدخول.',
  // ---------- dashboard ----------
  'Good morning': 'صباح الخير', 'Good afternoon': 'مساء الخير', 'Good evening': 'مساء الخير',
  'Unusual waste spike': 'ارتفاع غير طبيعي في الهدر',
  '{kg} kg wasted on {date} (normal limit {limit} kg). Check storage & preparation.':
      'تم هدر {kg} كجم يوم {date} (الحد الطبيعي {limit} كجم). راجع التخزين والتحضير.',
  'Batches in stock': 'دفعات في المخزون', 'Available quantity': 'الكمية المتاحة', 'Expiring soon': 'تنتهي قريباً',
  'CO₂ avoided (all)': 'CO₂ تم تجنبه (الكل)', 'Add stock': 'إضافة مخزون', 'Donate': 'تبرّع', 'Expiry alerts': 'تنبيهات الصلاحية',
  'Nothing is close to expiry 👏': 'لا يوجد شيء قريب من انتهاء الصلاحية 👏', '{n} days left': 'متبقي {n} يوم',
  'Waste trend (this branch)': 'اتجاه الهدر (هذا الفرع)', 'Where does waste come from?': 'من أين يأتي الهدر؟',
  'No waste recorded yet': 'لم يُسجل هدر بعد', 'Impact': 'الأثر', '{kg} kg rescued': 'تم إنقاذ {kg} كجم',
  '{p}% of surplus diverted from the bin': '{p}% من الفائض لم يذهب للقمامة',
  'Rescued vs. wasted across all organizations · {n} verified charities': 'المُنقَذ مقابل المُهدَر في كل الجهات · {n} جمعيات موثّقة',
  'Tested on 456k real orders: {p}% less over-preparation': 'مُختبر على 456 ألف طلب حقيقي: تحضير زائد أقل بنسبة {p}%',
  'AI models active': 'نماذج الذكاء الاصطناعي تعمل',
  'Waste-risk accuracy {a}% · Demand forecast error {e}%': 'دقة توقع الهدر {a}% · خطأ توقع الطلب {e}%',
  // ---------- inventory ----------
  'Expiry Alerts': 'تنبيهات الصلاحية', 'Take action before food goes to waste.': 'تصرّف قبل أن يُهدر الطعام.',
  'Search item, batch or category': 'ابحث بالصنف أو الدفعة أو الفئة', 'No items here': 'لا توجد أصناف هنا',
  'Remaining: ': 'المتبقي: ', 'Expiry: {date}': 'الصلاحية: {date}', 'Record waste': 'تسجيل هدر', 'Waste recorded': 'تم تسجيل الهدر',
  '{qty} {unit} in stock': '{qty} {unit} في المخزون', 'Quantity wasted': 'الكمية المهدرة', 'Notes (optional)': 'ملاحظات (اختياري)',
  'Enter a quantity greater than 0': 'أدخل كمية أكبر من صفر', 'Quantity is more than what is in stock': 'الكمية أكبر من المتوفر في المخزون',
  'Add inventory': 'إضافة مخزون', 'Food item': 'الصنف', 'Choose an item': 'اختر صنفاً', 'Batch number': 'رقم الدفعة',
  'Quantity': 'الكمية', 'Unit price': 'سعر الوحدة', 'Must be > 0': 'يجب أن تكون أكبر من صفر', 'Received': 'تاريخ الاستلام',
  'Expiry': 'تاريخ الانتهاء', 'Save batch': 'حفظ الدفعة', 'Stock added': 'تمت إضافة المخزون',
  'Expiry date cannot be before the received date': 'تاريخ الانتهاء لا يمكن أن يسبق تاريخ الاستلام',
  // ---------- donations ----------
  'New donation': 'تبرع جديد', 'Delivered ': 'تم توصيلها', 'Food rescued': 'طعام تم إنقاذه', 'No donations here yet': 'لا توجد تبرعات هنا بعد',
  'Pickup by {date}': 'الاستلام قبل {date}', 'Tap to find the best charity': 'اضغط لإيجاد أنسب جمعية',
  'Create donation': 'إنشاء تبرع', 'Pickup window': 'مهلة الاستلام', 'Notes for the charity': 'ملاحظات للجمعية',
  'Surplus food in good condition': 'طعام فائض بحالة جيدة', 'Choose surplus items': 'اختر الأصناف الفائضة',
  'Choose at least one item': 'اختر صنفاً واحداً على الأقل', 'Find charities ({n} items)': 'ابحث عن جمعيات ({n} أصناف)',
  'Check the quantity of {item} (max {max})': 'راجع كمية {item} (الحد الأقصى {max})', 'expires {date}': 'تنتهي {date}',
  'Donation matching': 'مطابقة التبرع', 'ACTIVE MATCHMAKING': 'مطابقة ذكية نشطة',
  'The most suitable charities for this surplus batch': 'أنسب الجمعيات لهذه الدفعة الفائضة', 'Batch': 'الدفعة', 'Category': 'الفئة',
  'Top recommended ({n})': 'الأكثر ترشيحاً ({n})', 'score = need 40 · distance 35 · capacity 25': 'النقاط = الاحتياج 40 · المسافة 35 · السعة 25',
  'No verified charities with a location yet.': 'لا توجد جمعيات موثّقة بموقع بعد.', '{km} km away': 'على بعد {km} كم',
  '{n}% match': 'تطابق {n}%', '{n} beneficiaries': '{n} مستفيد',
  'Why this match: {reason}; {km} km from the branch.': 'سبب الترشيح: {reason}؛ على بعد {km} كم من الفرع.',
  'close by and has capacity': 'قريبة ولديها سعة', 'needs {cats}': 'تحتاج {cats}', 'Select charity': 'اختر الجمعية',
  'Offer to {name}?': 'عرض التبرع على {name}؟', 'Offer': 'عرض',
  '{qty} kg will be offered. The charity confirms and a driver is assigned.': 'سيتم عرض {qty} كجم. تؤكد الجمعية ثم يتم تعيين سائق.',
  'Donation offered to {name}': 'تم عرض التبرع على {name}',
  // ---------- reports ----------
  'Waste analysis': 'تحليل الهدر', 'Forecast': 'التوقعات', 'Discounts': 'الخصومات', 'Last {n} records': 'آخر {n} سجل',
  'Top root cause': 'السبب الرئيسي', 'Waste by reason': 'الهدر حسب السبب', 'Recent waste records': 'أحدث سجلات الهدر',
  'No forecast yet': 'لا توجد توقعات بعد', 'Forecasts for this branch will appear here.': 'ستظهر توقعات هذا الفرع هنا.',
  'SMART LOGISTICS': 'تخطيط ذكي', 'Model {m}': 'النموذج {m}', 'Predict demand and plan your stock smarter.': 'توقّع الطلب وخطط لمخزونك بذكاء.',
  'Predicted (next days)': 'المتوقع (الأيام القادمة)', 'Model accuracy (test set)': 'دقة النموذج (بيانات الاختبار)',
  'Demand velocity': 'حركة الطلب', ' Predicted   ': ' المتوقع   ', ' Actual': ' الفعلي', 'Category forecast': 'التوقع حسب الفئة',
  'avg. confidence {n}%': 'متوسط الثقة {n}%', 'Prepare about {n} units / day': 'جهّز حوالي {n} وحدة / يوم',
  'Smart discount suggestions': 'اقتراحات خصم ذكية',
  'Items expiring within 4 days get 15–50% off so they sell before they become waste.':
      'الأصناف التي تنتهي خلال 4 أيام تحصل على خصم 15–50% لتُباع قبل أن تُهدر.',
  'Scan inventory now': 'افحص المخزون الآن', '{n} new suggestions': '{n} اقتراحات جديدة',
  'No discount suggestions right now': 'لا توجد اقتراحات خصم حالياً', 'Reject': 'رفض', 'Approve': 'اعتماد', 'Discount approved': 'تم اعتماد الخصم',
  // ---------- profile / management ----------
  'Edit profile': 'تعديل الملف', 'Organizations & branches': 'الجهات والفروع', 'Staff management': 'إدارة الموظفين',
  'Charity directory': 'دليل الجمعيات', 'Profile updated': 'تم تحديث الملف', 'Names cannot be empty': 'الأسماء لا يمكن أن تكون فارغة',
  'Waste2Worth v1.0 · Phase 3': 'Waste2Worth الإصدار 1.0 · المرحلة 3', 'Language': 'اللغة',
  'Opening hours: {h}': 'مواعيد العمل: {h}', 'Status: {s}': 'الحالة: {s}', 'Reg. {n}': 'سجل {n}',
  'Add staff': 'إضافة موظف', 'Edit staff': 'تعديل موظف', 'Full name': 'الاسم بالكامل', 'Job title': 'المسمى الوظيفي',
  'Salary (EGP)': 'المرتب (ج.م)', 'Name and job title are required': 'الاسم والمسمى الوظيفي مطلوبان', 'since {date}': 'منذ {date}',
  'Search by name, city or food type': 'ابحث بالاسم أو المدينة أو نوع الطعام', '{n} beneficiaries\nNeeds: {needs}': '{n} مستفيد\nتحتاج: {needs}',
  'Registration: {n}': 'رقم التسجيل: {n}', 'Contact: {n}': 'التواصل: {n}', 'Address: {n}': 'العنوان: {n}',
  'Capacity: {n} beneficiaries': 'السعة: {n} مستفيد',
  "You're all caught up": 'لا جديد', 'Alerts about expiry, waste spikes and donations show here.': 'تنبيهات الصلاحية والهدر والتبرعات تظهر هنا.',
  // ---------- charity ----------
  'Offers': 'العروض', 'No charity profile': 'لا يوجد ملف جمعية', 'Your account is not linked to a charity profile yet.': 'حسابك غير مرتبط بملف جمعية بعد.',
  'Food offers': 'عروض الطعام', 'Accept a donation and a driver will deliver it to you.': 'اقبل التبرع وسيقوم سائق بتوصيله إليك.',
  'Donations received': 'تبرعات مستلمة', 'Food received': 'طعام مستلم', 'Nothing received yet': 'لم يتم استلام شيء بعد',
  'No new offers right now': 'لا توجد عروض جديدة حالياً', 'Total {qty} kg · pickup by {date}': 'الإجمالي {qty} كجم · الاستلام قبل {date}',
  'Match score {n}%': 'نسبة التطابق {n}%', 'driver not assigned yet': 'لم يتم تعيين سائق بعد', 'Decline': 'رفض', 'Accept': 'قبول',
  'Accepted – a driver will be assigned': 'تم القبول – سيتم تعيين سائق',
  'An admin must verify your charity before it appears in donation matching.': 'يجب أن يوثّق مدير النظام جمعيتك قبل ظهورها في المطابقة.',
  'What food do you need?': 'ما نوع الطعام الذي تحتاجه؟', 'Beneficiaries served': 'عدد المستفيدين', 'Street': 'الشارع', 'City': 'المدينة',
  'Profile saved': 'تم حفظ الملف',
  // ---------- driver ----------
  'Deliveries': 'التوصيلات', 'My deliveries': 'توصيلاتي', 'No open jobs': 'لا توجد مهام متاحة', 'No deliveries yet': 'لا توجد توصيلات بعد',
  'New jobs appear when a charity accepts a donation.': 'تظهر المهام الجديدة عندما تقبل جمعية تبرعاً.',
  'Accept a job from the Available tab.': 'اقبل مهمة من تبويب المتاح.', 'Pick up': 'الاستلام من', 'Deliver to': 'التوصيل إلى',
  '{qty} kg · pickup by {date}': '{qty} كجم · الاستلام قبل {date}', 'Route': 'المسار', '{qty} kg of food': '{qty} كجم من الطعام',
  'Keep chilled items below 5 °C during transport': 'حافظ على الأصناف المبردة أقل من 5 °م أثناء النقل',
  'Food safety checks': 'فحوصات سلامة الغذاء', 'No check recorded yet. Check the food at pickup before loading.': 'لم يُسجل فحص بعد. افحص الطعام عند الاستلام قبل التحميل.',
  'Packaging {p} · food {f} · {date}': 'التغليف {p} · الطعام {f} · {date}', 'Accept this job': 'اقبل هذه المهمة', 'Job accepted': 'تم قبول المهمة',
  'Record food safety check': 'تسجيل فحص سلامة الغذاء', 'Confirm pickup': 'تأكيد الاستلام', 'Pass a safety check to pick up': 'اجتز فحص السلامة للاستلام',
  'Start trip': 'بدء الرحلة', 'Confirm delivery': 'تأكيد التوصيل', 'Food safety check': 'فحص سلامة الغذاء', 'Temperature': 'درجة الحرارة',
  'Packaging': 'التغليف', 'Food condition': 'حالة الطعام', 'Enter a valid temperature': 'أدخل درجة حرارة صحيحة', 'Check passed': 'نجح الفحص',
  'Check failed – do not deliver this food': 'فشل الفحص – لا توصّل هذا الطعام',
};
