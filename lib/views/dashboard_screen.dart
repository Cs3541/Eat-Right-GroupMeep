import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/dashboard_model.dart';
import '../presenters/dashboard_presenter.dart';
import 'dashboard_view.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() =>
      _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    implements DashboardView {
  late DashboardPresenter presenter;

  bool isLoading = false;

  List<HealthyArticle> articles = [];

  @override
  void initState() {
    super.initState();
    presenter = DashboardPresenter(this);
    presenter.loadArticles();
  }

  @override
  @override
Widget build(BuildContext context) {
  final foodEmojis = [
    "🥕",
    "🥦",
    "🍎",
    "🥬",
    "🥑",
    "🍅",
    "🌽",
    "🥒",
  ];

  return Scaffold(
    backgroundColor: const Color(0xFFF1F8E9),
    appBar: AppBar(
      elevation: 0,
      centerTitle: true,
      backgroundColor: const Color(0xFF2E7D32),
      title: const Text(
        '🥗 EatRight Dashboard',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
    body: isLoading
        ? const Center(
            child: CircularProgressIndicator(),
          )
        : RefreshIndicator(
            color: Colors.green,
            onRefresh: () async {
              await presenter.loadArticles();
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.green.shade800,
                        Colors.lightGreen.shade500,
                      ],
                    ),
                  ),
                  child: const Column(
                    children: [
                      Text(
                        '🥗 EatRight',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Fresh nutrition insights for healthier living',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                ClipRRect(
                  borderRadius: BorderRadius.circular(25),
                  child: Image.asset(
                    'assets/images/vegetable_banner.png',
                    height: 220,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),

                const SizedBox(height: 20),

                Card(
                  color: Colors.lightGreen.shade50,
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Text(
                          '💡',
                          style: TextStyle(fontSize: 32),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Nutrition Tip: Try filling half your plate with fruits and vegetables at every meal.',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                Row(
                  children: [
                    Icon(
                      Icons.eco,
                      color: Colors.green.shade700,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Featured Nutrition Articles',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                ...articles.asMap().entries.map(
                  (entry) {
                    final index = entry.key;
                    final article = entry.value;

                    return Card(
                      elevation: 6,
                      shadowColor: Colors.green.shade200,
                      margin: const EdgeInsets.only(
                        bottom: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(20),
                      ),
                      child: ListTile(
                        contentPadding:
                            const EdgeInsets.all(16),

                        leading: CircleAvatar(
                          radius: 28,
                          backgroundColor:
                              Colors.green.shade100,
                          child: Text(
                            foodEmojis[
                                index %
                                    foodEmojis.length],
                            style: const TextStyle(
                              fontSize: 28,
                            ),
                          ),
                        ),

                        title: Text(
                          article.title,
                          style: const TextStyle(
                            fontWeight:
                                FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),

                        subtitle: Padding(
                          padding:
                              const EdgeInsets.only(
                            top: 8,
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,
                            children: [
                              Text(
                                article.source,
                              ),
                              const SizedBox(
                                height: 8,
                              ),
                              Container(
                                padding:
                                    const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration:
                                    BoxDecoration(
                                  color: Colors
                                      .green.shade100,
                                  borderRadius:
                                      BorderRadius.circular(
                                    20,
                                  ),
                                ),
                                child: Text(
                                  article.category,
                                  style: TextStyle(
                                    color: Colors
                                        .green.shade800,
                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        trailing: const Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.green,
                        ),

                        onTap: () async {
                          try {
                            final Uri url = Uri.parse(
                              article.articleUrl,
                            );

                            await launchUrl(
                              url,
                              mode: LaunchMode
                                  .externalApplication,
                            );
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(
                                      context)
                                  .showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Unable to open article.',
                                  ),
                                ),
                              );
                            }
                          }
                        },
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
  );
}

  @override
  void displayArticles(
      List<HealthyArticle> loadedArticles) {
    setState(() {
      articles = loadedArticles;
    });
  }

  @override
  void hideLoading() {
    setState(() {
      isLoading = false;
    });
  }

  @override
  void showLoading() {
    setState(() {
      isLoading = true;
    });
  }

  @override
  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }
}