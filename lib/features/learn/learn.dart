import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/back_button_widget.dart';
import 'package:provider/provider.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  static const _topics = <_LearnTopic>[
    _LearnTopic('Harfler ve Sesleri', 'A', Color(0xFFFF6B6B), [
      _LearnItem('A', 'A', 'A sesi. Arı kelimesi A harfiyle başlar.'),
      _LearnItem('B', 'B', 'B sesi. Balık kelimesi B harfiyle başlar.'),
      _LearnItem('C', 'C', 'C sesi. Civciv kelimesi C harfiyle başlar.'),
      _LearnItem('Ç', 'Ç', 'Ç sesi. Çiçek kelimesi Ç harfiyle başlar.'),
      _LearnItem('D', 'D', 'D sesi. Deniz kelimesi D harfiyle başlar.'),
      _LearnItem('E', 'E', 'E sesi. Elma kelimesi E harfiyle başlar.'),
      _LearnItem('F', 'F', 'F sesi. Fil kelimesi F harfiyle başlar.'),
      _LearnItem('G', 'G', 'G sesi. Gemi kelimesi G harfiyle başlar.'),
      _LearnItem('Ğ', 'Ğ', 'Yumuşak G sesi.'),
      _LearnItem('H', 'H', 'H sesi. Havuç kelimesi H harfiyle başlar.'),
      _LearnItem('I', 'I', 'I sesi. Işık kelimesi I harfiyle başlar.'),
      _LearnItem('İ', 'İ', 'İ sesi. İnek kelimesi İ harfiyle başlar.'),
      _LearnItem('J', 'J', 'J sesi. Jilet kelimesi J harfiyle başlar.'),
      _LearnItem('K', 'K', 'K sesi. Kedi kelimesi K harfiyle başlar.'),
      _LearnItem('L', 'L', 'L sesi. Limon kelimesi L harfiyle başlar.'),
      _LearnItem('M', 'M', 'M sesi. Masa kelimesi M harfiyle başlar.'),
      _LearnItem('N', 'N', 'N sesi. Nar kelimesi N harfiyle başlar.'),
      _LearnItem('O', 'O', 'O sesi. Okul kelimesi O harfiyle başlar.'),
      _LearnItem('Ö', 'Ö', 'Ö sesi. Ördek kelimesi Ö harfiyle başlar.'),
      _LearnItem('P', 'P', 'P sesi. Pasta kelimesi P harfiyle başlar.'),
      _LearnItem('R', 'R', 'R sesi. Roket kelimesi R harfiyle başlar.'),
      _LearnItem('S', 'S', 'S sesi. Saat kelimesi S harfiyle başlar.'),
      _LearnItem('Ş', 'Ş', 'Ş sesi. Şapka kelimesi Ş harfiyle başlar.'),
      _LearnItem('T', 'T', 'T sesi. Top kelimesi T harfiyle başlar.'),
      _LearnItem('U', 'U', 'U sesi. Uçak kelimesi U harfiyle başlar.'),
      _LearnItem('Ü', 'Ü', 'Ü sesi. Üzüm kelimesi Ü harfiyle başlar.'),
      _LearnItem('V', 'V', 'V sesi. Vazo kelimesi V harfiyle başlar.'),
      _LearnItem('Y', 'Y', 'Y sesi. Yıldız kelimesi Y harfiyle başlar.'),
      _LearnItem('Z', 'Z', 'Z sesi. Zürafa kelimesi Z harfiyle başlar.'),
    ]),
    _LearnTopic('1–20 Arası Sayılar', '🔢', Color(0xFF6C63FF), [
      _LearnItem('1', '1', 'Bir. Bir tane güneş.'),
      _LearnItem('2', '2', 'İki. İki tane göz.'),
      _LearnItem('3', '3', 'Üç. Üç tane balon.'),
      _LearnItem('4', '4', 'Dört. Dört tane tekerlek.'),
      _LearnItem('5', '5', 'Beş. Bir elimizde beş parmak var.'),
      _LearnItem('6', '6', 'Altı.'),
      _LearnItem('7', '7', 'Yedi. Bir haftada yedi gün var.'),
      _LearnItem('8', '8', 'Sekiz.'),
      _LearnItem('9', '9', 'Dokuz.'),
      _LearnItem('10', '10', 'On.'),
      _LearnItem('11', '11', 'On bir.'),
      _LearnItem('12', '12', 'On iki.'),
      _LearnItem('13', '13', 'On üç.'),
      _LearnItem('14', '14', 'On dört.'),
      _LearnItem('15', '15', 'On beş.'),
      _LearnItem('16', '16', 'On altı.'),
      _LearnItem('17', '17', 'On yedi.'),
      _LearnItem('18', '18', 'On sekiz.'),
      _LearnItem('19', '19', 'On dokuz.'),
      _LearnItem('20', '20', 'Yirmi.'),
    ]),
    _LearnTopic('Renkler', '🎨', Color(0xFFFF9F1C), [
      _LearnItem('Kırmızı', '🔴', 'Bu renk kırmızı.'),
      _LearnItem('Mavi', '🔵', 'Bu renk mavi.'),
      _LearnItem('Sarı', '🟡', 'Bu renk sarı.'),
      _LearnItem('Yeşil', '🟢', 'Bu renk yeşil.'),
      _LearnItem('Turuncu', '🟠', 'Bu renk turuncu.'),
      _LearnItem('Mor', '🟣', 'Bu renk mor.'),
    ]),
    _LearnTopic('Şekiller', '🔷', Color(0xFF00B8A9), [
      _LearnItem('Daire', '●', 'Bu bir daire. Dairenin köşesi yoktur.'),
      _LearnItem('Kare', '■', 'Bu bir kare. Karenin dört eşit kenarı vardır.'),
      _LearnItem('Üçgen', '▲', 'Bu bir üçgen. Üçgenin üç köşesi vardır.'),
      _LearnItem('Dikdörtgen', '▬', 'Bu bir dikdörtgen.'),
      _LearnItem('Yıldız', '★', 'Bu bir yıldız şekli.'),
    ]),
    _LearnTopic('Hayvanlar ve Sesleri', '🦁', Color(0xFF8BC34A), [
      _LearnItem('Kedi', '🐱', 'Kedi miyav der. Miyav!'),
      _LearnItem('Köpek', '🐶', 'Köpek hav hav der.'),
      _LearnItem('İnek', '🐮', 'İnek möö der.'),
      _LearnItem('Koyun', '🐑', 'Koyun mee der.'),
      _LearnItem('Ördek', '🦆', 'Ördek vak vak der.'),
      _LearnItem('Aslan', '🦁', 'Aslan kükrer.'),
    ]),
    _LearnTopic('Meyve, Sebze ve Yiyecekler', '🍎', Color(0xFFFF5D8F), [
      _LearnItem('Elma', '🍎', 'Elma bir meyvedir.'),
      _LearnItem('Muz', '🍌', 'Muz sarı bir meyvedir.'),
      _LearnItem('Çilek', '🍓', 'Çilek kırmızı bir meyvedir.'),
      _LearnItem('Havuç', '🥕', 'Havuç bir sebzedir.'),
      _LearnItem('Brokoli', '🥦', 'Brokoli yeşil bir sebzedir.'),
      _LearnItem('Ekmek', '🍞', 'Ekmek bir yiyecektir.'),
    ]),
    _LearnTopic('Taşıtlar', '🚗', Color(0xFF3A86FF), [
      _LearnItem('Araba', '🚗', 'Araba yolda gider.'),
      _LearnItem('Otobüs', '🚌', 'Otobüs birçok yolcu taşır.'),
      _LearnItem('Tren', '🚂', 'Tren raylarda gider.'),
      _LearnItem('Uçak', '✈️', 'Uçak gökyüzünde uçar.'),
      _LearnItem('Gemi', '🚢', 'Gemi suda gider.'),
      _LearnItem('Bisiklet', '🚲', 'Bisiklet pedalla hareket eder.'),
    ]),
    _LearnTopic('Meslekler', '👩‍⚕️', Color(0xFF9B5DE5), [
      _LearnItem('Doktor', '👩‍⚕️', 'Doktor hastaları iyileştirir.'),
      _LearnItem('Öğretmen', '👩‍🏫', 'Öğretmen yeni bilgiler öğretir.'),
      _LearnItem('İtfaiyeci', '👨‍🚒', 'İtfaiyeci yangınları söndürür.'),
      _LearnItem('Aşçı', '👩‍🍳', 'Aşçı yemek yapar.'),
      _LearnItem('Polis', '👮', 'Polis güvenliğimizi sağlar.'),
      _LearnItem('Çiftçi', '🧑‍🌾', 'Çiftçi toprağı işler.'),
    ]),
    _LearnTopic('Vücudumuz', '🧒', Color(0xFFFF8FAB), [
      _LearnItem('Göz', '👀', 'Gözlerimizle görürüz.'),
      _LearnItem('Kulak', '👂', 'Kulaklarımızla duyarız.'),
      _LearnItem('Burun', '👃', 'Burnumuzla koku alırız.'),
      _LearnItem('Ağız', '👄', 'Ağzımızla konuşur ve yemek yeriz.'),
      _LearnItem('El', '✋', 'Ellerimizle tutarız.'),
      _LearnItem('Ayak', '🦶', 'Ayaklarımızla yürürüz.'),
    ]),
    _LearnTopic('Zıt Kavramlar', '↔️', Color(0xFF00B4D8), [
      _LearnItem('Büyük – Küçük', '🐘  🐭', 'Fil büyük, fare küçüktür.'),
      _LearnItem('Uzun – Kısa', '📏  ✏️', 'Cetvel uzun, kalem kısadır.'),
      _LearnItem('Sıcak – Soğuk', '☀️  ❄️', 'Güneş sıcak, kar soğuktur.'),
      _LearnItem(
        'Yukarı – Aşağı',
        '⬆️  ⬇️',
        'Yukarı ve aşağı zıt kavramlardır.',
      ),
      _LearnItem(
        'Hızlı – Yavaş',
        '🐇  🐢',
        'Tavşan hızlı, kaplumbağa yavaştır.',
      ),
    ]),
    _LearnTopic('Günlük Yaşam', '🏡', Color(0xFFFFB703), [
      _LearnItem(
        'Temizlik',
        '🧼',
        'Yemekten önce ve sonra ellerimizi yıkarız.',
      ),
      _LearnItem(
        'Diş Fırçalama',
        '🪥',
        'Dişlerimizi sabah ve akşam fırçalarız.',
      ),
      _LearnItem('Giyinme', '👕', 'Havaya uygun ve temiz kıyafetler giyeriz.'),
      _LearnItem('Trafik', '🚦', 'Kırmızıda durur, yeşilde geçeriz.'),
      _LearnItem(
        'Görgü Kuralları',
        '🤝',
        'Lütfen, teşekkür ederim ve özür dilerim deriz.',
      ),
      _LearnItem('Düzen', '🧸', 'Oyuncaklarımızı oynadıktan sonra toplarız.'),
    ]),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFFFF8EA),
    body: SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  BackButtonWidget(
                    onTap: () {
                      context.read<AudioSettingsService>().playBack();
                      Navigator.pop(context);
                    },
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Öğren',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF243B53),
                          ),
                        ),
                        Text(
                          'Bir konu seç, dokun ve dinle!',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF627D98),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 290,
                mainAxisExtent: 190,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, i) => _TopicCard(topic: _topics[i], index: i),
                childCount: _topics.length,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _TopicCard extends StatefulWidget {
  const _TopicCard({required this.topic, required this.index});
  final _LearnTopic topic;
  final int index;
  @override
  State<_TopicCard> createState() => _TopicCardState();
}

