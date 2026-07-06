import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart' as path_provider;

// 👇 Conditional import – web vs mobile
import 'web_platform.dart' if (dart.library.html) 'web_platform.dart' if (dart.library.io) 'web_platform_stub.dart';

import 'blocs/movies_bloc/movies_bloc.dart';
import 'blocs/search_bloc/search_bloc.dart';
import 'blocs/anime_bloc/anime_bloc.dart';
import 'blocs/watchlist_bloc/watchlist_bloc.dart';
import 'services/api_service.dart';
import 'routes/app_router.dart';
import 'models/watchlist_item.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ─── WebView platform initialization ───
  initWebViewPlatform();  // uses correct implementation per platform

  // ─── Load environment variables ───
  await dotenv.load();

  // ─── Hive initialization ───
  if (kIsWeb) {
    Hive.init(''); // Web uses IndexedDB – sync
  } else {
    final appDocumentDir = await path_provider.getApplicationDocumentsDirectory();
    Hive.init(appDocumentDir.path);
  }

  Hive.registerAdapter(WatchlistItemAdapter());
  await Hive.openBox<WatchlistItem>('watchlist');

  // ─── Run the app ───
  runApp(const MyApp());   // ✅ correct case
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => MoviesBloc(ApiService())),
        BlocProvider(create: (context) => SearchBloc(ApiService())),
        BlocProvider(create: (context) => AnimeBloc(ApiService())),
        BlocProvider(create: (context) => WatchlistBloc()),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'MovieSurf',
        theme: ThemeData.dark().copyWith(
          scaffoldBackgroundColor: Colors.black,
          primaryColor: Colors.blue,
        ),
        routerConfig: appRouter,
      ),
    );
  }
}