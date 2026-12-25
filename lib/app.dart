import 'package:flutter/material.dart';

import 'pages/scouting_home_page.dart';
import 'services/supabase_match_repository.dart';
import 'theme/app_colors.dart';

class LiveScoutingApp extends StatelessWidget {
  const LiveScoutingApp({super.key, this.matchRepository});

  final MatchRepository? matchRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Live Scouting',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: kBg,
        colorScheme: const ColorScheme.dark(
          primary: kGold,
          secondary: kRed,
          surface: kCard,
        ),
        cardColor: kCard,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: kBgElevated,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 10,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: kBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: kBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: kGold),
          ),
        ),
      ),
      builder:
          (context, child) => Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          ),
      home: ScoutingHomePage(matchRepository: matchRepository),
    );
  }
}
