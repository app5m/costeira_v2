import 'package:costeira/app/app_route_data.dart';
import 'package:costeira/app/app_routes.dart';
import 'package:costeira/core/api/api_exception.dart';
import 'package:costeira/core/components/app_snack.dart';
import 'package:costeira/core/models/user_coordinates.dart';
import 'package:costeira/core/services/push_token_service.dart';
import 'package:costeira/core/storage/session_storage.dart';
import 'package:costeira/features/auth/auth_bypass.dart';
import 'package:costeira/features/auth/models/user_session.dart';
import 'package:costeira/features/auth/repositories/auth_repository.dart';
import 'package:costeira/theme/colors.dart';
import 'package:costeira/core/components/app_buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:pinput/pinput.dart';

class ValidationCodePage extends StatefulWidget {
  const ValidationCodePage({
    super.key,
    required this.email,
    required this.password,
    required this.lat,
    required this.long,
    required this.tipo,
    this.pendingUser,
  });

  final String email;
  final String password;
  final String lat;
  final String long;
  final int tipo;
  final UserSession? pendingUser;

  @override
  State<ValidationCodePage> createState() => _ValidationCodePageState();
}

class _ValidationCodePageState extends State<ValidationCodePage> {
  final _formKey = GlobalKey<FormState>();
  final _pinController = TextEditingController();
  final _focusNode = FocusNode();
  late final AuthRepository _authRepository;
  late final PushTokenService _pushTokenService;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _authRepository = Modular.get<AuthRepository>();
    _pushTokenService = Modular.get<PushTokenService>();
  }

  @override
  void dispose() {
    _pinController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 56,
      height: 56,
      textStyle: const TextStyle(
        fontSize: 22,
        color: Color(0xFF313131),
        fontWeight: FontWeight.w600,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD9D9D9)),
        color: Colors.white,
      ),
    );
    // Contexto da página fica acima do Scaffold, então viewInsets ainda vale.
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('images/capa.jpg', fit: BoxFit.cover),
          ),
          LayoutBuilder(
            builder: (context, outer) {
              // Paisagem + teclado: viewport curto. Retrato mantém SafeArea.
              final shortKeyboard = keyboardOpen && outer.maxHeight < 400;
              return SafeArea(
                top: false,
                bottom: !shortKeyboard,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // reverse:true ancora no rodapé e corta o PIN no topo.
                    final compact = constraints.maxHeight < 360;
                    final tight = compact && constraints.maxHeight < 200;
                    final reverse = !compact;
                    return SingleChildScrollView(
                      reverse: reverse,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: IntrinsicHeight(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(24),
                                    topRight: Radius.circular(24),
                                  ),
                                ),
                                child: Form(
                                  key: _formKey,
                                  onChanged: () => setState(() {}),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(
                                            height: tight
                                                ? 4
                                                : (compact ? 8 : 32),
                                          ),
                                          IconButton(
                                            onPressed: () => Modular.to.pop(),
                                            icon: const Icon(
                                              Icons.arrow_back_ios,
                                              color: Colors.black,
                                              size: 20,
                                            ),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                            style: tight
                                                ? IconButton.styleFrom(
                                                    tapTargetSize:
                                                        MaterialTapTargetSize
                                                            .shrinkWrap,
                                                    minimumSize: Size.zero,
                                                    padding: EdgeInsets.zero,
                                                    visualDensity:
                                                        VisualDensity.compact,
                                                  )
                                                : null,
                                          ),
                                          SizedBox(
                                            height: tight
                                                ? 4
                                                : (compact ? 8 : 16),
                                          ),
                                          const Text(
                                            'Autenticação',
                                            style: TextStyle(
                                              color: Color(0xFF313131),
                                              fontSize: 24,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          SizedBox(height: tight ? 4 : 8),
                                          Text(
                                            'Digite o código enviado para o seu e-mail\n${widget.email}',
                                            style: const TextStyle(
                                              color: Color(0xFF8691A8),
                                              fontSize: 16,
                                              fontWeight: FontWeight.w500,
                                              height: 1.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        children: [
                                          SizedBox(
                                            height: tight
                                                ? 4
                                                : (compact ? 8 : 32),
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Directionality(
                                                textDirection:
                                                    TextDirection.ltr,
                                                child: Pinput(
                                                  controller: _pinController,
                                                  focusNode: _focusNode,
                                                  length: 4,
                                                  defaultPinTheme:
                                                      defaultPinTheme,
                                                  separatorBuilder: (_) =>
                                                      const SizedBox(width: 8),
                                                  keyboardType:
                                                      TextInputType.number,
                                                  inputFormatters: [
                                                    FilteringTextInputFormatter
                                                        .digitsOnly,
                                                  ],
                                                  validator: (value) {
                                                    if ((value ?? '').length !=
                                                        4) {
                                                      return 'Informe o código completo';
                                                    }
                                                    return null;
                                                  },
                                                  hapticFeedbackType:
                                                      HapticFeedbackType
                                                          .lightImpact,
                                                  focusedPinTheme:
                                                      defaultPinTheme.copyWith(
                                                        decoration: defaultPinTheme
                                                            .decoration!
                                                            .copyWith(
                                                              border: Border.all(
                                                                color: MyColors
                                                                    .colorPrimary,
                                                              ),
                                                            ),
                                                      ),
                                                  submittedPinTheme:
                                                      defaultPinTheme.copyWith(
                                                        decoration: defaultPinTheme
                                                            .decoration!
                                                            .copyWith(
                                                              border: Border.all(
                                                                color:
                                                                    const Color(
                                                                      0xFFD9D9D9,
                                                                    ),
                                                              ),
                                                            ),
                                                      ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 16),
                                          const Text(
                                            'Não recebeu o código?',
                                            style: TextStyle(
                                              color: Color(0xFF8A8A8A),
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          TextButton(
                                            onPressed: _isLoading
                                                ? null
                                                : _resendCode,
                                            child: Text(
                                              'Reenviar código',
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w500,
                                                color: MyColors.colorPrimary,
                                                decoration:
                                                    TextDecoration.underline,
                                                decorationColor:
                                                    MyColors.colorPrimary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          top: 24,
                                          bottom: 32,
                                        ),
                                        child: PrimaryButton(
                                          label: 'Avançar',
                                          isLoading: _isLoading,
                                          onPressed: _canSubmit
                                              ? _submit
                                              : null,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isLoading = true;
    });

    try {
      final result = await _authRepository.login(
        email: widget.email,
        password: widget.password,
        code: _pinController.text.trim(),
        tipo: widget.tipo,
      );

      if (!mounted) {
        return;
      }

      if (result.message.status == '02' &&
          AuthBypass.isPendingApprovalMessage(result.message.message)) {
        Modular.to.navigate(
          AppRoutes.pendingApproval,
          arguments: PendingApprovalRouteData(
            message: result.message.message,
            email: widget.email,
          ),
        );
        return;
      }

      _showMessage(
        result.message.message,
        isError: !result.message.isSuccess &&
            !AuthBypass.shouldBypass(
              result.message.status,
              result.message.message,
            ),
      );

      var user = result.user;
      if (user == null || user.id <= 0) {
        final existing = await SessionStorage.getUserSession();
        if (existing != null && existing.id > 0) {
          user = existing;
        }
      }
      if (user == null || user.id <= 0) {
        final pending =
            widget.pendingUser ??
            await SessionStorage.getPendingUser(email: widget.email);
        if (pending != null && pending.id > 0) {
          user = pending;
        }
      }

      if ((!result.message.isSuccess &&
              !AuthBypass.shouldBypass(
                result.message.status,
                result.message.message,
              )) ||
          user == null ||
          user.id <= 0) {
        if (result.message.isSuccess ||
            AuthBypass.shouldBypass(
              result.message.status,
              result.message.message,
            )) {
          _showMessage(
            'Login não retornou app_users_id. Entre com uma conta aprovada.',
          );
        }
        return;
      }

      await SessionStorage.saveUserSession(user);
      await _saveFcmIfAvailable(user.id);

      if (!mounted) {
        return;
      }

      Modular.to.navigate(AppRoutes.appShell);
    } on ApiException catch (error) {
      _showMessage(error.message);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _resendCode() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await _authRepository.sendTwoFactor(
        email: widget.email,
        password: widget.password,
        coordinates: UserCoordinates(
          latitude: widget.lat,
          longitude: widget.long,
        ),
      );
      _showMessage(response.message, isError: !response.isSuccess);
    } on ApiException catch (error) {
      _showMessage(error.message);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _saveFcmIfAvailable(int userId) async {
    final pushToken = await _pushTokenService.getDeviceToken();
    final platformType = _pushTokenService.platformType;
    if (pushToken == null || pushToken.isEmpty || platformType == 0) {
      return;
    }

    try {
      await _authRepository.saveFcm(
        userId: userId,
        type: platformType,
        registrationId: pushToken,
      );
    } on ApiException {
      // O login não deve falhar por causa do FCM.
    }
  }

  void _showMessage(String message, {bool isError = true}) {
    if (!mounted) {
      return;
    }
    AppSnackBar.show(context: context, message: message, isError: isError);
  }

  bool get _canSubmit => _pinController.text.trim().length == 4;
}

typedef ValidationCode = ValidationCodePage;
