import 'package:flutter_riverpod/flutter_riverpod.dart';

// When true, the router skips Supabase auth checks and the auth notifier
// accepts the demo credentials below without hitting the network.
// DEMO credentials: classCode=ECO8A  username=student1  pin=1234
final demoModeProvider = StateProvider<bool>((ref) => false);
