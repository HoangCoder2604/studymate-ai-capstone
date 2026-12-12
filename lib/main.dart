import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'core/l10n/study_localizations.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/auth/firebase_auth_providers.dart';
import 'data/local/study_database.dart';
import 'data/providers/study_providers.dart';
import 'data/repositories/study_repository.dart';
import 'data/sync/firestore_sync.dart';
import 'data/sync/note_image_sync.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SharedPreferences? preferences;
  try {
    preferences = await SharedPreferences.getInstance();
  } on Exception {
    debugPrint('Không mở được cài đặt trên thiết bị.');
  }

  final options = studyMateFirebaseOptions();
  if (options == null) {
    runApp(
      ProviderScope(
        overrides: [studyPreferencesProvider.overrideWithValue(preferences)],
        child: const StudyMateApp(),
      ),
    );
    return;
  }

  try {
    final app = await Firebase.initializeApp(options: options);
    final auth = FirebaseAuth.instanceFor(app: app);
    final firestore = FirebaseFirestore.instanceFor(app: app);
    if (firebaseEmulatorHost.isNotEmpty) {
      await auth.useAuthEmulator(
        firebaseEmulatorHost,
        9099,
        automaticHostMapping: false,
      );
      firestore.useFirestoreEmulator(
        firebaseEmulatorHost,
        8080,
        automaticHostMapping: false,
      );
    }
    runApp(
      _FirebaseSessions(
        auth: auth,
        firestore: firestore,
        preferences: preferences,
      ),
    );
  } on FirebaseException {
    runApp(
      MaterialApp(
        locale: studyLocale(savedStudyLanguage(preferences)),
        supportedLocales: studySupportedLocales,
        localizationsDelegates: studyLocalizationDelegates,
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: Text(context.tr('Không khởi tạo được Firebase.')),
            ),
          ),
        ),
      ),
    );
  }
}

class _FirebaseSessions extends StatefulWidget {
  const _FirebaseSessions({
    required this.auth,
    required this.firestore,
    required this.preferences,
  });

  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
  final SharedPreferences? preferences;

  @override
  State<_FirebaseSessions> createState() => _FirebaseSessionsState();
}

class _FirebaseSessionsState extends State<_FirebaseSessions> {
  late final _sessions = widget.auth.userChanges().map((user) {
    if (user != null) _legacy = false;
    return user;
  });
  bool _legacy = false;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _sessions,
      builder: (_, snapshot) {
        if (snapshot.hasError) {
          return MaterialApp(
            locale: studyLocale(savedStudyLanguage(widget.preferences)),
            supportedLocales: studySupportedLocales,
            localizationsDelegates: studyLocalizationDelegates,
            home: Scaffold(
              body: Builder(
                builder: (context) => Center(
                  child: Text(
                    context.tr('Không kiểm tra được phiên đăng nhập.'),
                  ),
                ),
              ),
            ),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const MaterialApp(
            home: Scaffold(body: Center(child: CircularProgressIndicator())),
          );
        }
        final user = snapshot.data;
        return _AccountView(
          key: ValueKey(
            user == null ? (_legacy ? 'legacy' : 'login') : 'user:${user.uid}',
          ),
          auth: widget.auth,
          firestore: widget.firestore,
          preferences: widget.preferences,
          user: user,
          legacy: _legacy,
          openLegacy: () => setState(() => _legacy = true),
          closeLegacy: () async => setState(() => _legacy = false),
        );
      },
    );
  }
}

class _AccountView extends StatefulWidget {
  const _AccountView({
    super.key,
    required this.auth,
    required this.firestore,
    required this.preferences,
    required this.user,
    required this.legacy,
    required this.openLegacy,
    required this.closeLegacy,
  });

  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
  final SharedPreferences? preferences;
  final User? user;
  final bool legacy;
  final VoidCallback openLegacy;
  final Future<void> Function() closeLegacy;

  @override
  State<_AccountView> createState() => _AccountViewState();
}

