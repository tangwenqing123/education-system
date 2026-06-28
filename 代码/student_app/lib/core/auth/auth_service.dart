/// 认证服务
class AuthService {
  String? _token;
  String? _userId;
  String? _nickname;

  bool get isLoggedIn => _token != null;
  String? get userId => _userId;
  String? get nickname => _nickname;
  Future<String?> getToken() async => _token;

  /// 微信登录
  Future<bool> loginWithWeChat() async {
    // 调微信 SDK
    return false;
  }

  /// 短信验证码登录
  Future<bool> loginWithSms(String phone, String code) async {
    // POST /api/auth/sms-login
    return false;
  }

  /// 发送验证码
  Future<bool> sendSmsCode(String phone) async {
    // POST /api/auth/send-sms
    return false;
  }

  /// 退出
  Future<void> logout() async {
    _token = null;
    _userId = null;
    _nickname = null;
  }
}
