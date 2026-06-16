import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:isar/isar.dart';

// you'll create these files next
import 'core/isar_client.dart';
import 'app.dart';
import 'core/env.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // init supabase
  await Supabase.initialize(
    url: Env.supabaseUrl,        // paste from step 3b
    anonKey: Env.supabaseAnonKey,       // paste from step 3b
  );

  // init isar
//paxi halne isarclient.dart ma content halesi natra run garda error auxa 
  runApp(
    const ProviderScope(   // wraps everything — required for Riverpod
      child: MyApp(),
    ),
  );
}