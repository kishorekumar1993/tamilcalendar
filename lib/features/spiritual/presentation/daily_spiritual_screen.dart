import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers/app_providers.dart';
import '../../../core/constants/app_strings.dart';
import '../../../shared/widgets/heritage_header.dart';
import '../../../shared/widgets/premium_card.dart';

/// Daily Spiritual screen featuring Daily Thirukkural (குறள் + விளக்கம்),
/// Daily Thought (இன்றைய சிந்தனை), and Daily Slokam (தினசரி ஸ்லோகம்).
class DailySpiritualScreen extends ConsumerWidget {
  const DailySpiritualScreen({super.key});

  static const _kurals = [
    (
      'அகர முதல எழுத்தெல்லாம் ஆதி\nபகவன் முதற்றே உலகு.',
      'எழுத்துக்கள் எல்லாம் அகரத்தை அடிப்படையாகக் கொண்டிருக்கின்றன; அதுபோல உலகம் இறைவனை அடிப்படையாகக் கொண்டிருக்கிறது.',
      'As the letter A is the first of all letters, so the eternal God is first in the world.',
    ),
    (
      'கற்க கசடறக் கற்பவை கற்றபின்\nநிற்க அதற்குத் தக.',
      'கற்க வேண்டிய நூல்களைக் குற்றமறக் கற்க வேண்டும்; கற்ற பிறகு அவற்றின் வழி நடக்க வேண்டும்.',
      'Learn thoroughly without flaw what ought to be learned, and live in accordance with that learning.',
    ),
    (
      'மனத்துக்கண் மாசிலன் ஆதல் அனைத்தறன்\nஆகுல நீர பிற.',
      'மனதில் குற்றம் இல்லாமல் தூய்மையாக இருப்பதே சிறந்த அறம்; மற்றவை எல்லாம் வெறும் ஆரவாரமே.',
      'Purity of mind is the essence of all virtue; all else is mere outward show.',
    ),
    (
      'இனிய உளவாக இன்னாத கூறல்\nகனியிருப்பக் காய்கவர்ந் தற்று.',
      'இனிய சொற்கள் இருக்கும்போது கடுமையான சொற்களைப் பேசுவது, கனி இருக்கும்போது காயை உண்பது போன்றது.',
      'To speak harsh words when sweet words are available is like choosing unripe fruit over ripe.',
    ),
    (
      'நன்றி மறப்பது நன்றன்று நன்றல்லது\nஅன்றே மறப்பது நன்று.',
      'பிறர் செய்த நன்மையை மறப்பது நல்லதல்ல; தீமையை உடனே மறந்துவிடுவது நல்லது.',
      'Never forget a kindness done to you; forget an injury the very moment it occurs.',
    ),
    (
      'தீயினால் சுட்டபுண் உள்ளாறும் ஆறாதே\nநாவினால் சுட்ட வடு.',
      'நெருப்பினால் ஏற்பட்ட புண் ஆறிவிடும்; ஆனால் கடுஞ்சொல்லால் ஏற்பட்ட மனவடு என்றும் ஆறாது.',
      'A burn caused by fire heals in time, but a wound inflicted by the tongue never heals.',
    ),
    (
      'எப்பொருள் யார்யார்வாய்க் கேட்பினும் அப்பொருள்\nமெய்ப்பொருள் காண்ப தறிவு.',
      'எந்தப் பொருளை யார் சொல்லக் கேட்டாலும், அதன் உண்மையான பொருளை ஆராய்ந்து அறிவதே அறிவாகும்.',
      'To discern the true essence of whatever is heard from anyone is true wisdom.',
    ),
  ];

  static const _thoughts = [
    ('நல்ல எண்ணங்களே நல்ல செயல்களுக்கு அடிப்படை.', 'Good thoughts are the foundation of noble deeds.'),
    ('அமைதியான மனம் எந்தச் சூழலிலும் சரியான வழியைக் காட்டும்.', 'A calm mind reveals the right path in every situation.'),
    ('நேரத்தை மதிப்பவர்கள் வாழ்வில் உயர்வார்கள்.', 'Those who respect time rise steadily in life.'),
    ('பிறருக்கு உதவும் கைகளே இறைவனுக்கு நெருக்கமானவை.', 'Hands that help others are closest to the Divine.'),
    ('பொறுமையும் முயற்சியும் இணைந்தால் வெற்றி நிச்சயம்.', 'When patience meets perseverance, success is certain.'),
  ];

  static const _slokams = [
    (
      'வக்ரதுண்ட மஹாகாய சூர்யகோடி சமப்ரப |\nநிர்விக்னம் குரு மே தேவ சர்வகார்யேஷு சர்வதா ||',
      'விநாயகர் மந்திரம் — அனைத்துச் செயல்களும் தடையின்றி இனிதே நிறைவேற.',
      'Ganesha Slokam — For auspicious, obstacle-free beginnings.',
    ),
    (
      'அசதோ மா சத்கமய | தமசோ மா ஜ்யோதிர்கமய |\nமிருத்யோர் மா அமிர்தம் கமய ||',
      'சாந்தி மந்திரம் — அறியாமையிலிருந்து அறிவொளி நோக்கி.',
      'Shanti Mantram — From darkness lead us to eternal light.',
    ),
    (
      'ஸர்வே பவந்து சுகின: ஸர்வே சந்து நிராமயா: |\nஸர்வே பத்ராணி பச்யந்து மா கச்சித் து:க்கபாக்பவேத் ||',
      'உலக நல வாழ்த்து — அனைவரும் நலமும் மகிழ்ச்சியும் பெற.',
      'Universal Prayer — May all beings live in peace and well-being.',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings(ref.watch(languageProvider));
    final selectedDate = ref.watch(selectedDateProvider);
    final daySeed = selectedDate.day + selectedDate.month * 31;

    final kural = _kurals[daySeed % _kurals.length];
    final thought = _thoughts[daySeed % _thoughts.length];
    final slokam = _slokams[daySeed % _slokams.length];
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: HeritageSubAppBar(
        title: strings.spiritualTitle,
        subtitle: strings.spiritualSubtitle,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: [
          SectionTitle(
            title: strings.isTamil ? 'திருக்குறள்' : 'Daily Thirukkural',
          ),
          const SizedBox(height: 10),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: theme.brightness == Brightness.dark
                    ? const [Color(0xFF5A141A), Color(0xFF2D0A0D)]
                    : const [Color(0xFF8B1620), Color(0xFF540B11)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFFE0B152),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF540B11).withValues(alpha: 0.22),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kural.$1,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1.5,
                  ),
                ),
                Divider(
                  height: 22,
                  color: const Color(0xFFE0B152).withValues(alpha: 0.4),
                ),
                Text(
                  strings.isTamil ? kural.$2 : kural.$3,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    height: 1.45,
                    color: const Color(0xFFFFE4B5),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SectionTitle(
            title: strings.isTamil ? 'இன்றைய சிந்தனை' : 'Daily Thought',
          ),
          const SizedBox(height: 10),
          PremiumCard(
            child: Row(
              children: [
                const IconBadge(
                  icon: Icons.lightbulb_rounded,
                  color: Color(0xFFD98218),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    strings.isTamil ? thought.$1 : thought.$2,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SectionTitle(
            title: strings.isTamil ? 'தினசரி ஸ்லோகம்' : 'Daily Slokam',
          ),
          const SizedBox(height: 10),
          PremiumCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  slokam.$1,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  strings.isTamil ? slokam.$2 : slokam.$3,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
