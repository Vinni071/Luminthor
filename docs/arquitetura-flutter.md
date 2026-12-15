# Arquitetura do app Flutter

Feature-first + MVVM + Clean Architecture pragmática, com Riverpod para estado
e injeção de dependências e GoRouter para navegação.

```text
lib/
├── main.dart                 # Abre o storage e inicia o app
├── app/
│   ├── app.dart              # MyApp: splash → erro de inicialização ou router
│   ├── bootstrap/            # Inicialização do Hive e do motor Rust (FFI)
│   ├── router/               # AppRouter + AppRoutes (rotas tipadas)
│   └── theme/                # AppTokens (cores), AppText, AppIcons, AppTheme
├── core/
│   ├── storage/              # KeyValueStore (contrato) + HiveKeyValueStore
│   ├── errors/               # reportError: log técnico centralizado
│   ├── compiler/             # Localização da biblioteca nativa do motor
│   ├── branding/             # Logo e assets da marca
│   └── utils/                # Utilitários puros (ex.: datas relativas)
├── shared/widgets/           # Componentes do design system (botões, cartões, vidro)
├── features/
│   ├── workspace/            # Documentos .lumi: entidade, repositório, import/export
│   ├── editor/               # Editor, compilação, tokens, AST e depurador
│   ├── home/                 # Tela inicial (seções, busca, templates)
│   ├── learning/             # Trilha Lumi: lições e progresso
│   ├── settings/             # Preferências (tema, fonte)
│   ├── splash/               # Animação de abertura
│   └── templates/            # Catálogo de templates de código
└── src/rust/                 # GERADO por flutter_rust_bridge — não editar
```

Cada feature usa apenas as camadas de que precisa:

- `domain/` — Dart puro: entidades, regras e contratos de repositório.
- `data/` — implementações (repositórios sobre `KeyValueStore`, mappers, FFI, file picker).
- `presentation/` — `screens/`, `widgets/` e `viewmodels/` (Riverpod `Notifier`).

## Regras de dependência

- Widgets falam com ViewModels; ViewModels usam repositórios via providers.
- `domain/` não importa `data/` nem `presentation/`.
- Infraestrutura (Hive, FFI, file picker) só aparece em `data/`, `core/` e `app/bootstrap/`.
- Para trocar uma implementação em testes, sobrescreva o provider
  (`keyValueStoreProvider`, `sourceCompilerProvider`, `workspaceFileServiceProvider`,
  `splashPlayerFactoryProvider`).

## Design system

As telas seguem o design system Luminthor (`DesignLuminthor.pdf`). Os widgets leem
as cores com `context.tokens`, os estilos de texto em `AppText` e as medidas em
`AppSpace`/`AppRadius`; nenhuma tela declara cores próprias.

- **Profundidade**: botões e cartões de ação têm um degrau sólido de 4 px que some
  ao toque (`PressSurface`). Não há sombras difusas nem degradês.
- **Vidro líquido**: só em superfícies que flutuam sobre conteúdo, como a barra
  inferior (`LiquidGlassNavBar`), o console, a linha do tempo do depurador e os
  atalhos do teclado. `LiquidGlass` refrata o fundo com
  `shaders/liquid_glass.frag`, que depende do Impeller. Sem ele (web, por exemplo)
  o mesmo widget recorre a desfoque e ampliação simples. Superfícies pequenas usam
  `GlassSurfacePainter`, que só desenha a aparência.
- **Janela do editor**: `EditorWindow` ocupa a tela até embaixo da barra de vidro
  e informa aos painéis, pelo `padding` do `MediaQuery`, quanto dela está coberto.
  Cada painel usa esse valor como margem interna e, assim, rola por trás do vidro.
  Com o celular deitado, a barra sobe para a linha dos botões.
- **Ícones**: `AppIcons` é gerado, com a fonte `LuminthorIcons.ttf`, por
  `tool/build_icon_font.py`. Para incluir um ícone, edite o script e rode-o de novo.
- **Acessibilidade**: animações respeitam a opção de reduzir movimento do sistema,
  alvos de toque têm ao menos 44 px e as telas são testadas com texto em 200%.

`flutter test` usa o Skia e, portanto, o vidro simplificado. Para renderizar a
refração em um teste, rode `flutter test --enable-impeller`.

## Persistência

Tudo fica numa única box Hive (`ide_box`). As chaves fazem parte do formato salvo
nos dispositivos e estão declaradas nos repositórios (`Local*Repository`); não as
renomeie sem uma migração.

## Tipos do motor Rust

`CompileResult`, `TokenInfo`, `AstNodeView`, `ExecutionStep` etc. são classes Dart
imutáveis geradas pelo flutter_rust_bridge e usadas diretamente como modelo
compartilhado; duplicá-las em entidades paralelas não traria benefício.

