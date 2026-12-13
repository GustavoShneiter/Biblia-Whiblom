# Temas — Bíblia Whiblom 1.1.0 (2)

## Escopo e referências

Ilustrada, Jardim e Aventura seguem as três referências ilustradas anexadas. Após a correção do usuário informando que havia mais de cinco temas, os três anexos fotográficos também foram implementados como Clássica, Editorial e Leitura (nomes atribuídos pela implementação).

As regiões de ilustração/fotografia são recortadas individualmente dos PNGs aprovados com Canvas.drawImageRect, preservando a proporção. A interface, os textos, listas e ações são componentes Flutter reais. Nenhuma captura da Home é usada como fundo completo.

## Arquitetura e dados

- Um ThemeData compartilhado e ThemeIdentity por tema, incluindo cores de superfícies, campos, botões, diálogos, folhas e navegação.
- Home com busca funcional, verso do dia, retomada real de leitura, estudos, notas, marcados e Força do dia. Perfil continua acessível pelo avatar.
- Clássica usa fotografia e composição em lista; Editorial usa fotografia com texto sobreposto; Leitura prioriza retomada e biblioteca. Os temas ilustrados usam os desenhos próprios de cada referência.
- Temas antigos migram para Ilustrada. A migração grava apenas themeKey; notas, favoritos, marcadores, estudos e preferências permanecem intactos.
- Seleção persistida em Hive. Todos os seis temas estão disponíveis offline.
- Retomada salva livro/capítulo. Corrigido acesso ao ScrollController já desconectado na saída da leitura.
- Mantido o identificador br.com.whiblom.biblia. versionName 1.1.0; versionCode 2.

## Verificação

Testes de widgets percorrem Home, Bíblia, leitura real de João 3, busca/resultados, notas, favoritos, marcados, estudos, detalhes de estudo, formulário de estudo, adicionar ao estudo, Força do dia, perfil, configurações e autenticação em seis temas, claro e escuro.

São testados favorito, edição de nota, busca, migração sem perda de dados e persistência após reabrir a caixa de configurações. Home e Configurações são verificadas a 320px com escala de texto 200%.

O teste integration_test/themes_android_test.dart usa Android Pixel 8/API 34, dados temporários e autenticação local de teste para verificar Home, João 3, busca e configurações nos seis temas, incluindo persistência após reabrir. O teste não valida o login Google/Firebase de produção.

Resultado nesta alteração: 13 testes do projeto aprovados e 1 teste de integração Android aprovado. O analisador não apontou erros nem warnings; permanecem informações de depreciação e estilo. A validação visual inclui capturas renderizadas de Home, leitura e configurações. O tamanho de texto 200% revelou um overflow no botão Continuar do tema Leitura, corrigido com quebra de linha.

Comandos:

```text
flutter test
flutter test integration_test/themes_android_test.dart -d emulator-5554
flutter build apk --release
```

As prévias locais podem ser regeneradas com flutter test test/themes_test.dart --dart-define=GENERATE_THEME_PREVIEWS=true --update-goldens. Fontes da estação influenciam essas prévias; por isso elas não são comparações obrigatórias de CI.

## Assinatura

O APK usa a configuração release existente, atualmente assinada com a chave de debug da estação. É um APK de teste, não uma assinatura de produção. A compatibilidade de atualização deve ser conferida contra o certificado do APK anterior antes da entrega.

Conferência realizada: o APK v1.0.0 publicado e o APK 1.1.0 têm o mesmo certificado SHA-256, e a instalação sequencial de v1.0.0 seguida de adb install -r do novo APK foi aprovada no emulador. O pacote instalado reporta versionName=1.1.0, versionCode=2, targetSdk=36. Portanto pode atualizar aquela versão anterior sem desinstalação.

Não foi feita publicação na Play Store nem merge automático.
