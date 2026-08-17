import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../models/forum.dart';
import '../../services/api_service.dart';
import '../../widgets/async_view.dart';
import 'create_topic_screen.dart';
import 'forum_topic_screen.dart';

class ForumScreen extends StatefulWidget {
  const ForumScreen({super.key});

  @override
  State<ForumScreen> createState() => _ForumScreenState();
}

class _ForumScreenState extends State<ForumScreen> {
  Key _key = UniqueKey();
  void _refresh() => setState(() => _key = UniqueKey());

  @override
  Widget build(BuildContext context) {
    final api = context.read<ApiService>();
    return Scaffold(
      body: AsyncView<List<ForumTopic>>(
        key: _key,
        loader: () => api.forumTopics(),
        emptyMessage: 'No hay temas en el foro. ¡Crea el primero!',
        builder: (context, topics, reload) => RefreshIndicator(
          onRefresh: reload,
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: topics.length,
            itemBuilder: (context, i) {
              final t = topics[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.primary.withValues(alpha: 0.15),
                    child: const Icon(Icons.forum, color: AppTheme.primary),
                  ),
                  title: Text(t.title,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (t.description != null)
                        Text(t.description!,
                            maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(t.author?.nombre ?? 'Anónimo',
                              style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          const Spacer(),
                          const Icon(Icons.comment, size: 13, color: Colors.grey),
                          Text(' ${t.commentsCount}',
                              style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          const SizedBox(width: 8),
                          Text(Fmt.date(t.lastActivityAt ?? t.createdAt),
                              style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),
                  onTap: () async {
                    await Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => ForumTopicScreen(topicId: t.id)));
                    reload();
                  },
                ),
              );
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final created = await Navigator.of(context)
              .push<bool>(MaterialPageRoute(builder: (_) => const CreateTopicScreen()));
          if (created == true) _refresh();
        },
        icon: const Icon(Icons.add),
        label: const Text('Nuevo tema'),
      ),
    );
  }
}
