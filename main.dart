import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const purple = Color(0xFF7650C8);
const lavender = Color(0xFFF1EBFF);
const ink = Color(0xFF28223A);

void main() => runApp(const HafidhApp());

class HafidhApp extends StatelessWidget {
  const HafidhApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'حافظ HAFIDH',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: purple),
        scaffoldBackgroundColor: const Color(0xFFFAF9FD),
        fontFamily: 'Arial',
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int xp = 0;
  int streak = 0;
  int page = 1;
  int completed = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      xp = p.getInt('xp') ?? 0;
      streak = p.getInt('streak') ?? 0;
      page = p.getInt('page') ?? 1;
      completed = p.getInt('completed') ?? 0;
    });
  }

  Future<void> _savePage(int value) async {
    final p = await SharedPreferences.getInstance();
    await p.setInt('page', value);
    setState(() => page = value);
  }

  Future<void> _openPagePicker() async {
    final controller = TextEditingController(text: page.toString());
    final value = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('اختَر صفحة المصحف', textAlign: TextAlign.right),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          decoration: const InputDecoration(
            hintText: 'مثال: 1',
            helperText: 'أدخل رقم الصفحة من 1 إلى 604',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              final n = int.tryParse(controller.text);
              if (n != null && n >= 1 && n <= 604) Navigator.pop(context, n);
            },
            child: const Text('اختيار'),
          ),
        ],
      ),
    );
    if (value != null) await _savePage(value);
  }

  Future<void> _startLesson() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LessonPage(
          pageNumber: page,
          onComplete: (earned) async {
            final p = await SharedPreferences.getInstance();
            xp += earned;
            completed += 1;
            await p.setInt('xp', xp);
            await p.setInt('completed', completed);
            if (streak == 0) {
              streak = 1;
              await p.setInt('streak', streak);
            }
            if (mounted) setState(() {});
          },
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
            children: [
              Row(
                children: [
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(color: lavender, borderRadius: BorderRadius.circular(16)),
                    child: const Icon(Icons.auto_stories_rounded, color: purple, size: 28),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('حافظ', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: ink)),
                      Text('رحلتك الصغيرة نحو حفظ القرآن', style: TextStyle(color: Colors.black54, fontSize: 12)),
                    ]),
                  ),
                  _StatPill(icon: Icons.bolt_rounded, value: '$xp XP', color: const Color(0xFFFFA726)),
                  const SizedBox(width: 6),
                  _StatPill(icon: Icons.local_fire_department_rounded, value: '$streak', color: Colors.deepOrange),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF8059CE), Color(0xFF5E3AAE)]),
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('كل آية خطوة، وكل مراجعة إنجاز 🌙',
                      style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('تعلّم بهدوء، استرجع بثقة، وداوم كل يوم.',
                      style: TextStyle(color: Colors.white70, height: 1.6)),
                    const SizedBox(height: 18),
                    Row(children: [
                      Expanded(child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white, side: const BorderSide(color: Colors.white70),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                        ),
                        onPressed: _openPagePicker,
                        icon: const Icon(Icons.menu_book_rounded),
                        label: Text('صفحة المصحف: $page'),
                      )),
                    ]),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('مسار الحفظ', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: ink)),
                Text('$completed درس مكتمل', style: const TextStyle(color: Colors.black54, fontSize: 12)),
              ]),
              const SizedBox(height: 14),
              _PathTile(
                number: '١', title: 'تعرّف على الصفحة',
                subtitle: 'اقرأ الآيات وتعرّف على ترتيبها',
                icon: Icons.menu_book_rounded, color: const Color(0xFF4CAF88),
                onTap: _startLesson,
              ),
              _PathTile(
                number: '٢', title: 'صوّر المعنى في ذهنك',
                subtitle: 'مفاتيح تخيّل مكتوبة تساعد على الربط',
                icon: Icons.psychology_alt_rounded, color: const Color(0xFFEEA33B),
                onTap: _startLesson,
              ),
              _PathTile(
                number: '٣', title: 'احفظ واربط',
                subtitle: 'استرجاع تدريجي ثم ربط الآيات',
                icon: Icons.link_rounded, color: const Color(0xFF5E9BE6),
                onTap: _startLesson,
              ),
              _PathTile(
                number: '٤', title: 'تحدّي الذاكرة',
                subtitle: 'اختبر ما حفظته واكسب نقاط XP',
                icon: Icons.emoji_events_rounded, color: purple,
                onTap: _startLesson,
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: lavender, borderRadius: BorderRadius.circular(20)),
                child: const Row(children: [
                  Icon(Icons.lightbulb_outline_rounded, color: purple, size: 28),
                  SizedBox(width: 10),
                  Expanded(child: Text(
                    'نصيحة اليوم: الحفظ القصير المتكرر مع التسميع من الذاكرة أنفع من القراءة السريعة مرة واحدة.',
                    style: TextStyle(color: ink, height: 1.5, fontWeight: FontWeight.w600),
                  )),
                ]),
              ),
              const SizedBox(height: 18),
              Center(child: Text('نسخة تجريبية أولية • حافظ HAFIDH',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 11))),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color color;
  const _StatPill({required this.icon, required this.value, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.black12)),
    child: Row(children: [
      Icon(icon, size: 17, color: color),
      const SizedBox(width: 3),
      Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
    ]),
  );
}

