import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/conectividade_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/connection_badge.dart';
import 'auth_provider.dart';

const double _recuoCard = 5;
const double _larguraLogo = 280;

final _regexEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Tela de login (KAN-11). O protótipo pedia só o nome do vendedor, mas
/// isso não é implementável: as Security Rules do Firestore exigem
/// `request.auth != null`, então a decisão registrada é e-mail e senha
/// com sessão persistida (o vendedor entra uma vez só). O visual do
/// protótipo (logo, slogan, badge de conectividade, rodapé com as
/// linhas de atendimento) foi mantido — só o campo de nome virou
/// e-mail + senha.
///
/// Não há cadastro nem recuperação de senha aqui: as contas de Neiva e
/// Manuel já foram criadas manualmente no console do Firebase.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  bool _senhaVisivel = false;

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await ref
        .read(loginControllerProvider.notifier)
        .entrar(_emailController.text.trim(), _senhaController.text);
  }

  String? _validarEmail(String? valor) {
    final email = valor?.trim() ?? '';
    if (email.isEmpty) return 'Digite seu e-mail.';
    if (!_regexEmail.hasMatch(email)) return 'Digite um e-mail válido.';
    return null;
  }

  String? _validarSenha(String? valor) {
    if (valor == null || valor.isEmpty) return 'Digite sua senha.';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final estadoLogin = ref.watch(loginControllerProvider);
    final online = ref.watch(conectividadeProvider).value ?? false;
    final carregando = estadoLogin.isLoading;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Expanded(
                  child: SafeArea(bottom: false, child: _Apresentacao()),
                ),
                _cardFormulario(
                  context,
                  carregando: carregando,
                  erro: estadoLogin.hasError
                      ? _traduzirErroLogin(estadoLogin.error!, online: online)
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardFormulario(
    BuildContext context, {
    required bool carregando,
    required String? erro,
  }) {
    const fundo = AppColors.primary;
    final texto = AppColors.textoContrastante(fundo);
    final tema = Theme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: _recuoCard),
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.xl),
        ),
      ),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned(
            top: 0,
            bottom: 0,
            right: 0,
            child: FractionalTranslation(
              translation: const Offset(0.45, 0),
              child: Image.asset(
                'assets/cesta.png',
                fit: BoxFit.fitHeight,
                opacity: const AlwaysStoppedAnimation(0.15),
                excludeFromSemantics: true,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xl * 2,
              AppSpacing.lg,
              AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
            ),
            child: Theme(
              data: tema.copyWith(
                inputDecorationTheme: tema.inputDecorationTheme.copyWith(
                  floatingLabelBehavior: FloatingLabelBehavior.never,
                  errorStyle: AppTextStyles.badge.copyWith(color: texto),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    borderSide: const BorderSide(
                      color: AppColors.primaryDark,
                      width: 2,
                    ),
                  ),
                ),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _emailController,
                      enabled: !carregando,
                      autocorrect: false,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(labelText: 'E-mail'),
                      validator: _validarEmail,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _senhaController,
                      enabled: !carregando,
                      obscureText: !_senhaVisivel,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _entrar(),
                      decoration: InputDecoration(
                        labelText: 'Senha',
                        suffixIcon: IconButton(
                          icon: Icon(
                            _senhaVisivel
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                          onPressed: carregando
                              ? null
                              : () => setState(
                                  () => _senhaVisivel = !_senhaVisivel,
                                ),
                        ),
                      ),
                      validator: _validarSenha,
                    ),
                    if (erro != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        erro,
                        style: AppTextStyles.cardTitle.copyWith(color: texto),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    Center(
                      child: _BotaoEntrar(
                        carregando: carregando,
                        onPressed: _entrar,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'Linhas de atendimento: Toledo e Regional',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption.copyWith(color: texto),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Apresentacao extends StatelessWidget {
  const _Apresentacao();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          const ConnectionBadge(),
          const Spacer(),
          Image.asset(
            'assets/logo.png',
            width: _larguraLogo,
            semanticLabel: 'Cesta Básica Lopez',
            filterQuality: FilterQuality.high,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Venda porta a porta, direto do seu bolso',
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

class _BotaoEntrar extends StatelessWidget {
  const _BotaoEntrar({required this.carregando, required this.onPressed});

  final bool carregando;
  final VoidCallback onPressed;

  static const double _circulo = AppSpacing.xl + AppSpacing.sm;

  @override
  Widget build(BuildContext context) {
    final cor = AppColors.textoContrastante(AppColors.primary);
    return Semantics(
      button: true,
      enabled: !carregando,
      child: Material(
        color: AppColors.surface,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: carregando ? null : onPressed,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.xs,
              AppSpacing.xs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.lg,
              children: [
                Text(
                  'Entrar',
                  style: AppTextStyles.button.copyWith(
                    color: AppColors.primaryDark,
                  ),
                ),
                Container(
                  width: _circulo,
                  height: _circulo,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: carregando
                      ? SizedBox.square(
                          dimension: AppSpacing.md,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: cor,
                          ),
                        )
                      : Icon(Icons.arrow_forward, color: cor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Traduz erros do login para mensagens em português que fazem sentido
/// pra um vendedor em campo — nunca o código bruto do Firebase.
///
/// user-not-found, wrong-password e invalid-credential viram a mesma
/// mensagem de propósito: não é papel do app revelar se o e-mail existe
/// ou se foi a senha que errou.
///
/// network-request-failed é o caso do RNF06 que não tem contorno: no
/// primeiro login em um aparelho, sem conexão, não há sessão em cache
/// pra usar — diferente de um vendedor já logado antes, que continua
/// autenticado offline normalmente. A mensagem avisa isso, em vez de
/// parecer um erro de credencial.
String _traduzirErroLogin(Object erro, {required bool online}) {
  if (erro is FirebaseAuthException) {
    switch (erro.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'E-mail ou senha incorretos.';
      case 'invalid-email':
        return 'Digite um e-mail válido.';
      case 'too-many-requests':
        return 'Muitas tentativas seguidas. Aguarde um pouco e tente '
            'de novo.';
      case 'network-request-failed':
        return online
            ? 'Não foi possível conectar ao servidor. Tente novamente.'
            : 'Sem conexão com a internet. O primeiro acesso em cada '
                  'aparelho exige internet — depois de entrar uma vez, '
                  'o app funciona offline normalmente.';
    }
  }
  return 'Não foi possível entrar. Tente novamente.';
}
