// بيانات العقارات (وهمية) — نفس بيانات الموقع
class Property {
  final int id;
  final String img, m, t, c, d, n, ne;
  final int p, r, ba, a;
  final List<String> f;
  final bool isNew;
  const Property({
    required this.id,
    required this.img,
    required this.m,
    required this.t,
    required this.c,
    required this.d,
    required this.n,
    required this.ne,
    required this.p,
    required this.r,
    required this.ba,
    required this.a,
    required this.f,
    this.isNew = false,
  });
  bool get forSale => m == 'بيع';
  bool get isLand => t == 'أرض';
  String get asset => 'assets/img/$img.jpg';
}

const properties = <Property>[
  Property(id: 1, img: '1613490493576-7fde63acd811', m: 'بيع', t: 'فيلا', c: 'الخبر', d: 'العليا', n: 'فيلا دورين بمسبح خاص', ne: 'Two-storey villa with private pool', p: 2350000, r: 5, ba: 6, a: 400, f: ['مسبح', 'ملحق', 'مجلس رجال', 'موقف ٣ سيارات'], isNew: true),
  Property(id: 2, img: '1624204386084-dd8c05e32226', m: 'بيع', t: 'شقة', c: 'الدمام', d: 'الشاطئ', n: 'شقة بإطلالة بحرية', ne: 'Sea-view apartment', p: 890000, r: 3, ba: 3, a: 165, f: ['إطلالة بحرية', 'مصعد', 'غرفة خادمة']),
  Property(id: 3, img: '1545324418-cc1a3fa10c00', m: 'إيجار', t: 'شقة', c: 'الخبر', d: 'الراكة', n: 'شقة عائلية جديدة', ne: 'New family apartment', p: 48000, r: 3, ba: 2, a: 140, f: ['أول ساكن', 'مدخل خاص', 'قريبة من المدارس'], isNew: true),
  Property(id: 4, img: '1600596542815-ffad4c1539a9', m: 'بيع', t: 'دوبلكس', c: 'الظهران', d: 'الدوحة', n: 'دوبلكس على زاوية', ne: 'Corner duplex', p: 1480000, r: 4, ba: 5, a: 300, f: ['زاوية', 'سطح خاص', 'مطبخ راكب']),
  Property(id: 5, img: '1599809563132-4b678fb6f611', m: 'بيع', t: 'أرض', c: 'الدمام', d: 'الفيصلية', n: 'أرض سكنية على شارعين', ne: 'Residential plot on two streets', p: 720000, r: 0, ba: 0, a: 625, f: ['شارعين', 'صك إلكتروني', 'قريبة من الخدمات']),
  Property(id: 6, img: '1582268611958-ebfd161ef9cf', m: 'إيجار', t: 'فيلا', c: 'الظهران', d: 'القصور', n: 'فيلا مفروشة بحديقة', ne: 'Furnished villa with garden', p: 135000, r: 5, ba: 5, a: 450, f: ['مفروشة', 'حديقة', 'مسبح', 'حراسة']),
  Property(id: 7, img: '1580216643062-cf460548a66a', m: 'بيع', t: 'شقة', c: 'الخبر', d: 'الحزام الذهبي', n: 'شقة تمليك بدور أرضي', ne: 'Ground-floor apartment', p: 640000, r: 3, ba: 2, a: 150, f: ['حوش خاص', 'مدخلين']),
  Property(id: 8, img: '1580587771525-78b9dba3b914', m: 'إيجار', t: 'دوبلكس', c: 'الدمام', d: 'النور', n: 'دوبلكس بثلاث صالات', ne: 'Duplex with three living rooms', p: 72000, r: 4, ba: 4, a: 280, f: ['سطح', 'غرفة سائق', 'مكيفات مركبة']),
  Property(id: 9, img: '1512917774080-9991f1c4c750', m: 'بيع', t: 'فيلا', c: 'الدمام', d: 'الشاطئ الغربي', n: 'فيلا مودرن بتشطيب فاخر', ne: 'Modern villa with luxury finishes', p: 3100000, r: 6, ba: 7, a: 520, f: ['سمارت هوم', 'مصعد', 'مسبح', 'ملحق'], isNew: true),
  Property(id: 10, img: '1479839672679-a46483c0e7c8', m: 'إيجار', t: 'شقة', c: 'الظهران', d: 'الجامعة', n: 'شقة غرفتين قرب الجامعة', ne: 'Two-bedroom apartment near the university', p: 32000, r: 2, ba: 2, a: 105, f: ['مؤثثة جزئياً', 'موقف']),
];

const cities = ['الخبر', 'الدمام', 'الظهران'];
const types = ['فيلا', 'شقة', 'دوبلكس', 'أرض'];

// ترجمة كلمات البيانات للإنجليزي
const dataEn = <String, String>{
  'الكل': 'All', 'الخبر': 'Khobar', 'الدمام': 'Dammam', 'الظهران': 'Dhahran',
  'فيلا': 'Villa', 'شقة': 'Apartment', 'دوبلكس': 'Duplex', 'أرض': 'Land', 'بيع': 'Sale', 'إيجار': 'Rent',
  'العليا': 'Al Olaya', 'الشاطئ': 'Al Shati', 'الراكة': 'Al Rakah', 'الدوحة': 'Al Doha', 'الفيصلية': 'Al Faisaliyah',
  'القصور': 'Al Qusur', 'الحزام الذهبي': 'Golden Belt', 'النور': 'Al Nur', 'الشاطئ الغربي': 'West Shati', 'الجامعة': 'Al Jamiah',
  'مسبح': 'Pool', 'ملحق': 'Annex', 'مجلس رجال': "Men's majlis", 'موقف ٣ سيارات': '3-car parking', 'إطلالة بحرية': 'Sea view',
  'مصعد': 'Elevator', 'غرفة خادمة': "Maid's room", 'أول ساكن': 'Brand new', 'مدخل خاص': 'Private entrance',
  'قريبة من المدارس': 'Near schools', 'زاوية': 'Corner plot', 'سطح خاص': 'Private roof', 'مطبخ راكب': 'Fitted kitchen',
  'شارعين': 'Two streets', 'صك إلكتروني': 'Electronic deed', 'قريبة من الخدمات': 'Near services', 'مفروشة': 'Furnished',
  'حديقة': 'Garden', 'حراسة': 'Security', 'حوش خاص': 'Private yard', 'مدخلين': 'Two entrances', 'سطح': 'Roof',
  'غرفة سائق': "Driver's room", 'مكيفات مركبة': 'Central AC', 'سمارت هوم': 'Smart home', 'مؤثثة جزئياً': 'Partly furnished', 'موقف': 'Parking',
};
