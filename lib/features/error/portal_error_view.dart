import 'package:flutter/material.dart';

import 'error_kind.dart';

/// Tela de erro exibida sobre o WebView (RF03): ícone, título, mensagem e
/// botão "Tentar novamente".
///
/// O WebView continua aberto por baixo, mantendo o histórico e a sessão.
class PortalErrorView extends StatelessWidget {
  const PortalErrorView({
    super.key,
    required this.kind,
    required this.onRetry,
    this.onSupport,
  });

  final PortalErrorKind kind;
  final VoidCallback onRetry;

  /// Ação do botão "Agendar atendimento"; sem ela, o botão não aparece.
  final VoidCallback? onSupport;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            // liveRegion: o TalkBack anuncia o erro assim que ele aparece.
            child: Semantics(
              liveRegion: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(kind.icon, size: 72, color: theme.colorScheme.primary),
                  const SizedBox(height: 24),
                  Text(
                    kind.title,
                    style: theme.textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    kind.message,
                    style: theme.textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  FilledButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Tentar novamente'),
                  ),
                  if (onSupport != null) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: onSupport,
                      icon: const Icon(Icons.event_outlined),
                      label: const Text('Agendar atendimento'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Aviso de que o portal está demorando para carregar, com a opção de
/// tentar novamente.
class SlowLoadingHint extends StatelessWidget {
  const SlowLoadingHint({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Row(
          children: [
            const Icon(Icons.hourglass_bottom),
            const SizedBox(width: 12),
            const Expanded(
              child: Text('O portal está demorando para responder…'),
            ),
            TextButton(
              onPressed: onRetry,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}
