import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  static const Color navy = Color(0xFF14213D);
  static const Color coral = Color(0xFFEF4444);
  static const Color background = Color(0xFFF5F7FB);
  static const Color muted = Color(0xFF64748B);
  static const Color borderColor = Color(0xFFE2E8F0);

  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isRegistering = false;
  bool _isLoading = false;
  bool _showPassword = false;

  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Traducir los errores de Firebase a mensajes claros.
  String _readableError(FirebaseAuthException error) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'Este correo electrónico ya tiene una cuenta.';

      case 'invalid-email':
        return 'Introduce un correo electrónico válido.';

      case 'weak-password':
        return 'La contraseña es demasiado débil.';

      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Correo o contraseña incorrectos.';

      case 'user-disabled':
        return 'Esta cuenta está deshabilitada.';

      case 'too-many-requests':
        return 'Demasiados intentos. Inténtalo más tarde.';

      case 'network-request-failed':
        return 'No hay conexión. Comprueba tu internet.';

      case 'operation-not-allowed':
        return 'El acceso con correo y contraseña '
            'no está habilitado en Firebase.';

      default:
        return 'No se pudo completar la operación '
            '(${error.code}).';
    }
  }

  // Iniciar sesión o registrar cuenta en Firebase.
  Future<void> _submit() async {
    if (_isLoading) return;

    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text;

      if (_isRegistering) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      }

      // main.dart detecta la sesión automáticamente.
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = _readableError(error);
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Ocurrió un error: $error';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Recuperar contraseña mediante correo electrónico.
  Future<void> _resetPassword() async {
    if (_isLoading) return;

    final email = _emailController.text.trim();

    if (!_isValidEmail(email)) {
      setState(() {
        _errorMessage =
            'Escribe tu correo electrónico válido '
            'para recuperar la contraseña.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            'Si el correo está registrado, '
            'recibirás instrucciones para '
            'restablecer tu contraseña.',
          ),
        ),
      );
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = _readableError(error);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorMessage =
              'No fue posible enviar el correo '
              'de recuperación.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  }

  // Alternar entre inicio de sesión y registro.
  void _toggleMode() {
    if (_isLoading) return;

    setState(() {
      _isRegistering = !_isRegistering;
      _errorMessage = null;
      _showPassword = false;

      _passwordController.clear();
      _confirmPasswordController.clear();
    });

    // El correo se conserva para facilitar el registro.
  }

  // Estilo uniforme para los campos.
  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    String? hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: muted),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: coral, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: coral),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: coral, width: 1.8),
      ),
    );
  }

  // Encabezado moderno con logo de CarsLot.
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 30, 24, 28),
      decoration: const BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: Column(
        children: [
          Container(
            width: 116,
            height: 116,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
            ),
            child: Image.asset('images/logo.png', fit: BoxFit.contain),
          ),

          const SizedBox(height: 15),

          const Text(
            'CarsLot',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.6,
            ),
          ),

          const SizedBox(height: 7),

          const Text(
            'Tu próximo auto comienza aquí.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 14),
          ),
        ],
      ),
    );
  }

  // Mensaje de error con diseño consistente.
  Widget _buildErrorMessage() {
    if (_errorMessage == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1F2),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline_rounded, color: coral, size: 21),

          const SizedBox(width: 9),

          Expanded(
            child: Text(
              _errorMessage!,
              style: const TextStyle(
                color: Color(0xFF991B1B),
                fontSize: 13,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(23, 27, 23, 29),
      child: Form(
        key: _formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isRegistering ? 'Crea tu cuenta' : '¡Bienvenido de nuevo!',
                style: const TextStyle(
                  color: navy,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),

              const SizedBox(height: 9),

              Text(
                _isRegistering
                    ? 'Regístrate para explorar vehículos '
                          'y publicar tus propios anuncios.'
                    : 'Inicia sesión para explorar, '
                          'comprar o vender vehículos.',
                style: const TextStyle(color: muted, fontSize: 14, height: 1.5),
              ),

              const SizedBox(height: 26),

              // Correo electrónico.
              TextFormField(
                controller: _emailController,
                enabled: !_isLoading,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                decoration: _inputDecoration(
                  label: 'Correo electrónico',
                  icon: Icons.mail_outline_rounded,
                  hint: 'ejemplo@correo.com',
                ),
                validator: (value) {
                  final email = value?.trim() ?? '';

                  if (!_isValidEmail(email)) {
                    return 'Introduce un correo válido';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Contraseña.
              TextFormField(
                controller: _passwordController,
                enabled: !_isLoading,
                obscureText: !_showPassword,
                textInputAction: _isRegistering
                    ? TextInputAction.next
                    : TextInputAction.done,
                onFieldSubmitted: (_) {
                  if (!_isRegistering) {
                    _submit();
                  }
                },
                autofillHints: [
                  _isRegistering
                      ? AutofillHints.newPassword
                      : AutofillHints.password,
                ],
                decoration: _inputDecoration(
                  label: 'Contraseña',
                  icon: Icons.lock_outline_rounded,
                  suffixIcon: IconButton(
                    tooltip: _showPassword
                        ? 'Ocultar contraseña'
                        : 'Mostrar contraseña',
                    onPressed: _isLoading
                        ? null
                        : () {
                            setState(() {
                              _showPassword = !_showPassword;
                            });
                          },
                    icon: Icon(
                      _showPassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: muted,
                    ),
                  ),
                ),
                validator: (value) {
                  if ((value ?? '').length < 6) {
                    return 'Usa al menos 6 caracteres';
                  }

                  return null;
                },
              ),

              // Confirmación solo durante el registro.
              if (_isRegistering) ...[
                const SizedBox(height: 16),

                TextFormField(
                  controller: _confirmPasswordController,
                  enabled: !_isLoading,
                  obscureText: !_showPassword,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  autofillHints: const [AutofillHints.newPassword],
                  decoration: _inputDecoration(
                    label: 'Confirmar contraseña',
                    icon: Icons.verified_user_outlined,
                  ),
                  validator: (value) {
                    if (value != _passwordController.text) {
                      return 'Las contraseñas no coinciden';
                    }

                    return null;
                  },
                ),
              ],

              // Recuperación de contraseña.
              if (!_isRegistering) ...[
                const SizedBox(height: 7),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _isLoading ? null : _resetPassword,
                    style: TextButton.styleFrom(foregroundColor: coral),
                    child: const Text(
                      '¿Olvidaste tu contraseña?',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],

              if (_errorMessage != null) ...[
                const SizedBox(height: 15),
                _buildErrorMessage(),
              ],

              const SizedBox(height: 23),

              // Botón principal.
              SizedBox(
                width: double.infinity,
                height: 55,
                child: FilledButton(
                  onPressed: _isLoading ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: coral,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFFFCA5A5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 23,
                          height: 23,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _isRegistering
                                  ? Icons.person_add_alt_1_rounded
                                  : Icons.login_rounded,
                              size: 21,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              _isRegistering
                                  ? 'Crear mi cuenta'
                                  : 'Iniciar sesión',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 20),

              const Divider(color: borderColor),

              const SizedBox(height: 12),

              // Alternar entre login y registro.
              Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      _isRegistering
                          ? '¿Ya tienes una cuenta?'
                          : '¿Todavía no tienes cuenta?',
                      style: const TextStyle(color: muted, fontSize: 13),
                    ),
                    TextButton(
                      onPressed: _isLoading ? null : _toggleMode,
                      style: TextButton.styleFrom(foregroundColor: coral),
                      child: Text(
                        _isRegistering ? 'Iniciar sesión' : 'Regístrate',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 26),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 470),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: borderColor),
                    boxShadow: [
                      BoxShadow(
                        color: navy.withValues(alpha: 0.10),
                        blurRadius: 30,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [_buildHeader(), _buildForm()],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
