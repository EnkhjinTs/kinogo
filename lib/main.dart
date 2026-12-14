import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

import 'common.dart';
import 'firebase_options.dart';
import 'models/movie.dart';
import 'models/rental.dart';
import 'screens/home_tab.dart';
import 'screens/movie_page.dart';
import 'screens/plan_tab.dart';
import 'screens/profile_tab.dart';
import 'screens/search_tab.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const KinoGoApp());
}

@Preview(name: 'KinoGo Mobile', size: Size(390, 844))
Widget kinoGoMobilePreview() => const KinoGoApp();

class KinoGoApp extends StatelessWidget {
  const KinoGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KinoGo',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const KinoGoHome(),
    );
  }
}

class KinoGoHome extends StatefulWidget {
  const KinoGoHome({super.key});

  @override
  State<KinoGoHome> createState() => _KinoGoHomeState();
}

class _KinoGoHomeState extends State<KinoGoHome> {
  int _tab = 0;

  // Түрээс болон сарын багцын демо эрхийг хэрэглэгчээр нь ялгана.
  final _plans = <String, DateTime>{};
  final _rentals = <String, Map<String, Rental>>{};

  bool _active(DateTime? expiry) =>
      expiry != null && expiry.isAfter(DateTime.now());

  Future<void> _checkout({Movie? movie}) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      setState(() => _tab = 3);
      notify(context, 'Эхлээд бүртгүүлэх эсвэл нэвтэрнэ үү.');
      return;
    }

    final monthly = movie == null;
    final currentExpiry = monthly
        ? _plans[user.uid]
        : _rentals[user.uid]?[movie.id]?.until;

    if (_active(currentExpiry)) {
      notify(context, 'Демо эрх идэвхтэй байна.');
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(monthly ? 'Сарын багц' : 'Кино түрээслэх'),
        content: Text(
          monthly
              ? 'KinoGo Plus\n₮9,900 · 30 хоног\n\nТуршилтын төлбөр'
              : '${movie.title}\n₮2,900 · 48 цаг\n\nТуршилтын төлбөр',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Буцах'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Демо төлбөр батлах'),
          ),
        ],
      ),
    );

    if (!mounted ||
        confirmed != true ||
        FirebaseAuth.instance.currentUser?.uid != user.uid) {
      return;
    }

    final now = DateTime.now();
    setState(() {
      if (movie == null) {
        _plans[user.uid] = now.add(const Duration(days: 30));
      } else {
        final rentals = _rentals.putIfAbsent(user.uid, () => {});
        rentals[movie.id] = Rental(movie, now.add(const Duration(hours: 48)));
      }
    });

    notify(context, 'Туршилтын захиалга баталгаажлаа.');
  }

  void _openMovie(Movie movie) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MoviePage(
          movie: movie,
          onPurchase: () => _checkout(movie: movie.inPlan ? null : movie),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        final user = snapshot.data;
        final waiting = snapshot.connectionState == ConnectionState.waiting;
        final planExpiry = user == null ? null : _plans[user.uid];
        final rentals = user == null
            ? const <Rental>[]
            : (_rentals[user.uid]?.values ?? const <Rental>[])
                .where((r) => _active(r.until))
                .toList();

        return Scaffold(
          appBar: AppBar(
            title: Text(
              ['KinoGo', 'Хайлт', 'Сарын багц', 'Профайл'][_tab],
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                // IndexedStack: таб солиход API-аас дахин татахгүй.
                child: IndexedStack(
                  index: _tab,
                  children: [
                    HomeTab(onOpenMovie: _openMovie),
                    SearchTab(onOpenMovie: _openMovie),
                    PlanTab(
                      active: _active(planExpiry),
                      onBuy: () => _checkout(),
                    ),
                    waiting
                        ? const Center(child: CircularProgressIndicator())
                        : ProfileTab(
                            user: user,
                            planExpiry: _active(planExpiry) ? planExpiry : null,
                            rentals: rentals,
                            onOpenMovie: _openMovie,
                          ),
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (index) => setState(() => _tab = index),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                label: 'Нүүр',
              ),
              NavigationDestination(icon: Icon(Icons.search), label: 'Хайлт'),
              NavigationDestination(
                icon: Icon(Icons.subscriptions_outlined),
                label: 'Багц',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                label: 'Профайл',
              ),
            ],
          ),
        );
      },
    );
  }
}
