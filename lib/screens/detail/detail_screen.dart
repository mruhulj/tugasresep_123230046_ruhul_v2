import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import '../../models/meal.dart';
import '../../services/api_service.dart';
import '../../services/favorite_service.dart';
import '../../utils/app_theme.dart';

class DetailScreen extends StatefulWidget {
  final String mealId;

  const DetailScreen({super.key, required this.mealId});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  Meal? _meal;
  bool _isLoading = true;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _loadMeal();
  }

  Future<void> _loadMeal() async {
    setState(() => _isLoading = true);
    final meal = await MealApiService.getMealById(widget.mealId);
    if (mounted) {
      setState(() {
        _meal = meal;
        _isFavorite = FavoriteService.isFavorite(widget.mealId);
        _isLoading = false;
      });
    }
  }

  void _toggleFavorite() {
    if (_meal == null) return;
    setState(() {
      if (_isFavorite) {
        FavoriteService.removeFavorite(_meal!.idMeal);
        _isFavorite = false;
        _showSnackbar('Dihapus dari favorit', AppColors.textSecondary);
      } else {
        FavoriteService.addFavorite(_meal!);
        _isFavorite = true;
        _showSnackbar('Ditambahkan ke favorit', AppColors.primary);
      }
    });
  }

  void _showSnackbar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _isLoading
          ? _buildLoadingState()
          : _meal == null
              ? _buildErrorState()
              : _buildContent(),
    );
  }

  Widget _buildLoadingState() {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: Column(
        children: [
          Container(height: 300, color: Colors.white),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(height: 28, width: 200, color: Colors.white),
                const SizedBox(height: 12),
                Container(height: 16, width: 150, color: Colors.white),
                const SizedBox(height: 24),
                Container(height: 48, color: Colors.white),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: AppColors.error),
          const SizedBox(height: 16),
          Text(
            'Gagal memuat resep',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadMeal,
            child: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final meal = _meal!;
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 300,
          pinned: true,
          backgroundColor: AppColors.primary,
          iconTheme: const IconThemeData(color: Colors.white),
          flexibleSpace: FlexibleSpaceBar(
            background: CachedNetworkImage(
              imageUrl: meal.strMealThumb,
              fit: BoxFit.cover,
              placeholder: (_, __) => Shimmer.fromColors(
                baseColor: AppColors.shimmerBase,
                highlightColor: AppColors.shimmerHighlight,
                child: Container(color: Colors.white),
              ),
              errorWidget: (_, __, ___) => Container(
                color: AppColors.secondary,
                child: const Icon(Icons.broken_image_outlined,
                    size: 48, color: AppColors.textLight),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  meal.strMeal,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 12),

                // Category & Area chips
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (meal.strCategory != null)
                      _buildInfoChip(
                        Icons.category_rounded,
                        meal.strCategory!,
                      ),
                    if (meal.strArea != null)
                      _buildInfoChip(
                        Icons.location_on_outlined,
                        meal.strArea!,
                      ),
                  ],
                ),
                const SizedBox(height: 20),

                // Favorite button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _toggleFavorite,
                    icon: Icon(
                      _isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 20,
                    ),
                    label: Text(
                      _isFavorite ? 'Hapus dari Favorit' : 'Tambah ke Favorit',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          _isFavorite ? AppColors.error : AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 3,
                      shadowColor: (_isFavorite
                              ? AppColors.error
                              : AppColors.primary)
                          .withOpacity(0.4),
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                // Ingredients section
                _buildSectionTitle('Bahan-bahan'),
                const SizedBox(height: 12),
                if (meal.ingredients != null && meal.ingredients!.isNotEmpty)
                  ...List.generate(
                    meal.ingredients!.length,
                    (i) => _buildIngredientItem(
                      meal.ingredients![i],
                      i < meal.measures!.length ? meal.measures![i] : '',
                    ),
                  ),
                const SizedBox(height: 28),

                // Instructions section
                _buildSectionTitle('Cara Memasak'),
                const SizedBox(height: 16),
                if (meal.strInstructions != null)
                  ..._buildInstructionSteps(meal.strInstructions!),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFFCC99)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildIngredientItem(String ingredient, String measure) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: measure.isNotEmpty ? '$measure ' : '',
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextSpan(
                    text: ingredient,
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildInstructionSteps(String instructions) {
    final steps = instructions
        .split(RegExp(r'\n+'))
        .where((s) => s.trim().isNotEmpty)
        .toList();

    return List.generate(steps.length, (i) {
      return Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  '${i + 1}',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                steps[i].trim(),
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  color: AppColors.textPrimary,
                  height: 1.6,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
