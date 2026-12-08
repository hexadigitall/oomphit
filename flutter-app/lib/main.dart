import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/oomph_app.dart';
import 'services/local_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final store = await LocalStore.create();
  runApp(OomphApp(store: store));
}
