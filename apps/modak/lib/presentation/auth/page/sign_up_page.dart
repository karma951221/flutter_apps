import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../common/failure_message.dart';
import '../../common/widget/bottom_action.dart';
import '../cubit/auth_form_cubit.dart';
import '../cubit/auth_form_state.dart';
import '../widget/age_confirm_tile.dart';

/// 가입(/sign-up) — 이메일 · 비밀번호 · 닉네임 · "만 14세 이상이에요"(체크 없으면 버튼 잠김).
/// 성공하면 [onSignedUp] 을 한 번 부른다.
class SignUpPage extends StatelessWidget {
  const SignUpPage({
    required this.onSignedUp,
    required this.onOpenSignIn,
    super.key,
  });

  final VoidCallback onSignedUp;

  /// "이미 계정이 있으면 로그인".
  final VoidCallback onOpenSignIn;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<AuthFormCubit>(),
    child: _SignUpView(onSignedUp: onSignedUp, onOpenSignIn: onOpenSignIn),
  );
}

class _SignUpView extends StatefulWidget {
  const _SignUpView({required this.onSignedUp, required this.onOpenSignIn});

  final VoidCallback onSignedUp;
  final VoidCallback onOpenSignIn;

  @override
  State<_SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<_SignUpView> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _nickname = TextEditingController();
  bool _ageConfirmed = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _nickname.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthFormCubit>().signUp(
      email: _email.text,
      password: _password.text,
      nickname: _nickname.text,
      ageConfirmed: _ageConfirmed,
    );
  }

  static bool _isNicknameTaken(Failure failure) =>
      failure.failureCode == FailureCode.nicknameTaken;

  void _onState(BuildContext context, AuthFormState state) {
    switch (state) {
      case AuthFormSucceeded():
        widget.onSignedUp();
      // 닉네임 중복은 닉네임 칸 아래에 보인다.
      case AuthFormFailed(:final failure) when !_isNicknameTaken(failure):
        showFailureSnackBar(context, failure);
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthFormCubit, AuthFormState>(
      listener: _onState,
      builder: (context, state) {
        final busy = state is AuthFormSubmitting || state is AuthFormSucceeded;
        final nicknameError = switch (state) {
          AuthFormFailed(:final failure) when _isNicknameTaken(failure) =>
            failureMessage(context, failure),
          _ => null,
        };
        return Scaffold(
          appBar: AppBar(title: const Text('가입')),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      children: [
                        TextFormField(
                          key: const Key('sign-up-email'),
                          controller: _email,
                          enabled: !busy,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(labelText: '이메일'),
                          validator: (value) =>
                              Validators.email(value)?.localized(context),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          key: const Key('sign-up-password'),
                          controller: _password,
                          enabled: !busy,
                          obscureText: true,
                          autofillHints: const [AutofillHints.newPassword],
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(labelText: '비밀번호'),
                          validator: (value) =>
                              Validators.password(value)?.localized(context),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          key: const Key('sign-up-nickname'),
                          controller: _nickname,
                          enabled: !busy,
                          autofillHints: const [AutofillHints.nickname],
                          textInputAction: TextInputAction.done,
                          onChanged: (_) =>
                              context.read<AuthFormCubit>().clearFailure(),
                          decoration: InputDecoration(
                            labelText: '닉네임',
                            errorText: nicknameError,
                          ),
                          validator: (value) =>
                              Validators.nickname(value)?.localized(context),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        AgeConfirmTile(
                          value: _ageConfirmed,
                          onChanged: busy
                              ? null
                              : (v) => setState(() => _ageConfirmed = v),
                        ),
                        Center(
                          child: AppButton.text(
                            key: const Key('sign-up-open-sign-in'),
                            label: '이미 계정이 있으면 로그인',
                            onPressed: busy ? null : widget.onOpenSignIn,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                BottomAction(
                  child: AppButton.primary(
                    key: const Key('sign-up-submit'),
                    label: '가입하기',
                    isLoading: busy,
                    onPressed: _ageConfirmed ? _submit : null,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
