import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/dashboard_model.dart';
import '../presenters/dashboard_presenter.dart';
import '../views/dashboard_view.dart';
import '../theme/app_theme.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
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
      backgroundColor: AppTheme.lightGreen,
      body: SafeArea(
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: AppTheme.darkGreen,
                ),
              )
            : RefreshIndicator(
                color: AppTheme.darkGreen,
                onRefresh: () async {
                  await presenter.loadArticles();
                },
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Page banner
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.darkGreen,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppTheme.mediumGreen,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'EatRight Dashboard',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 23,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  'Fresh nutrition insights for healthier living',
                                  style: TextStyle(
                                    color: Colors.white.withValues(
                                      alpha: 0.9,
                                    ),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: AppTheme.lightGreen,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppTheme.mutedRed,
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.favorite,
                              color: AppTheme.mutedRed,
                              size: 25,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        'assets/images/vegetable_banner.png',
                        height: 220,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),

                    const SizedBox(height: 20),

                    
                    Card(
                      color: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: const BorderSide(
                          color: AppTheme.mediumGreen,
                          width: 1.5,
                        ),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Icon(
                              Icons.lightbulb,
                              color: AppTheme.mutedRed,
                              size: 32,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Nutrition Tip: Try filling half your plate with fruits and vegetables at every meal.',
                                style: TextStyle(
                                  color: AppTheme.darkBrown,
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

                  
                    const Row(
                      children: [
                        Icon(
                          Icons.eco,
                          color: AppTheme.darkGreen,
                          size: 26,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Featured Nutrition Articles',
                            style: TextStyle(
                              color: AppTheme.darkBrown,
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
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
                          color: Colors.white,
                          elevation: 3,
                          shadowColor: AppTheme.mediumGreen.withValues(
                            alpha: 0.3,
                          ),
                          margin: const EdgeInsets.only(
                            bottom: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: const BorderSide(
                              color: AppTheme.mediumGreen,
                              width: 1.2,
                            ),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16),

                            leading: CircleAvatar(
                              radius: 28,
                              backgroundColor: AppTheme.lightGreen,
                              child: Text(
                                foodEmojis[
                                    index % foodEmojis.length],
                                style: const TextStyle(
                                  fontSize: 28,
                                ),
                              ),
                            ),

                            title: Text(
                              article.title,
                              style: const TextStyle(
                                color: AppTheme.darkBrown,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),

                            subtitle: Padding(
                              padding: const EdgeInsets.only(
                                top: 8,
                              ),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    article.source,
                                    style: TextStyle(
                                      color: AppTheme.darkBrown.withValues(
                                        alpha: 0.75,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding:
                                        const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.lightGreen,
                                      borderRadius:
                                          BorderRadius.circular(20),
                                      border: Border.all(
                                        color: AppTheme.mediumGreen,
                                      ),
                                    ),
                                    child: Text(
                                      article.category,
                                      style: const TextStyle(
                                        color: AppTheme.darkGreen,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            trailing: const Icon(
                              Icons.arrow_forward_ios,
                              color: AppTheme.mutedRed,
                              size: 18,
                            ),

                            onTap: () async {
                              try {
                                final Uri url = Uri.parse(
                                  article.articleUrl,
                                );

                                await launchUrl(
                                  url,
                                  mode: LaunchMode.externalApplication,
                                );
                              } catch (e) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context)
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
      ),
    );
  }

  @override
  void displayArticles(List<HealthyArticle> loadedArticles) {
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