class _TopicCardState extends State<_TopicCard> {
  bool pressed = false;
  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: pressed ? .94 : 1,
    duration: const Duration(milliseconds: 150),
    child: Material(
      color: widget.topic.color,
      borderRadius: BorderRadius.circular(30),
      elevation: 5,
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTapDown: (_) => setState(() => pressed = true),
        onTapCancel: () => setState(() => pressed = false),
        onTapUp: (_) => setState(() => pressed = false),
        onTap: () {
          context.read<AudioSettingsService>().playTap();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => _TopicLesson(topic: widget.topic),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(widget.topic.emoji, style: const TextStyle(fontSize: 64)),
              const SizedBox(height: 8),
              Text(
                widget.topic.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  height: 1.05,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${widget.topic.items.length} keşif',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: .9),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _TopicLesson extends StatefulWidget {
  const _TopicLesson({required this.topic});
  final _LearnTopic topic;
  @override
  State<_TopicLesson> createState() => _TopicLessonState();
}

class _TopicLessonState extends State<_TopicLesson> {
  final FlutterTts tts = FlutterTts();
  int selected = 0;
  bool bouncing = false;
  @override
  void initState() {
    super.initState();
    _setup();
  }

  Future<void> _setup() async {
    await tts.setLanguage('tr-TR');
    await tts.setSpeechRate(.42);
    await tts.setPitch(1.08);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (mounted) _speak();
  }

  Future<void> _speak() async {
    await tts.stop();
    await tts.speak(widget.topic.items[selected].speech);
  }

  void _select(int i) {
    setState(() {
      selected = i;
      bouncing = true;
    });
    context.read<AudioSettingsService>().playTap();
    _speak();
    Future<void>.delayed(const Duration(milliseconds: 260), () {
      if (mounted) setState(() => bouncing = false);
    });
  }

  @override
  void dispose() {
    tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.topic.items[selected];
    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF2),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  BackButtonWidget(
                    onTap: () {
                      tts.stop();
                      Navigator.pop(context);
                    },
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.topic.title,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF243B53),
                      ),
                    ),
                  ),
                  IconButton.filled(
                    onPressed: _speak,
                    style: IconButton.styleFrom(
                      backgroundColor: widget.topic.color,
                    ),
                    icon: const Icon(
                      Icons.volume_up_rounded,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 5,
              child: GestureDetector(
                onTap: () => _select(selected),
                child: Container(
                  margin: const EdgeInsets.fromLTRB(18, 4, 18, 14),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: widget.topic.color.withValues(alpha: .13),
                    borderRadius: BorderRadius.circular(36),
                    border: Border.all(color: widget.topic.color, width: 3),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedScale(
                        scale: bouncing ? 1.18 : 1,
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutBack,
                        child: Text(
                          item.visual,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 112,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          color: widget.topic.color,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.touch_app_rounded,
                            color: Color(0xFF627D98),
                          ),
                          SizedBox(width: 5),
                          Text(
                            'Dokun ve dinle',
                            style: TextStyle(
                              color: Color(0xFF627D98),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 118,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 14),
                scrollDirection: Axis.horizontal,
                itemCount: widget.topic.items.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, i) {
                  final it = widget.topic.items[i];
                  final active = i == selected;
                  return GestureDetector(
                    onTap: () => _select(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 96,
                      decoration: BoxDecoration(
                        color: active ? widget.topic.color : Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: widget.topic.color,
                          width: active ? 3 : 1.5,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            it.visual,
                            style: const TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            it.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: active
                                  ? Colors.white
                                  : const Color(0xFF243B53),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LearnTopic {
  const _LearnTopic(this.title, this.emoji, this.color, this.items);
  final String title, emoji;
  final Color color;
  final List<_LearnItem> items;
}

class _LearnItem {
  const _LearnItem(this.label, this.visual, this.speech);
  final String label, visual, speech;
}