class _AccountViewState extends State<_AccountView> {
  bool get _signedOut => widget.user == null && !widget.legacy;
  late final _router = createAppRouter(
    initialLocation: _signedOut ? '/login' : '/home',
    authOnly: _signedOut,
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final uid = user?.uid;
    final imageApi = noteImageGatewayUri();
    return ProviderScope(
      overrides: [
        studyPreferencesProvider.overrideWithValue(widget.preferences),
        firebaseAuthProvider.overrideWithValue(widget.auth),
        accountUidProvider.overrideWithValue(uid),
        accountEmailProvider.overrideWithValue(user?.email),
        accountDisplayNameProvider.overrideWithValue(user?.displayName),
        openLegacyDataProvider.overrideWithValue(
          _signedOut ? widget.openLegacy : null,
        ),
        leaveAccountProvider.overrideWithValue(
          uid == null ? widget.closeLegacy : widget.auth.signOut,
        ),
        if (uid != null) ...[
          studyDatabaseProvider.overrideWith((ref) {
            final project = widget.auth.app.options.projectId;
            final name = base64Url
                .encode(utf8.encode('$project:$uid'))
                .replaceAll('=', '');
            final database = StudyDatabase(null, 'studymate_account_$name');
            ref.onDispose(() => unawaited(database.close()));
            return database;
          }),
          firestoreSyncProvider.overrideWith((ref) {
            final sync = FirestoreSync(
              database: ref.watch(studyDatabaseProvider),
              firestore: widget.firestore,
              uid: uid,
              isCurrentAccount: () => widget.auth.currentUser?.uid == uid,
            );
            ref.onDispose(sync.dispose);
            sync.start();
            return sync;
          }),
          if (imageApi != null) ...[
            noteImagesEnabledProvider.overrideWithValue(true),
            noteImageSyncProvider.overrideWith((ref) {
              bool isCurrent() => widget.auth.currentUser?.uid == uid;
              final worker = NoteImageSync(
                ref.watch(studyDatabaseProvider),
                widget.firestore
                    .collection('users')
                    .doc(uid)
                    .collection(noteImageCollection),
                NoteImageGateway(imageApi, () async {
                  if (!isCurrent()) return null;
                  return user?.getIdToken();
                }, http.Client()),
                isCurrent,
              )..start();
              ref.onDispose(worker.dispose);
              return worker;
            }),
          ],
        ],
      ],
      child: _signedOut
          ? MaterialApp.router(
              title: 'StudyMate AI',
              locale: studyLocale(savedStudyLanguage(widget.preferences)),
              supportedLocales: studySupportedLocales,
              localizationsDelegates: studyLocalizationDelegates,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: savedStudyThemeMode(widget.preferences),
              routerConfig: _router,
            )
          : StudyMateApp(router: _router),
    );
  }
}

class StudyMateApp extends ConsumerWidget {
  const StudyMateApp({super.key, this.router});

  final GoRouter? router;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = studyLocale(
      ref.watch(userProfileProvider.select((profile) => profile.language)),
    );
    final themeMode = ref.watch(
      userProfileProvider.select((profile) => profile.themeMode),
    );
    ref.watch(firestoreSyncProvider);
    ref.watch(noteImageSyncProvider);
    final (subjectsReady, subjectsFailed) = ref.watch(
      localSubjectsProvider.select((value) => (value.hasValue, value.hasError)),
    );
    final (notesReady, notesFailed) = ref.watch(
      localNotesProvider.select((value) => (value.hasValue, value.hasError)),
    );
    final (profileReady, profileFailed) = ref.watch(
      localProfileProvider.select((value) => (value.hasValue, value.hasError)),
    );
    final (flashcardsReady, flashcardsFailed) = ref.watch(
      localFlashcardsProvider.select(
        (value) => (value.hasValue, value.hasError),
      ),
    );
    final storageFailed =
        subjectsFailed || notesFailed || profileFailed || flashcardsFailed;

    if (storageFailed ||
        !subjectsReady ||
        !notesReady ||
        !profileReady ||
        !flashcardsReady) {
      return MaterialApp(
        title: 'StudyMate AI',
        locale: locale,
        supportedLocales: studySupportedLocales,
        localizationsDelegates: studyLocalizationDelegates,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: storageFailed
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          context.tr('Không mở được dữ liệu trên thiết bị.'),
                        ),
                        TextButton(
                          onPressed: () =>
                              ref.invalidate(studyDatabaseProvider),
                          child: Text(context.tr('Thử lại')),
                        ),
                      ],
                    )
                  : const CircularProgressIndicator(),
            ),
          ),
        ),
      );
    }

    return MaterialApp.router(
      title: 'StudyMate AI',
      locale: locale,
      supportedLocales: studySupportedLocales,
      localizationsDelegates: studyLocalizationDelegates,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router ?? appRouter,
    );
  }
}
