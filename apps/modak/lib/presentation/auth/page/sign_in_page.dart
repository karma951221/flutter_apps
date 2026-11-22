import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../common/failure_message.dart';
import '../../common/widget/bottom_action.dart';
import '../cubit/auth_form_cubit.dart';
import '../cubit/auth_form_state.dart';

/// 로그인(/sign-in). 성공하면 [onSignedIn] 을 한 번 부른다 — 어디로 갈지는 라우터가 정한다.
class SignInPage extends StatelessWidget {
  const SignInPage({
    required this.onSignedIn,
    required this.onOpenSignUp,
    super.key,
  });

  final VoidCallback onSignedIn;

  /// "처음이면 가입하기".
  final VoidCallback onOpenSignUp;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<AuthFormCubit>(),
    child: _SignInView(onSignedIn: onSignedIn, onOpenSignUp: onOpenSignUp),
  );
}

class _SignInView extends StatefulWidget {
  const _SignInView({required this.onSignedIn, required this.onOpenSignUp});

  final VoidCallback onSignedIn;
  final VoidCallback onOpenSignUp;

  @override
  State<_SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends State<_SignInView> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthFormCubit>().signIn(
      email: _email.text,
      password: _password.text,
    );
  }

  void _onState(BuildContext context, AuthFormState state) {
    switch (state) {
      case AuthFormSucceeded():
        widget.onSignedIn();
      case AuthFormFailed(:final failure):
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
        return Scaffold(
          appBar: AppBar(title: const Text('로그인')),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      children: [
                        Text(
                          '로그인하면 모닥에 곁에 앉고 이야기를 나눌 수 있어요',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        TextFormField(
                          key: const Key('sign-in-email'),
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
                          key: const Key('sign-in-password'),
                          controller: _password,
                          enabled: !busy,
                          obscureText: true,
                          autofillHints: const [AutofillHints.password],
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _submit(),
                          decoration: const InputDecoration(labelText: '비밀번호'),
                          validator: (value) =>
                              Validators.password(value)?.localized(context),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Center(
                          child: AppButton.text(
                            key: const Key('sign-in-open-sign-up'),
                            label: '처음이면 가입하기',
                            onPressed: busy ? null : widget.onOpenSignUp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                BottomAction(
                  child: AppButton.primary(
                    key: const Key('sign-in-submit'),
                    label: '로그인',
                    isLoading: busy,
                    onPressed: _submit,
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
