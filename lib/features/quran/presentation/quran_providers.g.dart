// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quran_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(quranRepository)
final quranRepositoryProvider = QuranRepositoryProvider._();

final class QuranRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<QuranRepository>,
          QuranRepository,
          FutureOr<QuranRepository>
        >
    with $FutureModifier<QuranRepository>, $FutureProvider<QuranRepository> {
  QuranRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'quranRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$quranRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<QuranRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<QuranRepository> create(Ref ref) {
    return quranRepository(ref);
  }
}

String _$quranRepositoryHash() => r'350340e27eaa7ffca912f87d30f76f30e7f8476a';

@ProviderFor(userQuranRepository)
final userQuranRepositoryProvider = UserQuranRepositoryProvider._();

final class UserQuranRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<UserQuranRepository>,
          UserQuranRepository,
          FutureOr<UserQuranRepository>
        >
    with
        $FutureModifier<UserQuranRepository>,
        $FutureProvider<UserQuranRepository> {
  UserQuranRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'userQuranRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$userQuranRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<UserQuranRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<UserQuranRepository> create(Ref ref) {
    return userQuranRepository(ref);
  }
}

String _$userQuranRepositoryHash() =>
    r'56b3a0d2ff33b32cf6307226355cac57245ec09f';

@ProviderFor(surahList)
final surahListProvider = SurahListProvider._();

final class SurahListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Surah>>,
          List<Surah>,
          FutureOr<List<Surah>>
        >
    with $FutureModifier<List<Surah>>, $FutureProvider<List<Surah>> {
  SurahListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'surahListProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$surahListHash();

  @$internal
  @override
  $FutureProviderElement<List<Surah>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Surah>> create(Ref ref) {
    return surahList(ref);
  }
}

String _$surahListHash() => r'b707de997fa6894265cad6e1dcf703bcb4555d2b';

@ProviderFor(juzList)
final juzListProvider = JuzListProvider._();

final class JuzListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<JuzSummary>>,
          List<JuzSummary>,
          FutureOr<List<JuzSummary>>
        >
    with $FutureModifier<List<JuzSummary>>, $FutureProvider<List<JuzSummary>> {
  JuzListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'juzListProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$juzListHash();

  @$internal
  @override
  $FutureProviderElement<List<JuzSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<JuzSummary>> create(Ref ref) {
    return juzList(ref);
  }
}

String _$juzListHash() => r'558839089d6485c44ef3b63b4e05eb6160966ea6';

@ProviderFor(surahDetail)
final surahDetailProvider = SurahDetailFamily._();

final class SurahDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<SurahDetailData?>,
          SurahDetailData?,
          FutureOr<SurahDetailData?>
        >
    with $FutureModifier<SurahDetailData?>, $FutureProvider<SurahDetailData?> {
  SurahDetailProvider._({
    required SurahDetailFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'surahDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$surahDetailHash();

  @override
  String toString() {
    return r'surahDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<SurahDetailData?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SurahDetailData?> create(Ref ref) {
    final argument = this.argument as int;
    return surahDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SurahDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$surahDetailHash() => r'e2b1cd96d9b2b6bb56ecd2fee3a3c99cd07946b0';

final class SurahDetailFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<SurahDetailData?>, int> {
  SurahDetailFamily._()
    : super(
        retry: null,
        name: r'surahDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SurahDetailProvider call(int surahId) =>
      SurahDetailProvider._(argument: surahId, from: this);

  @override
  String toString() => r'surahDetailProvider';
}

@ProviderFor(lastReadPosition)
final lastReadPositionProvider = LastReadPositionProvider._();

final class LastReadPositionProvider
    extends
        $FunctionalProvider<
          AsyncValue<LastReadPosition?>,
          LastReadPosition?,
          Stream<LastReadPosition?>
        >
    with
        $FutureModifier<LastReadPosition?>,
        $StreamProvider<LastReadPosition?> {
  LastReadPositionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lastReadPositionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lastReadPositionHash();

  @$internal
  @override
  $StreamProviderElement<LastReadPosition?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<LastReadPosition?> create(Ref ref) {
    return lastReadPosition(ref);
  }
}

String _$lastReadPositionHash() => r'aafb8ff66251833f44a5259e710ee0c707f296ea';

@ProviderFor(surahBookmarks)
final surahBookmarksProvider = SurahBookmarksFamily._();

final class SurahBookmarksProvider
    extends
        $FunctionalProvider<AsyncValue<Set<int>>, Set<int>, Stream<Set<int>>>
    with $FutureModifier<Set<int>>, $StreamProvider<Set<int>> {
  SurahBookmarksProvider._({
    required SurahBookmarksFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'surahBookmarksProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$surahBookmarksHash();

  @override
  String toString() {
    return r'surahBookmarksProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Set<int>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Set<int>> create(Ref ref) {
    final argument = this.argument as int;
    return surahBookmarks(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SurahBookmarksProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$surahBookmarksHash() => r'87bec6fa8f6c39747578b760a51947cd88624603';

final class SurahBookmarksFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Set<int>>, int> {
  SurahBookmarksFamily._()
    : super(
        retry: null,
        name: r'surahBookmarksProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SurahBookmarksProvider call(int surahId) =>
      SurahBookmarksProvider._(argument: surahId, from: this);

  @override
  String toString() => r'surahBookmarksProvider';
}

@ProviderFor(bookmarkDisplayList)
final bookmarkDisplayListProvider = BookmarkDisplayListProvider._();

final class BookmarkDisplayListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<BookmarkDisplayItem>>,
          List<BookmarkDisplayItem>,
          Stream<List<BookmarkDisplayItem>>
        >
    with
        $FutureModifier<List<BookmarkDisplayItem>>,
        $StreamProvider<List<BookmarkDisplayItem>> {
  BookmarkDisplayListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bookmarkDisplayListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bookmarkDisplayListHash();

  @$internal
  @override
  $StreamProviderElement<List<BookmarkDisplayItem>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<BookmarkDisplayItem>> create(Ref ref) {
    return bookmarkDisplayList(ref);
  }
}

String _$bookmarkDisplayListHash() =>
    r'658e7390f28da3023f9e620ebbb435660fb5f1e8';

@ProviderFor(quranSearchResults)
final quranSearchResultsProvider = QuranSearchResultsFamily._();

final class QuranSearchResultsProvider
    extends
        $FunctionalProvider<
          AsyncValue<QuranSearchResultPage>,
          QuranSearchResultPage,
          FutureOr<QuranSearchResultPage>
        >
    with
        $FutureModifier<QuranSearchResultPage>,
        $FutureProvider<QuranSearchResultPage> {
  QuranSearchResultsProvider._({
    required QuranSearchResultsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'quranSearchResultsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$quranSearchResultsHash();

  @override
  String toString() {
    return r'quranSearchResultsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<QuranSearchResultPage> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<QuranSearchResultPage> create(Ref ref) {
    final argument = this.argument as String;
    return quranSearchResults(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is QuranSearchResultsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$quranSearchResultsHash() =>
    r'93ee7d19f2ff10b97f076ef95868e805cbd4cc66';

final class QuranSearchResultsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<QuranSearchResultPage>, String> {
  QuranSearchResultsFamily._()
    : super(
        retry: null,
        name: r'quranSearchResultsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  QuranSearchResultsProvider call(String rawQuery) =>
      QuranSearchResultsProvider._(argument: rawQuery, from: this);

  @override
  String toString() => r'quranSearchResultsProvider';
}
