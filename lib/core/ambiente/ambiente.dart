import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/services.dart' show appFlavor;
import 'package:gestor_fire/firebase_options.dart';
import 'package:gestor_fire/firebase_options_hml.dart';

/// Ambiente definido pelo flavor do build (`--flavor hml` ou `--flavor prod`).
///
/// Só usa PRODUÇÃO quando o flavor é explicitamente `prod`; qualquer outro
/// caso cai em homologação.
abstract final class Ambiente {
  static bool get isProducao => appFlavor == 'prod';

  static FirebaseOptions get firebaseOptions =>
      isProducao
          ? DefaultFirebaseOptions.currentPlatform
          : DefaultFirebaseOptionsHml.currentPlatform;
}
