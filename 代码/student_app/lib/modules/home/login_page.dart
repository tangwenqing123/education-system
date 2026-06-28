import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isLogin = true;
  final _phoneController = TextEditingController(text: '13800138000');
  final _codeController = TextEditingController();
  bool _showCodeInput = false;
  int _countdown = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 60),

              // Logo
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.auto_stories, color: Colors.white, size: 44),
              ),
              const SizedBox(height: 20),
              const Text('智能英语学习', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('AI 让英语学习更简单', style: TextStyle(color: Colors.grey, fontSize: 15)),

              const SizedBox(height: 48),

              // 手机号输入
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Text('+86', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                    const SizedBox(width: 12),
                    Container(width: 1, height: 24, color: Colors.grey[300]),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          hintText: '手机号',
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 验证码
              if (_showCodeInput)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _codeController,
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          decoration: const InputDecoration(
                            hintText: '验证码',
                            border: InputBorder.none,
                            counterText: '',
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _countdown > 0 ? null : _sendCode,
                        child: Text(_countdown > 0 ? '${_countdown}s' : '获取验证码',
                            style: TextStyle(
                              color: _countdown > 0 ? Colors.grey : Colors.blue,
                              fontWeight: FontWeight.w600,
                            )),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 24),

              // 登录按钮
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _handleLogin,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(_showCodeInput ? '登录' : '获取验证码', style: const TextStyle(fontSize: 17)),
                ),
              ),

              const SizedBox(height: 16),

              // 微信登录
              OutlinedButton.icon(
                onPressed: () => context.go('/home'),
                icon: const Icon(Icons.wechat, color: Colors.green),
                label: const Text('微信一键登录', style: TextStyle(color: Colors.black87)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  side: BorderSide(color: Colors.grey[300]!),
                ),
              ),

              const SizedBox(height: 24),

              // 协议
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('登录即表示同意', style: TextStyle(color: Colors.grey[500], fontSize: 13)),
                  TextButton(
                    onPressed: () {},
                    child: const Text('《用户协议》', style: TextStyle(fontSize: 13)),
                  ),
                  Text('和', style: TextStyle(color: Colors.grey[500], fontSize: 13)),
                  TextButton(
                    onPressed: () {},
                    child: const Text('《隐私政策》', style: TextStyle(fontSize: 13)),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // 跳过
              TextButton(
                onPressed: () => context.go('/home'),
                child: Text('跳过登录，先看看 >', style: TextStyle(color: Colors.grey[400], fontSize: 14)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _sendCode() {
    setState(() {
      _showCodeInput = true;
      _countdown = 60;
    });
    // 倒计时
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return false;
      setState(() {
        if (_countdown > 0) _countdown--;
      });
      return _countdown > 0;
    });
  }

  void _handleLogin() {
    if (!_showCodeInput) {
      _sendCode();
      return;
    }
    // 模拟登录成功
    context.go('/home');
  }
}
