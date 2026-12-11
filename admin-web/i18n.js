// Tiny i18n for the static site: English text is the key; translateDom() swaps text nodes.
const AR = {
  // landing
  'Turn food waste into': 'حوّل هدر الطعام إلى', 'worth': 'قيمة', '.': '.',
  'Waste2Worth helps restaurants, hotels and supermarkets track stock and waste, forecast demand with AI, discount food before it expires, and deliver surplus meals to the charities that need them.':
    'يساعد Waste2Worth المطاعم والفنادق والسوبر ماركت على متابعة المخزون والهدر، وتوقّع الطلب بالذكاء الاصطناعي، وعمل خصومات قبل انتهاء الصلاحية، وتوصيل الوجبات الفائضة للجمعيات المحتاجة.',
  'Open the app': 'افتح التطبيق', 'Admin dashboard': 'لوحة تحكم الإدارة', 'Download Android APK': 'تحميل تطبيق أندرويد',
  'Inventory & expiry': 'المخزون والصلاحية', 'Every batch tracked with expiry alerts, so nothing is forgotten in the fridge.': 'كل دفعة متابعة مع تنبيهات الصلاحية، فلا يُنسى شيء في الثلاجة.',
  'AI forecasting': 'توقعات بالذكاء الاصطناعي', 'Waste-risk classifier (89.4% accuracy) and demand forecaster validated on 456k real orders: 32.6% less over-preparation.': 'مصنّف خطر الهدر (دقة 89.4%) ونموذج توقع الطلب تم التحقق منه على 456 ألف طلب حقيقي: تحضير زائد أقل بنسبة 32.6%.',
  'Charity matching': 'مطابقة الجمعيات', 'Surplus is matched to verified charities by need, distance and capacity.': 'يتم ربط الفائض بالجمعيات الموثّقة حسب الاحتياج والمسافة والسعة.',
  'Safe delivery': 'توصيل آمن', 'Drivers record food-safety checks and track each delivery to the door.': 'السائقون يسجلون فحوصات سلامة الغذاء ويتابعون كل توصيلة حتى الباب.',
  'Impact reports': 'تقارير الأثر', 'Food rescued, waste per branch and CO₂ avoided – updated live.': 'الطعام المُنقَذ والهدر لكل فرع وCO₂ الذي تم تجنبه – محدّث لحظياً.',
  'Software Engineering project · Arab Academy for Science, Technology & Maritime Transport · College of Computing & Information Technology':
    'مشروع هندسة برمجيات · الأكاديمية العربية للعلوم والتكنولوجيا والنقل البحري · كلية الحاسبات وتكنولوجيا المعلومات',
  // admin
  'Sign in with an administrator account': 'سجّل الدخول بحساب مدير النظام', 'Email': 'البريد الإلكتروني', 'Password': 'كلمة المرور',
  'Sign in': 'تسجيل الدخول', 'Sign out': 'تسجيل الخروج', 'This account is not an administrator.': 'هذا الحساب ليس مدير نظام.',
  '📊 Overview': '📊 نظرة عامة', '🏪 Organizations': '🏪 الجهات', '🤝 Charities': '🤝 الجمعيات', '👤 Users': '👤 المستخدمون',
  '🚚 Donations & delivery': '🚚 التبرعات والتوصيل', '🤖 AI models': '🤖 نماذج الذكاء الاصطناعي',
  'Overview': 'نظرة عامة', 'Live data from all organizations in the pilot': 'بيانات حية من كل الجهات المشاركة', '↻ Refresh': '↻ تحديث',
  'Waste trend (kg per month)': 'اتجاه الهدر (كجم شهرياً)', 'Food rescued vs CO₂ avoided': 'الطعام المُنقَذ مقابل CO₂ الذي تم تجنبه',
  'Waste by branch (kg)': 'الهدر حسب الفرع (كجم)', 'Waste by food category': 'الهدر حسب نوع الطعام', 'Root causes of waste': 'أسباب الهدر',
  'Top environmental impact (kg CO₂e)': 'الأعلى أثراً بيئياً (كجم CO₂e)',
  'Total food wasted': 'إجمالي الطعام المهدر', 'Food rescued & donated': 'طعام تم إنقاذه والتبرع به', 'CO₂e avoided': 'CO₂e تم تجنبه',
  'Batches expiring in 3 days': 'دفعات تنتهي خلال 3 أيام', 'Open donations': 'تبرعات مفتوحة', 'Verified charities': 'جمعيات موثّقة', 'Organizations': 'الجهات',
  '⚠️ Waste spikes detected (FR 3)': '⚠️ تم رصد ارتفاع في الهدر (FR 3)', '✅ No unusual waste spikes in the last day': '✅ لا يوجد ارتفاع غير طبيعي في الهدر خلال آخر يوم',
  'Branch': 'الفرع', 'Date': 'التاريخ', 'Wasted': 'المهدر', 'Normal limit': 'الحد الطبيعي',
  'Waste (kg)': 'الهدر (كجم)', 'Rescued (kg)': 'المُنقَذ (كجم)', 'CO₂ avoided (kg)': 'CO₂ الذي تم تجنبه (كجم)',
  'Organizations & branches': 'الجهات والفروع', 'Food providers using the system': 'مقدمو الطعام المستخدمون للنظام',
  'Organization': 'الجهة', 'Type': 'النوع', 'Registration': 'رقم التسجيل', 'City': 'المدينة', 'Branches': 'الفروع',
  'Charities': 'الجمعيات', 'Verify charities before they can receive donations': 'وثّق الجمعيات قبل أن تستقبل التبرعات',
  'Charity': 'الجمعية', 'Capacity': 'السعة', 'Needs': 'الاحتياجات', 'Verification': 'التوثيق',
  'Users': 'المستخدمون', 'Manage roles and account status': 'إدارة الأدوار وحالة الحسابات', 'Name': 'الاسم', 'Joined': 'تاريخ الانضمام',
  'Role': 'الدور', 'Status': 'الحالة', 'No users yet': 'لا يوجد مستخدمون بعد',
  'Donations & delivery': 'التبرعات والتوصيل', 'Every donation from branch to charity': 'كل تبرع من الفرع حتى الجمعية',
  'Qty': 'الكمية', 'Match': 'التطابق', 'Delivery': 'التوصيل',
  'AI models': 'نماذج الذكاء الاصطناعي', 'Evaluated on a separate 20% test set (NFR 5)': 'تم التقييم على 20% بيانات اختبار منفصلة (NFR 5)',
  'Waste-level classifier accuracy (XGBoost) · target ≥ 80%': 'دقة مصنّف مستوى الهدر (XGBoost) · الهدف ≥ 80%',
  'Demand forecast error (MAPE, XGBoost) · target ≤ 20%': 'خطأ توقع الطلب (MAPE, XGBoost) · الهدف ≤ 20%',
  'Training records (Kaggle food-waste dataset)': 'سجلات التدريب (بيانات Kaggle)', 'Classifier comparison (accuracy)': 'مقارنة المصنّفات (الدقة)',
  'Live forecast accuracy (stored forecasts)': 'دقة التوقعات المخزّنة', 'Model version': 'إصدار النموذج', 'Forecasts': 'عدد التوقعات', 'Error (MAPE)': 'الخطأ (MAPE)',
  'Most important factors – waste level: remaining stock, shelf life, units sold · demand: business type, weather, promotion.':
    'أهم العوامل – مستوى الهدر: المخزون المتبقي ومدة الصلاحية والكمية المباعة · الطلب: نوع النشاط والطقس والعروض.',
  'Validated on real data – Genpact meal-delivery dataset (456,548 weekly records)': 'تم التحقق على بيانات حقيقية – بيانات شركة توصيل وجبات Genpact (456,548 سجل أسبوعي)',
  'Less over-preparation (potential waste) than "same as last week"': 'تحضير زائد (هدر محتمل) أقل مقارنة بـ"نفس الأسبوع الماضي"',
  'Forecast error at planning level (centre × category × week)': 'خطأ التوقع على مستوى التخطيط (مركز × فئة × أسبوع)',
  'R² on the last 10 weeks (time-based test)': 'R² على آخر 10 أسابيع (اختبار زمني)',
  'Charity updated': 'تم تحديث الجمعية', 'User updated': 'تم تحديث المستخدم',
  // codes
  'Bakery': 'مخبوزات', 'Dairy': 'ألبان', 'Fruits': 'فواكه', 'Meat': 'لحوم', 'Vegetables': 'خضروات', 'Prepared Food': 'وجبات جاهزة',
  'Expired': 'منتهي', 'Overproduction': 'إنتاج زائد', 'Low demand': 'طلب منخفض', 'Storage issue': 'مشكلة تخزين', 'Spoiled': 'فاسد', 'Damaged': 'تالف', 'Other': 'أخرى',
  'Available': 'متاح', 'Matched': 'تمت المطابقة', 'Picked up': 'تم الاستلام', 'Delivered': 'تم التوصيل', 'Cancelled': 'ملغي', 'Proposed': 'مقترح',
  'Accepted': 'مقبول', 'Rejected': 'مرفوض', 'Completed': 'مكتمل', 'Scheduled': 'مجدول', 'In transit': 'في الطريق', 'Failed': 'فشل',
  'Pending': 'قيد المراجعة', 'Verified': 'موثّق', 'Active': 'نشط', 'Suspended': 'موقوف', 'Open': 'مفتوح', 'Closed': 'مغلق',
  'Restaurant': 'مطعم', 'Hotel': 'فندق', 'Supermarket': 'سوبر ماركت', 'Cafeteria': 'كافيتريا', 'Cloud kitchen': 'مطبخ سحابي',
  'Decision Tree': 'شجرة القرار', 'Logistic Reg.': 'الانحدار اللوجستي', 'Random Forest': 'الغابة العشوائية', 'XGBoost': 'XGBoost', 'accuracy %': 'الدقة %',
};
let lang = (() => { try { return localStorage.getItem('lang') || 'en'; } catch { return 'en'; } })();
const T = (s) => (lang === 'ar' ? AR[s] ?? s : s);

function translateDom(root = document.body) {
  document.documentElement.lang = lang;
  document.documentElement.dir = lang === 'ar' ? 'rtl' : 'ltr';
  const walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT);
  let node;
  while ((node = walker.nextNode())) {
    if (node.parentElement && ['SCRIPT', 'STYLE'].includes(node.parentElement.tagName)) continue;
    if (node.__en === undefined) node.__en = node.nodeValue;
    const key = node.__en.trim();
    node.nodeValue = lang === 'ar' && AR[key] !== undefined ? node.__en.replace(key, AR[key]) : node.__en;
  }
  document.querySelectorAll('[data-lang-btn]').forEach((b) => (b.textContent = lang === 'ar' ? 'English' : 'العربية'));
}

function toggleLang() {
  lang = lang === 'ar' ? 'en' : 'ar';
  try { localStorage.setItem('lang', lang); } catch {}
  translateDom();
  if (typeof onLangChange === 'function') onLangChange();
}
