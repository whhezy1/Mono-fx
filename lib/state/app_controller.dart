import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app_links/app_links.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:local_auth/local_auth.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/auth/auth.dart';
import '../core/constants/currency_data.dart';
import '../core/ledger/ledger.dart';
import '../core/notifications/notification_service.dart';
import '../core/speech/tts_service.dart';
import '../core/models/alert.dart';
import '../core/models/auth_user.dart';
import '../core/models/conversion_entry.dart';
import '../core/models/folder.dart';
import '../core/models/settings.dart';
import '../core/money/money.dart';
import '../core/storage/storage_keys.dart';

enum AppThemeMode { dark, light }
enum RateStatus { boot, live, cached, offline, fallback }
enum AppView { home, basket, history, alerts, folders, calculator, profile, settings }

class AppState {
  const AppState({
    this.user,
    this.booting = true,
    this.theme = AppThemeMode.dark,
    this.view = AppView.home,
    this.from = 'USD',
    this.to = 'EUR',
    this.raw = '1000',
    this.rates = fallbackRates,
    this.rateStatus = RateStatus.boot,
    this.lastUpdated,
    this.online = true,
    this.refreshing = false,
    this.settings = UserSettings.defaults,
    this.history = const [],
    this.folders = const [],
    this.alerts = const [],
    this.favs = const ['EUR', 'GBP', 'JPY'],
    this.pairs = const [
      WatchPair(id: 'p_usdeur', from: 'USD', to: 'EUR'),
      WatchPair(id: 'p_gbpngn', from: 'GBP', to: 'NGN'),
    ],
    this.basketTargets = defaultBasketTargets,
    this.feePct = 0,
    this.padOpen = true,
    this.toast,
    this.amountsRevealed = false,
    this.assetPrices = const {},
    this.chartPoints = const [],
    this.chartLoading = false,
    this.chartEstimated = false,
    this.locked = false,
    this.biometricOptInPending = false,
  });

  final AuthUser? user;
  final bool booting;
  final AppThemeMode theme;
  final AppView view;
  final String from;
  final String to;
  final String raw;
  final Map<String, double> rates;
  final RateStatus rateStatus;
  final int? lastUpdated;
  final bool online;
  final bool refreshing;
  final UserSettings settings;
  final List<ConversionEntry> history;
  final List<ExpenseFolder> folders;
  final List<RateAlert> alerts;
  final List<String> favs;
  final List<WatchPair> pairs;
  final List<String> basketTargets;
  final double feePct;
  final bool padOpen;
  final String? toast;
  final bool amountsRevealed;
  final Map<String, double> assetPrices;
  final List<HistoryPoint> chartPoints;
  final bool chartLoading;
  final bool chartEstimated;
  final bool locked;
  final bool biometricOptInPending;

  double? get rate {
    final base = crossRate(rates, from, to);
    if (base == null) return null;
    if (!settings.manualRate) return base;
    final key = '$from/$to';
    final custom = double.tryParse(settings.manualRates[key] ?? '');
    if (custom != null && custom > 0) return custom;
    return null;
  }

  double get amount => amountOf(raw);
  double get result => (rate ?? 0) * amount;

  bool get hideAmounts => settings.hideAmounts && !amountsRevealed;

  String displayAmount(String formatted) => hideAmounts ? '••••••' : formatted;

  AppState copyWith({
    AuthUser? user,
    bool clearUser = false,
    bool? booting,
    AppThemeMode? theme,
    AppView? view,
    String? from,
    String? to,
    String? raw,
    Map<String, double>? rates,
    RateStatus? rateStatus,
    int? lastUpdated,
    bool clearLastUpdated = false,
    bool? online,
    bool? refreshing,
    UserSettings? settings,
    List<ConversionEntry>? history,
    List<ExpenseFolder>? folders,
    List<RateAlert>? alerts,
    List<String>? favs,
    List<WatchPair>? pairs,
    List<String>? basketTargets,
    double? feePct,
    bool? padOpen,
    String? toast,
    bool clearToast = false,
    bool? amountsRevealed,
    Map<String, double>? assetPrices,
    List<HistoryPoint>? chartPoints,
    bool? chartLoading,
    bool? chartEstimated,
    bool? locked,
    bool? biometricOptInPending,
  }) {
    return AppState(
      user: clearUser ? null : (user ?? this.user),
      booting: booting ?? this.booting,
      theme: theme ?? this.theme,
      view: view ?? this.view,
      from: from ?? this.from,
      to: to ?? this.to,
      raw: raw ?? this.raw,
      rates: rates ?? this.rates,
      rateStatus: rateStatus ?? this.rateStatus,
      lastUpdated: clearLastUpdated ? null : (lastUpdated ?? this.lastUpdated),
      online: online ?? this.online,
      refreshing: refreshing ?? this.refreshing,
      settings: settings ?? this.settings,
      history: history ?? this.history,
      folders: folders ?? this.folders,
      alerts: alerts ?? this.alerts,
      favs: favs ?? this.favs,
      pairs: pairs ?? this.pairs,
      basketTargets: basketTargets ?? this.basketTargets,
      feePct: feePct ?? this.feePct,
      padOpen: padOpen ?? this.padOpen,
      toast: clearToast ? null : (toast ?? this.toast),
      amountsRevealed: amountsRevealed ?? this.amountsRevealed,
      assetPrices: assetPrices ?? this.assetPrices,
      chartPoints: chartPoints ?? this.chartPoints,
      chartLoading: chartLoading ?? this.chartLoading,
      chartEstimated: chartEstimated ?? this.chartEstimated,
      locked: locked ?? this.locked,
      biometricOptInPending: biometricOptInPending ?? this.biometricOptInPending,
    );
  }
}

