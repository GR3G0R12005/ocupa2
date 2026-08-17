import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_exception.dart';
import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../models/forum.dart';
import '../../services/api_service.dart';

class ForumTopicScreen extends StatefulWidget {
  final String topicId;
  const ForumTopicScreen({super.key, required this.topicId});

  @override
  State<ForumTopicScreen> createState() => _ForumTopicScreenState();
}

class _ForumTopicScreenState extends State<ForumTopicScreen> {
  late ApiService _api;
  late Future<ForumTopic> _future;
  final _comment = TextEditingController();
  bool _sending = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _api = context.read<ApiService>();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  void _reload() => setState(() => _future = _api.forumTopic(widget.topicId));

  Future<void> _send() async {
    final text = _comment.text.trim();
    if (text.isEmpty) return;
    setState(() => _sending = true);
    try {
      await _api.addTopicComment(widget.topicId, text);
      _comment.clear();
      FocusScope.of(context).unfocus();
      _reload();
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tema')),
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder<ForumTopic>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError || !snap.hasData) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('No se pudo cargar el tema.'),
                        const SizedBox(height: 8),
                        OutlinedButton(onPressed: _reload, child: const Text('Reintentar')),
                      ],
                    ),
                  );
                }
                final t = snap.data!;
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(t.title,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.person, size: 15, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(t.author?.nombre ?? 'Anónimo',
                            style: const TextStyle(color: Colors.grey)),
                        const Spacer(),
                        Text(Fmt.date(t.createdAt),
                            style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (t.description != null)
                      Text(t.description!, style: const TextStyle(height: 1.5)),
                    const Divider(height: 32),
                    Text('Comentarios (${t.comments.length})',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    if (t.comments.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Text('Sé el primero en comentar.',
                            style: TextStyle(color: Colors.grey)),
                      ),
                    ...t.comments.map((c) => _CommentTile(comment: c)),
                  ],
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFDDE1EA))),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _comment,
                      decoration: const InputDecoration(
                          hintText: 'Escribe un comentario...', isDense: true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _sending
                      ? const Padding(
                          padding: EdgeInsets.all(8),
                          child: SizedBox(
                              width: 22, height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2)))
                      : IconButton(
                          icon: const Icon(Icons.send, color: AppTheme.primary),
                          onPressed: _send,
                        ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  final ForumComment comment;
  const _CommentTile({required this.comment});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_circle, size: 18, color: Colors.grey),
              const SizedBox(width: 6),
              Text(comment.author?.nombre ?? 'Anónimo',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const Spacer(),
              Text(Fmt.date(comment.createdAt),
                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 6),
          Text(comment.body),
        ],
      ),
    );
  }
}
