import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

final supabaseReadyProvider = Provider<bool>((ref) => false);

Future<bool> initSupabase() async {
  if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) return false;
  try {
    await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseAnonKey);
    if (Supabase.instance.client.auth.currentUser == null) {
      await Supabase.instance.client.auth.signInAnonymously();
    }
    return true;
  } catch (_) {
    return false;
  }
}
