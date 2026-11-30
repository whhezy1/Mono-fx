class StorageKeys {
  static const users = 'monofx:users';
  static const session = 'monofx:session';
  static const theme = 'monofx:theme';
  static const padOpen = 'monofx:padopen';
  static const rates = 'monofx:rates:v1';
  static const assets = 'monofx:assets:v1';

  static String hist(String from, String to, String isoDay) => 'monofx:hist:$from:$to:$isoDay';
  static String chart(String from, String to) => 'monofx:chart:$from:$to';
  static String u(String userId, String key) => 'monofx:u:$userId:$key';
}

const userDataSuffixes = [
  'prefs', 'favs', 'pairs', 'history', 'basket',
  'alertprefs', 'alerts', 'folders', 'fee', 'settings',
];