class _PathTile extends StatelessWidget {
  final String number, title, subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _PathTile({required this.number, required this.title, required this.subtitle,
    required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFEAE6F2))),
        child: Row(children: [
          Container(width: 48, height: 48,
            decoration: BoxDecoration(color: color.withOpacity(.13), borderRadius: BorderRadius.circular(15)),
            child: Icon(icon, color: color, size: 26)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('المرحلة $number · $title', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: Colors.black54, fontSize: 12)),
          ])),
          Icon(Icons.chevron_left_rounded, color: color, size: 28),
        ]),
      ),
    ),
  );
}

class LessonPage extends StatefulWidget {
  final int pageNumber;
  final Future<void> Function(int) onComplete;
  const LessonPage({super.key, required this.pageNumber, required this.onComplete});
  @override
  State<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends State<LessonPage> {
  int step = 0;
  int selected = -1;
  bool revealed = false;
  bool finished = false;

  // Verified sample text for the opening of Al-Fatiha (Hafs).
  final verses = const [
    'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
    'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
    'الرَّحْمَٰنِ الرَّحِيمِ',
    'مَالِكِ يَوْمِ الدِّينِ',
    'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ',
    'اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ',
    'صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ',
  ];

  String get lessonTitle => [
    'تعرّف على الآيات',
    'مفتاح التخيّل المكتوب',
    'استرجع من ذاكرتك',
    'تحدّي الإتقان',
  ][step.clamp(0, 3).toInt()];

  Future<void> next() async {
    if (step < 3) {
      setState(() { step++; selected = -1; revealed = false; });
    } else {
      await widget.onComplete(20);
      if (mounted) setState(() => finished = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFatihaDemo = widget.pageNumber == 1;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('درس الحفظ'), centerTitle: true),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: finished ? _success() : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('صفحة ${widget.pageNumber}', style: const TextStyle(color: Colors.black54)),
                  Text('المرحلة ${step + 1} من 4', style: const TextStyle(fontWeight: FontWeight.bold, color: purple)),
                ]),
                const SizedBox(height: 10),
                ClipRRect(borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(value: (step + 1) / 4, minHeight: 9,
                    backgroundColor: lavender, color: purple)),
                const SizedBox(height: 24),
                Text(lessonTitle, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                const SizedBox(height: 16),
                Expanded(child: _lessonContent(isFatihaDemo)),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: step == 2 && selected != 1 ? null : next,
                  style: FilledButton.styleFrom(backgroundColor: purple, padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: Text(step == 3 ? 'إنهاء الدرس' : 'متابعة', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _lessonContent(bool isFatihaDemo) {
    if (step == 0) {
      if (!isFatihaDemo) return _notice('تم اختيار الصفحة ${widget.pageNumber}. في النسخة الكاملة ستُحمّل آيات هذه الصفحة من مصدر مصحف موثوق برواية حفص قبل بدء الدرس.');
      return ListView(children: [
        const Text('اقرأ الآيات بهدوء، واستمع إليها من مصحف موثوق، ثم انتقل إلى الخطوة التالية.',
          style: TextStyle(height: 1.7, color: Colors.black54)),
        const SizedBox(height: 12),
        ...verses.asMap().entries.map((e) => Container(
          margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
          child: Row(children: [
            CircleAvatar(radius: 13, backgroundColor: lavender,
              child: Text('${e.key + 1}', style: const TextStyle(color: purple, fontSize: 11))),
            const SizedBox(width: 10),
            Expanded(child: Text(e.value, textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 19, height: 1.8, fontWeight: FontWeight.w600))),
          ]),
        )),
      ]);
    }
    if (step == 1) {
      return ListView(children: [
        _notice('مفتاح تخيّل للحفظ، وليس تفسيرًا للآيات. لا يغيّر معنى القرآن ولا يحلّ محلّ الرجوع إلى التفسير الموثوق.'),
        const SizedBox(height: 12),
        if (isFatihaDemo) ...[
          _memoryCard('الآية الأولى', verses[0],
            'تخيّل بداية رحلة مباركة: قبل أن تبدأ أي عمل، تتوقف لحظة وتستحضر اسم الله، وتتذكر سعة رحمته. هذا المشهد الذهني يذكّرك ببداية التلاوة.'),
          _memoryCard('الآية الثانية', verses[1],
            'وسّع المشهد في ذهنك: انظر إلى عالم واسع مليء بالمخلوقات والنعم، واجعل كلمة «الحمد» مفتاح الانتقال إلى الاعتراف بفضل الله ربّ العالمين.'),
          _memoryCard('الربط', 'بداية الرحلة ← عالم النعم',
            'اربط المشهدين: تبدأ مستعينًا باسم الله، ثم ترفع قلبك بالحمد لرب العالمين.'),
        ] else
          _notice('ستُنشأ مفاتيح تخيّل مكتوبة خاصة بآيات الصفحة بعد ربط النص القرآني الصحيح بمعانيه الموثوقة.'),
      ]);
    }
    if (step == 2) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('ما العبارة التي تأتي بعد «الْحَمْدُ لِلَّهِ»؟',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, height: 1.6)),
        const SizedBox(height: 16),
        ...[
          'مَالِكِ يَوْمِ الدِّينِ',
          'رَبِّ الْعَالَمِينَ',
          'إِيَّاكَ نَعْبُدُ',
        ].asMap().entries.map((e) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: OutlinedButton(
            onPressed: () => setState(() => selected = e.key),
            style: OutlinedButton.styleFrom(
              backgroundColor: selected == e.key ? lavender : Colors.white,
              side: BorderSide(color: selected == e.key ? purple : Colors.black12),
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            child: Text(e.value, style: const TextStyle(fontSize: 17, color: ink)),
          ),
        )),
        if (selected != -1)
          Text(selected == 1 ? 'أحسنت! إجابة صحيحة 🌟' : 'حاول مرة أخرى، وتذكّر ترتيب الآيات.',
            style: TextStyle(color: selected == 1 ? Colors.green : Colors.deepOrange, fontWeight: FontWeight.bold)),
      ]);
    }
    return Column(children: [
      const Icon(Icons.emoji_events_rounded, size: 72, color: Color(0xFFFFB52E)),
      const SizedBox(height: 12),
      const Text('التحدّي الأخير!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
      const SizedBox(height: 10),
      const Text('سمّع الصفحة من حفظك دون النظر إلى المصحف، ثم راجعها على مصحف موثوق للتأكد من ضبط الألفاظ.',
        textAlign: TextAlign.center, style: TextStyle(height: 1.7, color: Colors.black54)),
      const SizedBox(height: 12),
      _notice('في هذه النسخة التجريبية، التحقق من التسميع يتم ذاتيًا. التعرّف الصوتي والتصحيح الآلي سيُضافان لاحقًا.'),
    ]);
  }

  Widget _notice(String text) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: lavender, borderRadius: BorderRadius.circular(17)),
    child: Text(text, style: const TextStyle(height: 1.7, color: ink)),
  );

  Widget _memoryCard(String title, String verse, String body) => Container(
    margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFEAE6F2))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(color: purple, fontWeight: FontWeight.w900)),
      const SizedBox(height: 7),
      Text(verse, textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, height: 1.8)),
      const Divider(height: 20),
      Text(body, style: const TextStyle(height: 1.8)),
    ]),
  );

  Widget _success() => Center(child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const Icon(Icons.stars_rounded, color: Color(0xFFFFB52E), size: 90),
      const SizedBox(height: 12),
      const Text('أحسنت! أتممت الدرس 🎉', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
      const SizedBox(height: 8),
      const Text('+20 XP', style: TextStyle(fontSize: 20, color: purple, fontWeight: FontWeight.bold)),
      const SizedBox(height: 24),
      FilledButton(onPressed: () => Navigator.pop(context), child: const Text('العودة إلى المسار')),
    ],
  ));
}