class WatchPair {
  const WatchPair({required this.id, required this.from, required this.to});
  final String id;
  final String from;
  final String to;
  Map<String, dynamic> toJson() => {'id': id, 'from': from, 'to': to};
  static WatchPair? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final m = Map<String, dynamic>.from(raw);
    if (m['id'] is! String || m['from'] is! String || m['to'] is! String) return null;
    return WatchPair(id: m['id'] as String, from: m['from'] as String, to: m['to'] as String);
  }
}

const defaultBasketTargets = ['EUR', 'GBP', 'JPY', 'NGN', 'CNY', 'INR', 'BTC', 'ETH', 'XAU', 'XAG'];

final appControllerProvider = StateNotifierProvider<AppController, AppState>((ref) {
  return AppController();
});

class AppController extends StateNotifier<AppState> {
  AppController() : super(const AppState()) {
    _init();
  }

  SharedPreferences? _prefs;
  final _auth = AuthStore();
  StreamSubscription<List<ConnectivityResult>>? _connSub;
  StreamSubscription<Uri>? _linkSub;
  final _appLinks = AppLinks();
  final _localAuth = LocalAuthentication();
  Timer? _logTimer;
  Timer? _revealTimer;
  bool _touched = false;

  Future<void> _init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      _loadTheme();
      _restoreAuth();
      _listenConnectivity();
      unawaited(_initDeepLinks());
      final padOpen = _prefs?.getBool(StorageKeys.padOpen);
      if (padOpen != null) state = state.copyWith(padOpen: padOpen);
    } catch (e, st) {
      debugPrint('MONO FX boot error: $e\n$st');
    } finally {
      if (mounted) state = state.copyWith(booting: false);
    }
    try {
      await NotificationService.instance.init();
      await NotificationService.instance.requestPermission();
    } catch (e, st) {
      debugPrint('MONO FX notification init skipped: $e\n$st');
    }
    try {
      await TtsService.instance.init();
    } catch (e, st) {
      debugPrint('MONO FX TTS init skipped: $e\n$st');
    }
    await refreshRates();
    if (!state.settings.dataSaver) await refreshAssets();
  }

  void _loadTheme() {
    final t = _prefs?.getString(StorageKeys.theme);
    if (t == 'light') state = state.copyWith(theme: AppThemeMode.light);
  }

  void toggleTheme() {
    final next = state.theme == AppThemeMode.dark ? AppThemeMode.light : AppThemeMode.dark;
    state = state.copyWith(theme: next);
    _prefs?.setString(StorageKeys.theme, next.name);
  }

  void setView(AppView view) => state = state.copyWith(view: view);
  void setFrom(String code) {
    state = state.copyWith(from: code);
    fetchChart();
  }

  void setTo(String code) {
    state = state.copyWith(to: code);
    fetchChart();
  }

  void setRaw(String raw) => state = state.copyWith(raw: raw);
  void setFeePct(double v) {
    final fee = v.clamp(0, 50).toDouble();
    state = state.copyWith(feePct: fee);
    _saveUserKey('fee', fee);
  }

  void setPadOpen(bool open) {
    state = state.copyWith(padOpen: open);
    _prefs?.setBool(StorageKeys.padOpen, open);
  }

  void toast(String msg) {
    state = state.copyWith(toast: msg);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted && state.toast == msg) state = state.copyWith(clearToast: true);
    });
  }

  void revealAmountsTemporarily() {
    if (!state.settings.hideAmounts) return;
    state = state.copyWith(amountsRevealed: true);
    _revealTimer?.cancel();
    _revealTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) state = state.copyWith(amountsRevealed: false);
    });
  }

  void _listenConnectivity() {
    _connSub = Connectivity().onConnectivityChanged.listen((results) {
      final online = !results.contains(ConnectivityResult.none);
      state = state.copyWith(online: online, rateStatus: online ? state.rateStatus : (state.rateStatus == RateStatus.live ? RateStatus.offline : state.rateStatus));
      if (online && !state.settings.dataSaver) {
        refreshRates();
        refreshAssets();
      }
    });
  }

  Future<void> _initDeepLinks() async {
    try {
      final initial = await _appLinks.getInitialLink();
      if (initial != null) _handleDeepLink(initial);
    } catch (_) {}
    _linkSub = _appLinks.uriLinkStream.listen(_handleDeepLink, onError: (_) {});
  }

  void _handleDeepLink(Uri uri) {
    if (uri.scheme != 'monofx') return;
    if (uri.host == 'convert') {
      final from = uri.queryParameters['from']?.toUpperCase();
      final to = uri.queryParameters['to']?.toUpperCase();
      final amount = uri.queryParameters['amount'];
      if (from != null && from.isNotEmpty) state = state.copyWith(from: from);
      if (to != null && to.isNotEmpty) state = state.copyWith(to: to);
      if (amount != null && amount.isNotEmpty) state = state.copyWith(raw: amount);
      state = state.copyWith(view: AppView.home);
      fetchChart();
      toast('OPENED FROM LINK');
    }
  }

  Future<void> refreshRates({bool force = false}) async {
    if (state.refreshing) return;
    final cached = _readCachedRates();
    final cacheFresh = cached != null && DateTime.now().millisecondsSinceEpoch - cached.$2 < 10 * 60 * 1000;
    if (!force && cacheFresh && state.rateStatus == RateStatus.live) {
      state = state.copyWith(refreshing: false);
      return;
    }
    if (state.settings.dataSaver && !force) {
      if (cached != null) {
        state = state.copyWith(rates: {...cached.$1, ..._assetAsRates(state.assetPrices)}, lastUpdated: cached.$2, rateStatus: state.online ? RateStatus.cached : RateStatus.offline);
      }
      await fetchChart(force: false);
      return;
    }
    state = state.copyWith(refreshing: true);
    try {
      final res = await http.get(Uri.parse('https://open.er-api.com/v6/latest/USD')).timeout(const Duration(seconds: 8));
      if (res.statusCode < 200 || res.statusCode >= 300) throw Exception('HTTP ${res.statusCode}');
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      if (json['result'] != 'success' || json['rates'] is! Map) throw Exception('bad payload');
      final live = <String, double>{};
      (json['rates'] as Map).forEach((k, v) {
        if (v is num && v.isFinite) live['$k'] = v.toDouble();
      });
      final merged = <String, double>{...fallbackRates, ...live, ..._assetAsRates(state.assetPrices)};
      final time = DateTime.now().millisecondsSinceEpoch;
      await _prefs?.setString(StorageKeys.rates, jsonEncode({'rates': merged, 'time': time}));
      state = state.copyWith(rates: merged, rateStatus: RateStatus.live, lastUpdated: time, online: true);
      await refreshAssets(force: true);
      await fetchChart(force: true);
      _evaluateAlerts();
    } catch (_) {
      final cached = _readCachedRates();
      if (cached != null) {
        state = state.copyWith(rates: {...cached.$1, ..._assetAsRates(state.assetPrices)}, lastUpdated: cached.$2, rateStatus: state.online ? RateStatus.cached : RateStatus.offline);
      } else {
        state = state.copyWith(rates: {...fallbackRates, ..._assetAsRates(state.assetPrices)}, rateStatus: state.online ? RateStatus.fallback : RateStatus.offline);
      }
    } finally {
      state = state.copyWith(refreshing: false);
    }
  }

  (Map<String, double>, int)? _readCachedRates() {
    final raw = _prefs?.getString(StorageKeys.rates);
    if (raw == null) return null;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final ratesRaw = j['rates'];
      final time = j['time'];
      if (ratesRaw is! Map || time is! num) return null;
      final rates = <String, double>{...fallbackRates};
      ratesRaw.forEach((k, v) { if (v is num && v.isFinite) rates['$k'] = v.toDouble(); });
      return (rates, time.toInt());
    } catch (_) { return null; }
  }

  Future<void> refreshAssets({bool force = false}) async {
    if (state.settings.dataSaver && !force) return;
    try {
      final prices = <String, double>{};
      final cg = await http.get(Uri.parse('https://api.coingecko.com/api/v3/simple/price?ids=bitcoin,ethereum&vs_currencies=usd')).timeout(const Duration(seconds: 6));
      if (cg.statusCode >= 200 && cg.statusCode < 300) {
        final j = jsonDecode(cg.body) as Map<String, dynamic>;
        final btc = (j['bitcoin'] as Map?)?['usd'];
        final eth = (j['ethereum'] as Map?)?['usd'];
        if (btc is num) prices['BTC'] = btc.toDouble();
        if (eth is num) prices['ETH'] = eth.toDouble();
      }
      for (final metal in ['XAU', 'XAG']) {
        try {
          final r = await http.get(Uri.parse('https://api.gold-api.com/price/$metal')).timeout(const Duration(seconds: 6));
          if (r.statusCode >= 200 && r.statusCode < 300) {
            final j = jsonDecode(r.body) as Map<String, dynamic>;
            final p = j['price'];
            if (p is num) prices[metal] = p.toDouble();
          }
        } catch (_) {}
      }
      if (prices.isEmpty) return;
      final mergedAssets = {...state.assetPrices, ...prices};
      final mergedRates = {...state.rates, ..._assetAsRates(mergedAssets)};
      state = state.copyWith(assetPrices: mergedAssets, rates: mergedRates);
      await _prefs?.setString(StorageKeys.assets, jsonEncode({'prices': mergedAssets, 'time': DateTime.now().millisecondsSinceEpoch}));
    } catch (_) {
      final cached = _prefs?.getString(StorageKeys.assets);
      if (cached == null) return;
      try {
        final j = jsonDecode(cached) as Map<String, dynamic>;
        final p = j['prices'];
        if (p is Map) {
          final prices = <String, double>{};
          p.forEach((k, v) { if (v is num) prices['$k'] = v.toDouble(); });
          if (prices.isNotEmpty) state = state.copyWith(assetPrices: prices, rates: {...state.rates, ..._assetAsRates(prices)});
        }
      } catch (_) {}
    }
  }

  Map<String, double> _assetAsRates(Map<String, double> prices) {
    final out = <String, double>{};
    prices.forEach((code, usd) {
      if (usd > 0) out[code] = 1 / usd; // USD base: 1 USD = (1/usd) CODE
    });
    return out;
  }

  Future<void> fetchChart({bool force = false}) async {
    if (state.settings.dataSaver && !force) {
      final r = crossRate(state.rates, state.from, state.to);
      if (r != null) state = state.copyWith(chartPoints: syntheticHistory(state.from, state.to, r), chartLoading: false, chartEstimated: true);
      return;
    }
    final from = state.from;
    final to = state.to;
    final rate = crossRate(state.rates, from, to);
    if (rate == null) return;
    if (assetCodes.contains(from) || assetCodes.contains(to)) {
      state = state.copyWith(chartPoints: syntheticHistory(from, to, rate), chartLoading: false, chartEstimated: true);
      return;
    }
    state = state.copyWith(chartLoading: true);
    try {
      final end = DateTime.now();
      final start = end.subtract(const Duration(days: 6));
      String iso(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      final path = '/v1/${iso(start)}..${iso(end)}?from=$from&to=$to';
      Map<String, dynamic>? json;
      for (final host in ['https://api.frankfurter.dev', 'https://api.frankfurter.app']) {
        try {
          final res = await http.get(Uri.parse('$host$path')).timeout(const Duration(seconds: 8));
          if (res.statusCode >= 200 && res.statusCode < 300) {
            json = jsonDecode(res.body) as Map<String, dynamic>;
            break;
          }
        } catch (_) {}
      }
      if (json == null || json['rates'] is! Map) throw Exception('no chart');
      final ratesMap = json['rates'] as Map;
      final points = <HistoryPoint>[];
      final entries = ratesMap.entries.toList()..sort((a, b) => '$a'.compareTo('$b'));
      for (final e in entries) {
        final date = '${e.key}';
        final val = (e.value as Map)[to];
        if (val is num) points.add(HistoryPoint(date: date, value: val.toDouble()));
      }
      if (points.isEmpty) throw Exception('empty');
      await _prefs?.setString(StorageKeys.chart(from, to), jsonEncode(points.map((p) => {'date': p.date, 'value': p.value}).toList()));
      state = state.copyWith(chartPoints: points, chartLoading: false, chartEstimated: false);
    } catch (_) {
      final cached = _prefs?.getString(StorageKeys.chart(state.from, state.to));
      if (cached != null) {
        try {
          final list = (jsonDecode(cached) as List).whereType<Map>().map((m) {
            final d = m['date']; final v = m['value'];
            if (d is String && v is num) return HistoryPoint(date: d, value: v.toDouble());
            return null;
          }).whereType<HistoryPoint>().toList();
          if (list.isNotEmpty) {
            state = state.copyWith(chartPoints: list, chartLoading: false, chartEstimated: true);
            return;
          }
        } catch (_) {}
      }
      final r = crossRate(state.rates, state.from, state.to) ?? rate;
      state = state.copyWith(chartPoints: syntheticHistory(state.from, state.to, r), chartLoading: false, chartEstimated: true);
    }
  }

  // --- Auth ---
  void _restoreAuth() {
    final usersRaw = _prefs?.getString(StorageKeys.users);
    final session = _prefs?.getString(StorageKeys.session);
    if (usersRaw != null) {
      try {
        final list = (jsonDecode(usersRaw) as List).map(StoredUser.fromJson).whereType<StoredUser>();
        _auth.users..clear()..addAll(list);
      } catch (_) {}
    }
    _auth.sessionId = session;
    final user = _auth.restoreSession();
    if (user != null) {
      state = state.copyWith(user: user);
      _loadUserData(user.id);
    } else {
      final cached = _readCachedRates();
      if (cached != null) state = state.copyWith(rates: cached.$1, lastUpdated: cached.$2, rateStatus: RateStatus.cached);
    }
  }

  Future<void> _persistAuth() async {
    await _prefs?.setString(StorageKeys.users, jsonEncode(_auth.users.map((u) => u.toJson()).toList()));
    if (_auth.sessionId == null) {
      await _prefs?.remove(StorageKeys.session);
    } else {
      await _prefs?.setString(StorageKeys.session, _auth.sessionId!);
    }
  }

  String? signIn(String email, String pass) {
    final r = _auth.signIn(email, pass);
    if (r.user != null) _enterUser(r.user!, emailFlow: true);
    return r.error;
  }

  String? signUp(String name, String email, String pass) {
    final r = _auth.signUp(name, email, pass);
    if (r.user != null) _enterUser(r.user!, emailFlow: true);
    return r.error;
  }

  void demo() => _enterUser(_auth.signInDemo());

  void guest() {
    final user = guestUser();
    _auth.sessionId = guestId;
    _enterUser(user);
  }

  void _enterUser(AuthUser user, {bool emailFlow = false}) {
    try {
      _loadUserData(user.id);
    } catch (e, st) {
      debugPrint('MONO FX user data load skipped: $e\n$st');
    }
    if (!mounted) return;
    state = state.copyWith(user: user, view: AppView.home, booting: false);
    _persistAuth();
    if (emailFlow && !state.settings.biometricOn && !state.settings.biometricPrompted) {
      unawaited(_prepareBiometricOptIn(user.id));
    }
  }

  // --- Biometric unlock ---
  Future<bool> biometricsAvailable() async {
    try {
      return await _localAuth.isDeviceSupported() && await _localAuth.canCheckBiometrics;
    } catch (_) {
      return false;
    }
  }

  Future<List<BiometricType>> availableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } catch (_) {
      return <BiometricType>[];
    }
  }

  String biometricLabel(List<BiometricType> types) {
    if (types.contains(BiometricType.face)) return 'FACE ID';
    if (types.contains(BiometricType.fingerprint)) return 'FINGERPRINT';
    return 'BIOMETRIC';
  }

  Future<bool> authenticateBiometric() async {
    try {
      return await _localAuth.authenticate(
        localizedReason: 'Unlock MONO FX',
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
    } catch (_) {
      return false;
    }
  }

  Future<void> _prepareBiometricOptIn(String userId) async {
    if (!await biometricsAvailable()) return;
    if (!mounted || state.user?.id != userId) return;
    if (state.settings.biometricOn || state.settings.biometricPrompted) return;
    state = state.copyWith(biometricOptInPending: true);
  }

  void unlockWithBiometric() {
    if (mounted) state = state.copyWith(locked: false, biometricOptInPending: false);
  }

  void enableBiometric() {
    updateSettings(state.settings.copyWith(biometricOn: true, biometricPrompted: true));
    state = state.copyWith(biometricOptInPending: false, locked: false);
    toast('BIOMETRIC UNLOCK ON');
  }

  void declineBiometric() {
    updateSettings(state.settings.copyWith(biometricOn: false, biometricPrompted: true));
    state = state.copyWith(biometricOptInPending: false);
  }

  void disableBiometric() {
    updateSettings(state.settings.copyWith(biometricOn: false, biometricPrompted: true));
    state = state.copyWith(biometricOptInPending: false);
    toast('BIOMETRIC UNLOCK OFF');
  }

  void clearBiometricOptInPending() {
    state = state.copyWith(biometricOptInPending: false);
  }

  void signOut() {
    _auth.signOut();
    _persistAuth();
    state = AppState(booting: false, theme: state.theme, rates: state.rates, rateStatus: state.rateStatus, lastUpdated: state.lastUpdated, online: state.online, assetPrices: state.assetPrices, chartPoints: state.chartPoints);
  }

  // --- User data ---
  void _loadUserData(String userId) {
    final s = _prefs?.getString(StorageKeys.u(userId, 'settings'));
    final h = _prefs?.getString(StorageKeys.u(userId, 'history'));
    final f = _prefs?.getString(StorageKeys.u(userId, 'folders'));
    final a = _prefs?.getString(StorageKeys.u(userId, 'alerts'));
    final fv = _prefs?.getString(StorageKeys.u(userId, 'favs'));
    final p = _prefs?.getString(StorageKeys.u(userId, 'pairs'));
    final b = _prefs?.getString(StorageKeys.u(userId, 'basket'));
    final fee = _prefs?.getDouble(StorageKeys.u(userId, 'fee'));
    var settings = UserSettings.defaults;
    var history = <ConversionEntry>[];
    var folders = <ExpenseFolder>[];
    var alerts = <RateAlert>[];
    var favs = const ['EUR', 'GBP', 'JPY'];
    var pairs = const [WatchPair(id: 'p_usdeur', from: 'USD', to: 'EUR'), WatchPair(id: 'p_gbpngn', from: 'GBP', to: 'NGN')];
    var basket = defaultBasketTargets;
    try { if (s != null) settings = UserSettings.fromJson(jsonDecode(s)); } catch (_) {}
    try { if (h != null) history = (jsonDecode(h) as List).map(ConversionEntry.fromJson).whereType<ConversionEntry>().toList(); } catch (_) {}
    try { if (f != null) folders = (jsonDecode(f) as List).map(ExpenseFolder.fromJson).whereType<ExpenseFolder>().toList(); } catch (_) {}
    try { if (a != null) alerts = (jsonDecode(a) as List).map(RateAlert.fromJson).whereType<RateAlert>().toList(); } catch (_) {}
    try { if (fv != null) { final l = (jsonDecode(fv) as List).whereType<String>().toList(); if (l.isNotEmpty) favs = l; } } catch (_) {}
    try { if (p != null) { final l = (jsonDecode(p) as List).map(WatchPair.fromJson).whereType<WatchPair>().toList(); if (l.isNotEmpty) pairs = l; } } catch (_) {}
    try { if (b != null) { final l = (jsonDecode(b) as List).whereType<String>().toList(); if (l.isNotEmpty) basket = l; } } catch (_) {}
    configureFormatting(
      locale: settings.numberFormat == NumberFormatStyle.comma ? 'en_US' : 'de_DE',
      precision: switch (settings.precision) {
        PrecisionPrefSetting.auto => PrecisionPref.auto,
        PrecisionPrefSetting.d2 => PrecisionPref.d2,
        PrecisionPrefSetting.d4 => PrecisionPref.d4,
        PrecisionPrefSetting.d6 => PrecisionPref.d6,
      },
    );
    final shouldLock = settings.biometricOn || (settings.passcodeOn && settings.passcodeHash != null);
    state = state.copyWith(settings: settings, history: history, folders: folders, alerts: alerts, favs: favs, pairs: pairs, basketTargets: basket, feePct: fee ?? 0, amountsRevealed: false, locked: shouldLock, biometricOptInPending: false);
  }

  void _saveUserKey(String key, Object value) {
    final uid = state.user?.id;
    if (uid == null) return;
    final k = StorageKeys.u(uid, key);
    if (value is String) _prefs?.setString(k, value);
    if (value is double) _prefs?.setDouble(k, value);
    if (value is bool) _prefs?.setBool(k, value);
  }

  void updateSettings(UserSettings settings) {
    state = state.copyWith(settings: settings);
    configureFormatting(
      locale: settings.numberFormat == NumberFormatStyle.comma ? 'en_US' : 'de_DE',
      precision: switch (settings.precision) {
        PrecisionPrefSetting.auto => PrecisionPref.auto,
        PrecisionPrefSetting.d2 => PrecisionPref.d2,
        PrecisionPrefSetting.d4 => PrecisionPref.d4,
        PrecisionPrefSetting.d6 => PrecisionPref.d6,
      },
    );
    _saveUserKey('settings', jsonEncode(settings.toJson()));
  }

  void lock() {
    if (state.settings.passcodeOn && state.settings.passcodeHash != null) {
      state = state.copyWith(locked: true);
    }
  }

  bool unlock(String pin) {
    final hash = state.settings.passcodeHash;
    if (hash == null) { state = state.copyWith(locked: false); return true; }
    if (hashPassword(pin) == hash) {
      state = state.copyWith(locked: false);
      return true;
    }
    return false;
  }

  void setPasscode(String pin) {
    if (!RegExp(r'^\d{4}$').hasMatch(pin)) { toast('PIN MUST BE 4 DIGITS'); return; }
    updateSettings(state.settings.copyWith(passcodeOn: true, passcodeHash: hashPassword(pin)));
    state = state.copyWith(locked: false);
    toast('PASSCODE SET');
  }

  void disablePasscode() {
    updateSettings(state.settings.copyWith(passcodeOn: false, clearPasscodeHash: true));
    state = state.copyWith(locked: false);
    toast('PASSCODE DISABLED');
  }

  // --- Favorites / pairs / basket ---
  void toggleFav(String code) {
    final favs = [...state.favs];
    if (favs.contains(code)) { favs.remove(code); } else { favs.add(code); }
    state = state.copyWith(favs: favs);
    _saveUserKey('favs', jsonEncode(favs));
  }

  void addPair(String from, String to) {
    if (state.pairs.any((p) => p.from == from && p.to == to)) return;
    final pairs = [WatchPair(id: 'p_${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}', from: from, to: to), ...state.pairs];
    state = state.copyWith(pairs: pairs);
    _saveUserKey('pairs', jsonEncode(pairs.map((p) => p.toJson()).toList()));
  }

  void removePair(String id) {
    final pairs = state.pairs.where((p) => p.id != id).toList();
    state = state.copyWith(pairs: pairs);
    _saveUserKey('pairs', jsonEncode(pairs.map((p) => p.toJson()).toList()));
  }

  void toggleBasketTarget(String code) {
    final targets = [...state.basketTargets];
    if (targets.contains(code)) {
      if (targets.length <= 1) return;
      targets.remove(code);
    } else {
      if (targets.length >= 10) { toast('MAX 10 BASKET TARGETS'); return; }
      targets.add(code);
    }
    state = state.copyWith(basketTargets: targets);
    _saveUserKey('basket', jsonEncode(targets));
  }

  // --- Conversion actions ---
  void pressKey(String key) {
    _touched = true;
    var raw = state.raw;
    if (key == 'C') {
      raw = '';
    } else if (key == '⌫') {
      raw = raw.isNotEmpty ? raw.substring(0, raw.length - 1) : '';
    } else if (key == '=') {
      final v = evalExpression(raw);
      if (v != null) raw = v.toStringAsFixed(8).replaceFirst(RegExp(r'\.?0+$'), '');
    } else if (key == '.') {
      final seg = raw.split(RegExp(r'[+−×÷]')).last;
      if (!seg.contains('.')) raw = raw.isEmpty ? '0.' : '$raw.';
    } else if (exprOps.contains(key)) {
      if (raw.isEmpty) return;
      if (exprOps.contains(raw[raw.length - 1])) {
        raw = raw.substring(0, raw.length - 1) + key;
      } else {
        raw = '$raw$key';
      }
    } else if (key == '%') {
      final m = RegExp(r'(.*[+−×÷])?(\d*\.?\d+)$').firstMatch(raw);
      if (m != null) {
        final prefix = m.group(1) ?? '';
        final numStr = m.group(2)!;
        final n = double.tryParse(numStr);
        if (n != null) {
          final pct = (n / 100).toStringAsFixed(8).replaceFirst(RegExp(r'\.?0+$'), '');
          raw = '$prefix$pct';
        }
      }
    } else if (RegExp(r'^\d$').hasMatch(key)) {
      final seg = raw.split(RegExp(r'[+−×÷]')).last;
      final parts = seg.split('.');
      final intPart = parts[0];
      final fracPart = parts.length > 1 ? parts[1] : '';
      if (intPart.length >= 12 && !seg.contains('.')) return;
      if (fracPart.length >= 8) return;
      raw = raw == '0' ? key : '$raw$key';
    }
    state = state.copyWith(raw: raw);
    _scheduleLog();
  }

  void swapCurrencies() {
    state = state.copyWith(from: state.to, to: state.from);
    fetchChart();
  }

  void _scheduleLog() {
    _logTimer?.cancel();
    _logTimer = Timer(const Duration(milliseconds: 1500), _commitLog);
  }

  void _commitLog() {
    if (!_touched) return;
    final rate = state.rate;
    if (rate == null || state.amount <= 0) return;
    final entry = ConversionEntry(
      id: 'e_${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}',
      ts: DateTime.now().millisecondsSinceEpoch,
      raw: state.raw,
      from: state.from,
      to: state.to,
      rate: rate,
      result: state.result,
      feePct: state.feePct > 0 ? state.feePct : null,
    );
    final last = state.history.isNotEmpty ? state.history.first : null;
    if (last != null && last.raw == entry.raw && last.from == entry.from && last.to == entry.to) return;
    final next = [entry, ...state.history].take(100).toList();
    state = state.copyWith(history: next);
    _saveUserKey('history', jsonEncode(next.map((e) => e.toJson()).toList()));
    if (state.settings.speakResults) {
      TtsService.instance.speak('${formatValue(amountOf(state.raw), state.from)} ${state.from} equals ${formatValue(state.result, state.to)} ${state.to}');
    }
  }

  Future<void> speakText(String text) => TtsService.instance.speak(text);

  void restoreHistoryEntry(ConversionEntry e) {
    state = state.copyWith(from: e.from, to: e.to, raw: e.raw, view: AppView.home);
    fetchChart();
    toast('RESTORED ${e.from} → ${e.to}');
  }

  void deleteHistoryEntry(String id) {
    final next = state.history.where((e) => e.id != id).toList();
    state = state.copyWith(history: next);
    _saveUserKey('history', jsonEncode(next.map((e) => e.toJson()).toList()));
  }

  void clearHistory() {
    state = state.copyWith(history: const []);
    _saveUserKey('history', jsonEncode([]));
  }

  Future<void> copyReceipt(ConversionEntry e) async {
    await Clipboard.setData(ClipboardData(text: receiptText(e, state.user)));
    toast('RECEIPT COPIED');
  }

  Future<void> shareReceipt(ConversionEntry e) async {
    final text = receiptText(e, state.user);
    await SharePlus.instance.share(ShareParams(text: text, subject: 'MONO FX Receipt ${entryRef(e)}'));
  }

  Future<void> exportReceiptPdf(ConversionEntry e) async {
    final text = receiptText(e, state.user);
    final doc = pw.Document();
    final font = pw.Font.courier();
    final bold = pw.Font.courierBold();
    doc.addPage(pw.Page(
      margin: const pw.EdgeInsets.all(32),
      build: (_) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Text('MONO FX RECEIPT ${entryRef(e)}', style: pw.TextStyle(font: bold, fontSize: 14)),
        pw.SizedBox(height: 12),
        pw.Container(height: 1, color: PdfColors.black),
        pw.SizedBox(height: 12),
        pw.Text(text, style: pw.TextStyle(font: font, fontSize: 10, lineSpacing: 2)),
      ]),
    ));
    final bytes = await doc.save();
    await Printing.sharePdf(bytes: bytes, filename: 'monofx-receipt-${entryRef(e)}.pdf');
  }

  Future<void> exportHistoryCsv() async {
    if (state.history.isEmpty) { toast('NO HISTORY TO EXPORT'); return; }
    final csv = buildCsv(state.history);
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/monofx-history-${DateTime.now().millisecondsSinceEpoch}.csv');
      await file.writeAsString(csv);
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], subject: 'MONO FX History CSV', text: 'MONO FX history export'));
    } catch (_) {
      await SharePlus.instance.share(ShareParams(text: csv, subject: 'MONO FX History CSV'));
    }
  }

  Future<void> exportDataJson() async {
    final uid = state.user?.id;
    if (uid == null) return;
    final data = {
      'app': 'monofx',
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'user': state.user?.toJson(),
      'settings': state.settings.toJson(),
      'history': state.history.map((e) => e.toJson()).toList(),
      'folders': state.folders.map((f) => f.toJson()).toList(),
      'alerts': state.alerts.map((a) => a.toJson()).toList(),
      'favs': state.favs,
      'pairs': state.pairs.map((p) => p.toJson()).toList(),
      'basket': state.basketTargets,
      'feePct': state.feePct,
    };
    final text = const JsonEncoder.withIndent('  ').convert(data);
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/monofx-export-${DateTime.now().millisecondsSinceEpoch}.json');
      await file.writeAsString(text);
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], subject: 'MONO FX Data Export', text: 'MONO FX data export'));
    } catch (_) {
      await SharePlus.instance.share(ShareParams(text: text, subject: 'MONO FX Data Export'));
    }
  }

  Future<void> importDataJson(String raw) async {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) { toast('IMPORT FAILED'); return; }
      final j = Map<String, dynamic>.from(decoded);
      final version = j['version'];
      if (version != null && version is! num) { toast('IMPORT FAILED'); return; }
      if (j['settings'] is Map) updateSettings(UserSettings.fromJson(j['settings']));
      if (j['history'] is List) {
        final history = (j['history'] as List).map(ConversionEntry.fromJson).whereType<ConversionEntry>().take(100).toList();
        state = state.copyWith(history: history);
        _saveUserKey('history', jsonEncode(history.map((e) => e.toJson()).toList()));
      }
      if (j['folders'] is List) {
        final folders = (j['folders'] as List).map(ExpenseFolder.fromJson).whereType<ExpenseFolder>().take(50).toList();
        state = state.copyWith(folders: folders);
        _saveUserKey('folders', jsonEncode(folders.map((e) => e.toJson()).toList()));
      }
      if (j['alerts'] is List) {
        final alerts = (j['alerts'] as List).map(RateAlert.fromJson).whereType<RateAlert>().take(20).toList();
        state = state.copyWith(alerts: alerts);
        _saveUserKey('alerts', jsonEncode(alerts.map((e) => e.toJson()).toList()));
      }
      if (j['favs'] is List) {
        final favs = (j['favs'] as List).whereType<String>().where((c) => c.trim().isNotEmpty).map((c) => c.toUpperCase()).toSet().toList();
        if (favs.isNotEmpty) { state = state.copyWith(favs: favs); _saveUserKey('favs', jsonEncode(favs)); }
      }
      if (j['pairs'] is List) {
        final pairs = (j['pairs'] as List).map(WatchPair.fromJson).whereType<WatchPair>().take(20).toList();
        if (pairs.isNotEmpty) { state = state.copyWith(pairs: pairs); _saveUserKey('pairs', jsonEncode(pairs.map((p) => p.toJson()).toList())); }
      }
      if (j['basket'] is List) {
        final basket = (j['basket'] as List).whereType<String>().where((c) => c.trim().isNotEmpty).map((c) => c.toUpperCase()).toSet().take(10).toList();
        if (basket.isNotEmpty) { state = state.copyWith(basketTargets: basket); _saveUserKey('basket', jsonEncode(basket)); }
      }
      if (j['feePct'] is num) setFeePct(j['feePct'].toDouble());
      toast('DATA IMPORTED');
    } catch (_) {
      toast('IMPORT FAILED');
    }
  }

  // --- Folders ---
  void addFolder(String name, String currency, double budget) {
    final f = ExpenseFolder(id: 'f_${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}', name: name.trim(), currency: currency, budget: budget, entryIds: const [], createdAt: DateTime.now().millisecondsSinceEpoch);
    final folders = [f, ...state.folders];
    state = state.copyWith(folders: folders);
    _saveUserKey('folders', jsonEncode(folders.map((e) => e.toJson()).toList()));
  }

  void updateFolder(ExpenseFolder folder) {
    final folders = state.folders.map((f) => f.id == folder.id ? folder : f).toList();
    state = state.copyWith(folders: folders);
    _saveUserKey('folders', jsonEncode(folders.map((e) => e.toJson()).toList()));
  }

  void deleteFolder(String id) {
    final folders = state.folders.where((f) => f.id != id).toList();
    state = state.copyWith(folders: folders);
    _saveUserKey('folders', jsonEncode(folders.map((e) => e.toJson()).toList()));
  }

  void assignEntryToFolder(String folderId, String entryId) {
    final folders = state.folders.map((f) {
      if (f.id != folderId) {
        if (f.entryIds.contains(entryId)) return f.copyWith(entryIds: f.entryIds.where((id) => id != entryId).toList());
        return f;
      }
      if (f.entryIds.contains(entryId)) return f;
      return f.copyWith(entryIds: [...f.entryIds, entryId]);
    }).toList();
    state = state.copyWith(folders: folders);
    _saveUserKey('folders', jsonEncode(folders.map((e) => e.toJson()).toList()));
  }

  double folderSpent(ExpenseFolder folder) {
    var total = 0.0;
    for (final id in folder.entryIds) {
      final e = state.history.where((h) => h.id == id).cast<ConversionEntry?>().firstWhere((_) => true, orElse: () => null);
      if (e == null) continue;
      final r = crossRate(state.rates, e.from, folder.currency);
      if (r != null) total += e.amount * r;
    }
    return total;
  }

  // --- Alerts ---
  void addAlert(String from, String to, double target, AlertDirection dir) {
    if (state.alerts.length >= 20) { toast('MAX 20 ALERTS'); return; }
    final a = RateAlert(id: 'a_${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}', from: from, to: to, target: target, dir: dir, ts: DateTime.now().millisecondsSinceEpoch, done: false);
    state = state.copyWith(alerts: [a, ...state.alerts]);
    _saveUserKey('alerts', jsonEncode(state.alerts.map((e) => e.toJson()).toList()));
    toast('ALERT SET');
  }

  void removeAlert(String id) {
    final alerts = state.alerts.where((a) => a.id != id).toList();
    state = state.copyWith(alerts: alerts);
    _saveUserKey('alerts', jsonEncode(alerts.map((e) => e.toJson()).toList()));
  }

  void rearmAlert(String id) {
    final alerts = state.alerts.map((a) => a.id == id ? a.copyWith(done: false) : a).toList();
    state = state.copyWith(alerts: alerts);
    _saveUserKey('alerts', jsonEncode(alerts.map((e) => e.toJson()).toList()));
    toast('ALERT REARMED');
  }

  void updateAlert(String id, {String? from, String? to, double? target, AlertDirection? dir}) {
    final alerts = state.alerts.map((a) => a.id == id ? a.copyWith(from: from, to: to, target: target, dir: dir, done: false, ts: DateTime.now().millisecondsSinceEpoch) : a).toList();
    state = state.copyWith(alerts: alerts);
    _saveUserKey('alerts', jsonEncode(alerts.map((e) => e.toJson()).toList()));
    toast('ALERT UPDATED');
  }

  void _evaluateAlerts() {
    var changed = false;
    final alerts = state.alerts.map((a) {
      if (a.done) return a;
      final r = crossRate(state.rates, a.from, a.to);
      if (r == null) return a;
      final hit = a.dir == AlertDirection.above ? r >= a.target : r <= a.target;
      if (hit) {
        changed = true;
        final msg = 'ALERT HIT: ${a.from}/${a.to} ${a.dir.name.toUpperCase()} ${formatRate(a.target)}';
        toast(msg);
        NotificationService.instance.showAlert(title: 'MONO FX Alert', body: msg);
        return a.copyWith(done: true);
      }
      return a;
    }).toList();
    if (changed) {
      state = state.copyWith(alerts: alerts);
      _saveUserKey('alerts', jsonEncode(alerts.map((e) => e.toJson()).toList()));
    }
  }

  String? updateAccount({String? name, String? email}) {
    final uid = state.user?.id;
    if (uid == null || uid == guestId) return 'GUEST ACCOUNT CANNOT BE EDITED';
    final err = _auth.updateAccount(uid, name: name, email: email);
    if (err != null) return err;
    final user = _auth.restoreSession();
    if (user != null) state = state.copyWith(user: user);
    _persistAuth();
    toast('ACCOUNT UPDATED');
    return null;
  }

  void deleteAccount() {
    final uid = state.user?.id;
    if (uid == null) return;
    _auth.removeAccount(uid);
    _persistAuth();
    state = AppState(theme: state.theme, rates: state.rates, rateStatus: state.rateStatus, lastUpdated: state.lastUpdated, online: state.online);
    toast('ACCOUNT DELETED');
  }

  void resetLocalData() {
    final uid = state.user?.id;
    if (uid != null) {
      for (final k in userDataSuffixes) {
        _prefs?.remove(StorageKeys.u(uid, k));
      }
    }
    _auth.reset();
    _prefs?.remove(StorageKeys.users);
    _prefs?.remove(StorageKeys.session);
    state = AppState(theme: state.theme);
    refreshRates();
    toast('LOCAL DATA RESET');
  }

  @override
  void dispose() {
    _connSub?.cancel();
    _linkSub?.cancel();
    _logTimer?.cancel();
    _revealTimer?.cancel();
    super.dispose();
  }
}
