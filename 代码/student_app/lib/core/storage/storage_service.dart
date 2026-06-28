/// 本地存储服务
class StorageService {
  // 使用 Hive + Drift (SQLite)

  // ====== 设置相关 ======
  Future<void> saveSetting(String key, dynamic value) async {
    // Hive 实现
  }

  T? getSetting<T>(String key) => null;

  // ====== 缓存相关 ======
  Future<void> cacheData(String key, dynamic data) async {
    // Hive 缓存，设置过期时间
  }

  Future<dynamic> getCachedData(String key) async => null;

  // ====== 文件路径 ======
  Future<String> getRecordingsPath() async => '';
  Future<String> getDownloadPath() async => '';
  Future<String> getCachePath() async => '';
}
