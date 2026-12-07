// Firebase de HOMOLOGAÇÃO (projeto versas-aplicativos-homologacao).
// Gerado a partir de android/app/src/hml/google-services.json.
// Produção continua em firebase_options.dart.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptionsHml {
  static FirebaseOptions get currentPlatform {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return android;
    }

    throw UnsupportedError(
      'DefaultFirebaseOptionsHml só está configurado para Android.',
    );
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC5suD42VQDRwaDAKlpvUiUqmzN1TDUf4E',
    appId: '1:317933760820:android:0c8b6731fde967474d7561',
    messagingSenderId: '317933760820',
    projectId: 'versas-aplicativos-homologacao',
    storageBucket: 'versas-aplicativos-homologacao.firebasestorage.app',
  );
}
