import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:biblia_app/features/auth/services/auth_service.dart';

void main() {
  late Directory tempDirectory;
  late Box box;
  late AuthService authService;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('biblia_auth_test_');
    Hive.init(tempDirectory.path);
    box = await Hive.openBox('auth_test');
    authService = AuthService(box);
  });

  tearDown(() async {
    await box.close();
    await tempDirectory.delete(recursive: true);
  });

  test('cadastro cria perfil e inicia sessão', () async {
    final error = await authService.register(
      name: 'Gustavo Silva',
      email: 'GUSTAVO@EXAMPLE.COM ',
      password: 'senha123',
      photoBytes: Uint8List.fromList([1, 2, 3]),
    );

    expect(error, isNull);
    expect(authService.currentUser?.name, 'Gustavo Silva');
    expect(authService.currentUser?.email, 'gustavo@example.com');
    expect(authService.currentUser?.photoBytes, [1, 2, 3]);
  });

  test('login recusa senha incorreta e aceita a senha cadastrada', () async {
    await authService.register(
      name: 'Gustavo',
      email: 'gustavo@example.com',
      password: 'senha123',
    );
    await authService.logout();

    expect(
      await authService.login(
        email: 'gustavo@example.com',
        password: 'errada',
      ),
      isNotNull,
    );
    expect(authService.currentUser, isNull);

    expect(
      await authService.login(
        email: 'gustavo@example.com',
        password: 'senha123',
      ),
      isNull,
    );
    expect(authService.currentUser?.name, 'Gustavo');
  });

  test('perfil permite atualizar nome e foto', () async {
    await authService.register(
      name: 'Gustavo',
      email: 'gustavo@example.com',
      password: 'senha123',
    );

    await authService.updateProfile(
      name: 'Gustavo Silva',
      photoBytes: Uint8List.fromList([4, 5, 6]),
    );

    expect(authService.currentUser?.name, 'Gustavo Silva');
    expect(authService.currentUser?.photoBytes, [4, 5, 6]);
  });
}
