import '../../core/l10n/study_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/figma_scaffold.dart';
import '../../data/auth/firebase_auth_providers.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key, this.resetPassword = false});

  final bool resetPassword;

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false;
  bool _busy = false;
  bool _obscure = true;
  String? _message;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit(FirebaseAuth auth) async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    final email = _email.text.trim();
    try {
      if (widget.resetPassword) {
        await auth.sendPasswordResetEmail(email: email);
        if (mounted) {
          setState(
            () => _message = context.tr(
              "Nếu địa chỉ này có tài khoản, hãy kiểm tra email để đặt lại mật khẩu.",
            ),
          );
        }
      } else if (_register) {
        final credential = await auth.createUserWithEmailAndPassword(
          email: email,
          password: _password.text,
        );
        final displayName = _name.text.trim();
        if (displayName.isNotEmpty) {
          await credential.user?.updateDisplayName(displayName);
          await credential.user?.reload();
        }
      } else {
        await auth.signInWithEmailAndPassword(
          email: email,
          password: _password.text,
        );
      }
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _message = switch (error.code) {
          'network-request-failed' => context.tr(
            "Cần kết nối mạng để đăng nhập, đăng ký hoặc đặt lại mật khẩu.",
          ),
          'weak-password' => context.tr("Mật khẩu chưa đủ mạnh."),
          'email-already-in-use' => context.tr("Email này đã được đăng ký."),
          'invalid-email' => context.tr("Địa chỉ email không hợp lệ."),
          'invalid-credential' || 'wrong-password' || 'user-not-found' =>
            widget.resetPassword
                ? context.tr(
                    "Nếu địa chỉ này có tài khoản, hãy kiểm tra email để đặt lại mật khẩu.",
                  )
                : context.tr("Email hoặc mật khẩu không đúng."),
          'too-many-requests' => context.tr(
            "Có quá nhiều yêu cầu. Hãy thử lại sau.",
          ),
          _ => context.tr("Không hoàn tất được yêu cầu. Hãy thử lại."),
        };
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(firebaseAuthProvider);
    final openLegacy = ref.watch(openLegacyDataProvider);
    final title = widget.resetPassword
        ? context.tr("Đặt lại mật khẩu")
        : _register
        ? context.tr("Tạo tài khoản")
        : context.tr("Đăng nhập");

    return FigmaScaffold(
      appBar: widget.resetPassword ? AppBar(title: Text(title)) : null,
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'StudyMate AI',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 20),
          if (auth == null)
            Text(context.tr("Bản này chưa có cấu hình Firebase."))
          else
            Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  if (_register && !widget.resetPassword) ...[
                    TextFormField(
                      controller: _name,
                      enabled: !_busy,
                      textCapitalization: TextCapitalization.words,
                      autofillHints: const [AutofillHints.name],
                      decoration: InputDecoration(
                        labelText: context.tr("Họ và tên (tùy chọn)"),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextFormField(
                    controller: _email,
                    enabled: !_busy,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: (value) => value?.trim().contains('@') == true
                        ? null
                        : context.tr("Nhập địa chỉ email hợp lệ."),
                  ),
                  if (!widget.resetPassword) ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _password,
                      enabled: !_busy,
                      obscureText: _obscure,
                      autofillHints: [
                        _register
                            ? AutofillHints.newPassword
                            : AutofillHints.password,
                      ],
                      decoration: InputDecoration(
                        labelText: context.tr("Mật khẩu"),
                        suffixIcon: IconButton(
                          tooltip: _obscure
                              ? context.tr("Hiện mật khẩu")
                              : context.tr("Ẩn mật khẩu"),
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                      ),
                      validator: (value) =>
                          (value?.length ?? 0) >= (_register ? 6 : 1)
                          ? null
                          : _register
                          ? context.tr("Mật khẩu cần ít nhất 6 ký tự.")
                          : context.tr("Nhập mật khẩu."),
                    ),
                  ],
                  if (_message != null) ...[
                    const SizedBox(height: 12),
                    Text(_message!),
                  ],
                  const SizedBox(height: 20),
                  FigmaPrimaryButton(
                    label: _busy
                        ? context.tr("Đang xử lý…")
                        : widget.resetPassword
                        ? context.tr("Gửi email đặt lại mật khẩu")
                        : title,
                    onPressed: _busy ? null : () => _submit(auth),
                  ),
                  if (!widget.resetPassword) ...[
                    if (!_register)
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => context.push('/forgot-password'),
                        child: Text(context.tr("Quên mật khẩu?")),
                      ),
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => setState(() {
                              _register = !_register;
                              _message = null;
                            }),
                      child: Text(
                        _register
                            ? context.tr("Đã có tài khoản? Đăng nhập")
                            : context.tr("Chưa có tài khoản? Đăng ký"),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          if (!widget.resetPassword && (auth == null || openLegacy != null))
            TextButton(
              onPressed: _busy ? null : openLegacy ?? () => context.go('/home'),
              child: Text(context.tr("Mở dữ liệu cũ trên thiết bị")),
            ),
        ],
      ),
    );
  }
}
