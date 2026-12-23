import 'dart:math' as math;

import 'package:costeira/app/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final sheetWidth = math.max(0.0, constraints.maxWidth - 40);
            final logoHeight = math.min(220.0, constraints.maxHeight * 0.42);
            final sheetMinHeight = math.min(280.0, constraints.maxHeight);

            return Stack(
              children: [
                const Positioned.fill(
                  child: ColoredBox(color: Color(0xFF3A1D0A)),
                ),
                // Foto ajustada à largura e subida: cabeça fica acima do logo.
                Positioned(
                  top: -(constraints.maxHeight * 0.08),
                  left: 0,
                  right: 0,
                  child: Image.asset(
                    'images/capa.jpg',
                    width: double.infinity,
                    fit: BoxFit.fitWidth,
                    alignment: Alignment.topCenter,
                  ),
                ),
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x33000000), Color(0x99000000)],
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: CustomMultiChildLayout(
                    delegate: _WelcomeChromeDelegate(
                      sheetWidth: sheetWidth,
                      logoHeight: logoHeight,
                    ),
                    children: [
                      LayoutId(
                        id: _WelcomeSlot.logo,
                        child: SizedBox(
                          height: logoHeight + 12,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Image.asset(
                                  'images/logopelocanva.png',
                                  height: logoHeight,
                                ),
                                const SizedBox(height: 12),
                              ],
                            ),
                          ),
                        ),
                      ),
                      LayoutId(
                        id: _WelcomeSlot.sheet,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minWidth: sheetWidth,
                            maxWidth: sheetWidth,
                            minHeight: sheetMinHeight,
                            maxHeight: constraints.maxHeight,
                          ),
                          child: DecoratedBox(
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(16),
                                topRight: Radius.circular(16),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: ListView(
                              shrinkWrap: true,
                              padding: const EdgeInsets.symmetric(
                                vertical: 32,
                                horizontal: 16,
                              ),
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 2,
                                  ),
                                  decoration: ShapeDecoration(
                                    color: const Color(0x1900823A),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                  child: const Text(
                                    'Desenvolvimento Pecuário',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Color(0xFF00823A),
                                      fontSize: 12,
                                      fontFamily: 'Montserrat',
                                      fontWeight: FontWeight.w500,
                                      height: 1.50,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                GestureDetector(
                                  onTap: () {
                                    Modular.to.pushNamed(
                                      AppRoutes.registerCompany,
                                    );
                                  },
                                  child: Container(
                                    width: double.infinity,
                                    height: 48,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 12,
                                    ),
                                    decoration: ShapeDecoration(
                                      color: const Color(0xFF00823A),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: const Center(
                                      child: Text(
                                        'Cadastrar',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontFamily: 'Montserrat',
                                          fontWeight: FontWeight.w600,
                                          height: 1.50,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                GestureDetector(
                                  onTap: () {
                                    Modular.to.pushNamed(AppRoutes.login);
                                  },
                                  child: Container(
                                    width: double.infinity,
                                    height: 48,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 13,
                                    ),
                                    decoration: ShapeDecoration(
                                      shape: RoundedRectangleBorder(
                                        side: const BorderSide(
                                          width: 1,
                                          color: Color(0xFF00823A),
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: const Center(
                                      child: Text(
                                        'Entrar',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Color(0xFF00823A),
                                          fontSize: 12,
                                          fontFamily: 'Montserrat',
                                          fontWeight: FontWeight.w600,
                                          height: 1.50,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 25),
                                const Text(
                                  'Termos de Uso e Políticas de Privacidade',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Color(0xFF8C8C8C),
                                    fontSize: 12,
                                    fontFamily: 'Montserrat',
                                    fontWeight: FontWeight.w400,
                                    height: 1.50,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

enum _WelcomeSlot { logo, sheet }

class _WelcomeChromeDelegate extends MultiChildLayoutDelegate {
  _WelcomeChromeDelegate({required this.sheetWidth, required this.logoHeight});

  final double sheetWidth;
  final double logoHeight;

  static const _gap = 8.0;
  static const _overlapTolerance = 16.0;

  @override
  void performLayout(Size size) {
    final sheetSize = layoutChild(
      _WelcomeSlot.sheet,
      BoxConstraints(
        minWidth: sheetWidth,
        maxWidth: sheetWidth,
        maxHeight: size.height,
      ),
    );
    positionChild(
      _WelcomeSlot.sheet,
      Offset(
        (size.width - sheetSize.width) / 2,
        size.height - sheetSize.height,
      ),
    );

    final sheetTop = size.height - sheetSize.height;
    // Mesma geometria do Center antigo: coluna logo + 12.
    final centeredImageBottom =
        (size.height - (logoHeight + 12)) / 2 + logoHeight;
    final overlap = centeredImageBottom - sheetTop;
    final liftLogo = overlap > _overlapTolerance;
    final logoMaxHeight = liftLogo
        ? math.max(0.0, sheetTop - _gap)
        : size.height;

    final logoSize = layoutChild(
      _WelcomeSlot.logo,
      BoxConstraints(maxWidth: size.width, maxHeight: logoMaxHeight),
    );

    final logoTop = liftLogo
        ? math.max(0.0, (sheetTop - _gap - logoSize.height) / 2)
        : (size.height - logoSize.height) / 2;
    positionChild(
      _WelcomeSlot.logo,
      Offset((size.width - logoSize.width) / 2, logoTop),
    );
  }

  @override
  bool shouldRelayout(covariant _WelcomeChromeDelegate oldDelegate) {
    return oldDelegate.sheetWidth != sheetWidth ||
        oldDelegate.logoHeight != logoHeight;
  }
}

typedef Teladeinicio = WelcomePage;
