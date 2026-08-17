import 'package:flutter/material.dart';

import '../core/api_exception.dart';

/// Envoltura genérica para cargar datos con un Future y renderizar los estados
/// de carga / error / vacío / éxito. Soporta "pull to refresh".
class AsyncView<T> extends StatefulWidget {
  final Future<T> Function() loader;
  final Widget Function(BuildContext, T, Future<void> Function()) builder;
  final String emptyMessage;
  final bool Function(T)? isEmpty;

  const AsyncView({
    super.key,
    required this.loader,
    required this.builder,
    this.emptyMessage = 'No hay datos.',
    this.isEmpty,
  });

  @override
  State<AsyncView<T>> createState() => _AsyncViewState<T>();
}

class _AsyncViewState<T> extends State<AsyncView<T>> {
  late Future<T> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.loader();
  }

  Future<void> _reload() async {
    setState(() => _future = widget.loader());
    // Mantener el spinner de "pull to refresh" hasta terminar; el estado de
    // error lo muestra el FutureBuilder, así que aquí solo lo silenciamos.
    try {
      await _future;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return _ErrorState(
            message: snap.error is ApiException
                ? (snap.error as ApiException).message
                : 'Ocurrió un error al cargar.',
            onRetry: _reload,
          );
        }
        final data = snap.data as T;
        final empty = widget.isEmpty?.call(data) ??
            (data is List && data.isEmpty);
        if (empty) {
          return _EmptyState(message: widget.emptyMessage, onRetry: _reload);
        }
        return widget.builder(context, data, _reload);
      },
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 56, color: Colors.redAccent),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;
  const _EmptyState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRetry,
      child: ListView(
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.3),
          const Icon(Icons.inbox_outlined, size: 56, color: Colors.grey),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
