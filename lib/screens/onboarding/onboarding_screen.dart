import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/cinema_theme.dart';
import '../../widgets/onboarding_illustrations.dart';
import '../home/home_screen.dart';

const String onboardingSeenPrefsKey = 'onboarding_seen';
const String userNamePrefsKey = 'user_name';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  final _nameController = TextEditingController();
  int _page = 0;

  static const _slides = [
    _SlideData(
      illustration: TicketIllustration(),
      title: 'Bienvenue dans EpisodeLog',
      body: 'Suis les séries que tu regardes, marque les épisodes vus, '
          'et ne perds jamais le fil — même si tu fais une pause de '
          'six mois entre deux saisons.',
    ),
    _SlideData(
      illustration: ProgressIllustration(),
      title: 'Une progression claire',
      body: 'Pour chaque série, vois en un coup d\'œil combien '
          'd\'épisodes tu as vus, et lequel regarder ensuite.',
    ),
    _SlideData(
      illustration: CollectionIllustration(),
      title: 'Ta collection personnelle',
      body: 'Note tes séries, classe-les par statut (en cours, '
          'terminée, abandonnée), et retrouve tes statistiques de '
          'visionnage.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  bool get _isLastPage => _page == _slides.length; // page virtuelle "prénom"

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(onboardingSeenPrefsKey, true);
    if (_nameController.text.trim().isNotEmpty) {
      await prefs.setString(userNamePrefsKey, _nameController.text.trim());
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalPages = _slides.length + 1; // +1 pour la page prénom

    return Scaffold(
      backgroundColor: CinemaTheme.backdrop,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextButton(
                  onPressed: _finish,
                  child: Text(
                    'Passer',
                    style: TextStyle(color: CinemaTheme.cream.withOpacity(0.55)),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: totalPages,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, index) {
                  if (index < _slides.length) {
                    final slide = _slides[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          slide.illustration,
                          const SizedBox(height: 36),
                          Text(
                            slide.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: CinemaTheme.displayFontFamily,
                              fontWeight: FontWeight.w700,
                              fontSize: 24,
                              color: CinemaTheme.cream,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            slide.body,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              height: 1.4,
                              color: CinemaTheme.cream.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  // Page finale : demande le prénom (optionnel) pour
                  // personnaliser l'accueil — équivalent simple d'un
                  // "compte utilisateur" sans backend ni mot de passe.
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.movie_creation_outlined,
                            size: 64, color: CinemaTheme.gold),
                        const SizedBox(height: 24),
                        const Text(
                          'Comment veux-tu qu\'on t\'appelle ?',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: CinemaTheme.displayFontFamily,
                            fontWeight: FontWeight.w700,
                            fontSize: 22,
                            color: CinemaTheme.cream,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Facultatif — juste pour personnaliser l\'accueil.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: CinemaTheme.cream.withOpacity(0.6)),
                        ),
                        const SizedBox(height: 24),
                        TextField(
                          controller: _nameController,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: CinemaTheme.cream, fontSize: 18),
                          decoration: InputDecoration(
                            hintText: 'Ton prénom',
                            hintStyle: TextStyle(color: CinemaTheme.cream.withOpacity(0.4)),
                            filled: true,
                            fillColor: CinemaTheme.card,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(totalPages, (i) {
                final isActive = i == _page;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: isActive ? 22 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: isActive ? CinemaTheme.gold : CinemaTheme.card,
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    if (_isLastPage) {
                      _finish();
                    } else {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      );
                    }
                  },
                  child: Text(_isLastPage ? 'Découvrir EpisodeLog' : 'Suivant'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlideData {
  final Widget illustration;
  final String title;
  final String body;
  const _SlideData({required this.illustration, required this.title, required this.body});
}
