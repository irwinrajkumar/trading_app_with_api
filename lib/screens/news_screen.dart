import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/trading_notifier.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';

class NewsScreen extends ConsumerWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final news = ref.watch(tradingProvider).news;

    return Scaffold(
      backgroundColor: AppTheme.primaryBg,
      appBar: AppBar(
        title: const Text('Market News'),
        actions: [
          IconButton(icon: const Icon(Icons.tune_rounded), onPressed: () {}),
        ],
      ),
      body: news.isEmpty
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.accentBlue))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
              itemCount: news.length,
              itemBuilder: (_, i) {
                if (i == 0)
                  return Column(children: [
                    _FeaturedNewsCard(article: news[0]),
                    const SizedBox(height: 16),
                    const Align(
                        alignment: Alignment.centerLeft,
                        child: Text('Latest News',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Colors.white))),
                    const SizedBox(height: 12),
                  ]);
                return _NewsCard(article: news[i]);
              },
            ),
    );
  }
}

class _FeaturedNewsCard extends StatelessWidget {
  final NewsArticle article;
  const _FeaturedNewsCard({required this.article});

  @override
  Widget build(BuildContext context) {
    final sentimentColor = {
          'positive': AppTheme.accentGreen,
          'negative': AppTheme.accentRed,
          'neutral': AppTheme.accentBlue
        }[article.sentiment] ??
        AppTheme.accentBlue;
    return GestureDetector(
      onTap: () {},
      child: Container(
        decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.borderColor)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Image
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: Image.network(
              article.imageUrl,
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                  height: 180,
                  color: AppTheme.cardBg,
                  child: const Icon(Icons.image_outlined,
                      color: AppTheme.textMuted, size: 48)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                      color: sentimentColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6)),
                  child: Text(article.sentiment.toUpperCase(),
                      style: TextStyle(
                          color: sentimentColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 8),
                const Text('FEATURED',
                    style: TextStyle(
                        color: AppTheme.accentOrange,
                        fontSize: 10,
                        fontWeight: FontWeight.w800)),
                const Spacer(),
                Text(article.source,
                    style: const TextStyle(
                        color: AppTheme.textMuted, fontSize: 12)),
              ]),
              const SizedBox(height: 10),
              Text(article.title,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.4)),
              const SizedBox(height: 8),
              Text(article.summary,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                      height: 1.5)),
              const SizedBox(height: 12),
              Row(children: [
                const Icon(Icons.access_time,
                    size: 13, color: AppTheme.textMuted),
                const SizedBox(width: 4),
                Text(_timeAgo(article.publishedAt),
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.textMuted)),
                const Spacer(),
                ...article.relatedSymbols.map((s) => Container(
                      margin: const EdgeInsets.only(left: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                          color: AppTheme.accentBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(5)),
                      child: Text(s,
                          style: const TextStyle(
                              color: AppTheme.accentBlue,
                              fontSize: 11,
                              fontWeight: FontWeight.w700)),
                    )),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _NewsCard extends StatelessWidget {
  final NewsArticle article;
  const _NewsCard({required this.article});

  @override
  Widget build(BuildContext context) {
    final sentimentColor = {
          'positive': AppTheme.accentGreen,
          'negative': AppTheme.accentRed,
          'neutral': AppTheme.accentBlue
        }[article.sentiment] ??
        AppTheme.accentBlue;
    return GestureDetector(
      onTap: () {},
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderColor)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              article.imageUrl,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                  width: 80,
                  height: 80,
                  color: AppTheme.secondaryBg,
                  child: const Icon(Icons.image_outlined,
                      color: AppTheme.textMuted)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Row(children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                        color: sentimentColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(4)),
                    child: Text(article.sentiment.toUpperCase(),
                        style: TextStyle(
                            color: sentimentColor,
                            fontSize: 9,
                            fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(width: 6),
                  Text(article.source,
                      style: const TextStyle(
                          color: AppTheme.textMuted, fontSize: 11)),
                ]),
                const SizedBox(height: 6),
                Text(article.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.4)),
                const SizedBox(height: 6),
                Row(children: [
                  Text(_timeAgo(article.publishedAt),
                      style: const TextStyle(
                          color: AppTheme.textMuted, fontSize: 11)),
                  const Spacer(),
                  ...article.relatedSymbols.take(2).map((s) => Container(
                        margin: const EdgeInsets.only(left: 4),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                            color: AppTheme.accentBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4)),
                        child: Text(s,
                            style: const TextStyle(
                                color: AppTheme.accentBlue,
                                fontSize: 10,
                                fontWeight: FontWeight.w700)),
                      )),
                ]),
              ])),
        ]),
      ),
    );
  }
}

String _timeAgo(DateTime dt) {
  final diff = DateTime.now().difference(dt);
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  return '${diff.inDays}d ago';
}
