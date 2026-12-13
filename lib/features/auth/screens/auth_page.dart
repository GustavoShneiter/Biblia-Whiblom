import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/auth_service.dart';

class AuthPage extends StatefulWidget {
  final AppAuthService authService;

  const AuthPage({
    super.key,
    required this.authService,
  });

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _picker = ImagePicker();

  bool _isRegistering = false;
  bool _obscurePassword = true;
  bool _busy = false;
  Uint8List? _photoBytes;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final photo = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        imageQuality: 75,
      );
      if (photo == null) return;
      final bytes = await photo.readAsBytes();
      if (!mounted) return;
      setState(() {
        _photoBytes = bytes;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Não foi possível abrir sua galeria.');
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (_busy) return;

    if (_isRegistering &&
        _passwordController.text != _confirmPasswordController.text) {
      setState(() => _error = 'As senhas não são iguais.');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    final error = _isRegistering
        ? await widget.authService.register(
            name: _nameController.text,
            email: _emailController.text,
            password: _passwordController.text,
            photoBytes: _photoBytes,
          )
        : await widget.authService.login(
            email: _emailController.text,
            password: _passwordController.text,
          );

    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  Future<void> _submitGoogle() async {
    FocusScope.of(context).unfocus();
    if (_busy) return;

    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await widget.authService.signInWithGoogle();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  void _changeMode(bool register) {
    setState(() {
      _isRegistering = register;
      _error = null;
      _passwordController.clear();
      _confirmPasswordController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              cs.primary.withValues(alpha: 0.18),
              cs.surface,
              cs.tertiary.withValues(alpha: 0.1),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Card(
                  color: cs.surface.withValues(alpha: 0.94),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                    side: BorderSide(
                      color: cs.outlineVariant.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
                    child: AutofillGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Icon(Icons.auto_stories_rounded,
                              size: 42, color: cs.primary),
                          const SizedBox(height: 12),
                          Text(
                            'Bíblia',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.6,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _isRegistering
                                ? 'Crie seu perfil para personalizar sua jornada.'
                                : 'Entre para continuar sua jornada.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: cs.outline),
                          ),
                          const SizedBox(height: 22),
                          SegmentedButton<bool>(
                            segments: const [
                              ButtonSegment(
                                value: false,
                                label: Text('Entrar'),
                                icon: Icon(Icons.login_rounded),
                              ),
                              ButtonSegment(
                                value: true,
                                label: Text('Cadastrar'),
                                icon: Icon(Icons.person_add_alt_1_rounded),
                              ),
                            ],
                            selected: {_isRegistering},
                            onSelectionChanged: (value) =>
                                _changeMode(value.first),
                          ),
                          if (_isRegistering) ...[
                            const SizedBox(height: 22),
                            _PhotoPicker(
                              photoBytes: _photoBytes,
                              onTap: _pickPhoto,
                            ),
                            const SizedBox(height: 18),
                            TextField(
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
                              autofillHints: const [AutofillHints.name],
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Seu nome',
                                prefixIcon: Icon(Icons.person_outline_rounded),
                              ),
                            ),
                          ],
                          const SizedBox(height: 14),
                          TextField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'E-mail',
                              prefixIcon: Icon(Icons.mail_outline_rounded),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            autofillHints: _isRegistering
                                ? const [AutofillHints.newPassword]
                                : const [AutofillHints.password],
                            textInputAction: _isRegistering
                                ? TextInputAction.next
                                : TextInputAction.done,
                            onSubmitted: (_) {
                              if (!_isRegistering) _submit();
                            },
                            decoration: InputDecoration(
                              labelText: 'Senha',
                              prefixIcon:
                                  const Icon(Icons.lock_outline_rounded),
                              suffixIcon: IconButton(
                                tooltip: _obscurePassword
                                    ? 'Mostrar senha'
                                    : 'Ocultar senha',
                                onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword),
                                icon: Icon(_obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined),
                              ),
                            ),
                          ),
                          if (_isRegistering) ...[
                            const SizedBox(height: 14),
                            TextField(
                              controller: _confirmPasswordController,
                              obscureText: _obscurePassword,
                              autofillHints: const [AutofillHints.newPassword],
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _submit(),
                              decoration: const InputDecoration(
                                labelText: 'Confirmar senha',
                                prefixIcon: Icon(Icons.lock_outline_rounded),
                              ),
                            ),
                          ],
                          if (_error != null) ...[
                            const SizedBox(height: 14),
                            Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: cs.error,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          FilledButton.icon(
                            onPressed: _busy ? null : _submit,
                            icon: _busy
                                ? const SizedBox.square(
                                    dimension: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Icon(_isRegistering
                                    ? Icons.person_add_alt_1_rounded
                                    : Icons.login_rounded),
                            label: Text(
                              _isRegistering ? 'Criar minha conta' : 'Entrar',
                            ),
                          ),
                          if (widget.authService.supportsGoogleSignIn) ...[
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                    child: Divider(color: cs.outlineVariant)),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12),
                                  child: Text('ou',
                                      style: TextStyle(color: cs.outline)),
                                ),
                                Expanded(
                                    child: Divider(color: cs.outlineVariant)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: _busy ? null : _submitGoogle,
                              icon: const Icon(Icons.g_mobiledata_rounded,
                                  size: 28),
                              label: const Text('Continuar com o Google'),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Text(
                            'Sua conta é sincronizada com segurança. A foto fica neste aparelho por enquanto.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 11, color: cs.outline),
                          ),
                        ],
                      ),
                    ),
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

class _PhotoPicker extends StatelessWidget {
  final Uint8List? photoBytes;
  final VoidCallback onTap;

  const _PhotoPicker({
    required this.photoBytes,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 45,
                  backgroundColor: cs.primaryContainer,
                  backgroundImage:
                      photoBytes == null ? null : MemoryImage(photoBytes!),
                  child: photoBytes == null
                      ? Icon(Icons.person_rounded,
                          size: 44, color: cs.onPrimaryContainer)
                      : null,
                ),
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: cs.primary,
                    child: Icon(Icons.add_a_photo_rounded,
                        size: 17, color: cs.onPrimary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),
          TextButton(
            onPressed: onTap,
            child: Text(photoBytes == null ? 'Adicionar foto' : 'Trocar foto'),
          ),
        ],
      ),
    );
  }
}
