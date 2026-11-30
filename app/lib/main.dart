import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/app.dart';
import 'package:hometown_workforce/bootstrap.dart';

Future<void> main() async {
  await bootstrap(() => const ProviderScope(child: HometownApp()));
}
