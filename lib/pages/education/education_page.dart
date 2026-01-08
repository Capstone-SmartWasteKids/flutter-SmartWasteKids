import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import 'package:smartwaste/constants/app_constants.dart';
import 'package:smartwaste/providers/education_provider.dart';
import 'package:smartwaste/pages/education/education_detail_page.dart';
import 'package:smartwaste/widgets/custom_button.dart';
import 'package:smartwaste/models/education_model.dart'; // Hanya impor dari sini

class EducationPage extends StatefulWidget {
  const EducationPage({super.key});

  @override
  State<EducationPage> createState() => _EducationPageState();
}

class _EducationPageState extends State<EducationPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> _categories = [
    'Semua',
    'Organik',
    'Anorganik',
    'B3',
    'Daur Ulang'
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);

    // Load education data when page is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<EducationProvider>(context, listen: false)
          .getEducationContents();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final educationProvider = Provider.of<EducationProvider>(context);

    return SafeArea(
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Text(
                  "Edukasi Sampah",
                  style: AppTextStyles.heading2.copyWith(
                    color: AppColors.white,
                  ),
                ),
                const Spacer(),
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.school,
                    color: AppColors.white,
                    size: 30,
                  ),
                ),
              ],
            ),
          ),

          // Welcome animation
          Container(
            width: double.infinity,
            height: 150,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Lottie.asset(
              'assets/animations/Learning.json',
              fit: BoxFit.contain,
            ),
          ),

          const SizedBox(height: 20),

          // Category tabs
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(15),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: AppColors.accentYellow,
                borderRadius: BorderRadius.circular(15),
              ),
              labelColor: AppColors.primaryGreen,
              unselectedLabelColor: AppColors.white,
              isScrollable: true,
              tabs: _categories.map((category) {
                return Tab(
                  text: category,
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 20),

          // Content
          Expanded(
            child: educationProvider.isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      color: AppColors.white,
                    ),
                  )
                : educationProvider.error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: AppColors.white,
                              size: 50,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              educationProvider.error!,
                              style: AppTextStyles.body1.copyWith(
                                color: AppColors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 20),
                            CustomButton(
                              text: "Coba Lagi",
                              onPressed: () {
                                educationProvider.refreshEducationContents();
                              },
                              backgroundColor: AppColors.accentYellow,
                              textColor: AppColors.primaryGreen,
                            ),
                          ],
                        ),
                      )
                    : TabBarView(
                        controller: _tabController,
                        children: _categories.map((category) {
                          return _buildEducationGrid(
                              educationProvider, category);
                        }).toList(),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildEducationGrid(EducationProvider provider, String category) {
    List<EducationContent> filteredContents = category == 'Semua'
        ? provider.educationContents
        : provider.educationContents
            .where((content) =>
                content.category.toLowerCase() == category.toLowerCase())
            .toList();

    if (filteredContents.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.book_outlined,
              color: AppColors.white.withValues(alpha: 0.7),
              size: 50,
            ),
            const SizedBox(height: 10),
            Text(
              "Belum ada konten edukasi",
              style: AppTextStyles.body1.copyWith(
                color: AppColors.white.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          childAspectRatio: 0.75,
        ),
        itemCount: filteredContents.length,
        itemBuilder: (context, index) {
          final content = filteredContents[index];
          return _buildEducationCard(content);
        },
      ),
    );
  }

  Widget _buildEducationCard(EducationContent content) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => EducationDetailPage(content: content),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(15),
                    topRight: Radius.circular(15),
                  ),
                  color: AppColors.white.withValues(alpha: 0.3),
                ),
                child: content.imageUrl != null
                    ? ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(15),
                          topRight: Radius.circular(15),
                        ),
                        child: Image.network(
                          content.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.image_not_supported,
                              color: AppColors.white.withValues(alpha: 0.7),
                              size: 50,
                            );
                          },
                        ),
                      )
                    : Icon(
                        Icons.image,
                        color: AppColors.white.withValues(alpha: 0.7),
                        size: 50,
                      ),
              ),
            ),

            // Content
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: _getCategoryColor(content.category),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        content.category,
                        style: AppTextStyles.body2.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),

                    const SizedBox(height: 5),

                    // Title
                    Text(
                      content.title,
                      style: AppTextStyles.body2.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'organik':
        return AppColors.success;
      case 'anorganik':
        return AppColors.primaryGreen;
      case 'b3':
        return AppColors.error;
      case 'daur ulang':
        return AppColors.accentYellow;
      default:
        return AppColors.primaryGreen;
    }
  }
}
