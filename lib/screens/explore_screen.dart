import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/restaurant_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/restaurant_card.dart';

class ExploreScreen extends StatefulWidget {
  final bool autoFocusSearch;

  const ExploreScreen({super.key, this.autoFocusSearch = false});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    final provider = context.read<RestaurantProvider>();
    _searchController = TextEditingController(text: provider.searchQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RestaurantProvider>();
    final results = provider.filteredRestaurants;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cari Restoran',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  // Search bar
                  TextField(
                    controller: _searchController,
                    autofocus: widget.autoFocusSearch,
                    decoration: InputDecoration(
                      hintText: 'Cari nama, kategori, atau kota...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _searchController.clear();
                                provider.setSearchQuery('');
                              },
                            )
                          : null,
                    ),
                    onChanged: (value) => provider.setSearchQuery(value),
                  ),
                  const SizedBox(height: 12),

                  // Filter row: kategori & kota
                  Row(
                    children: [
                      Expanded(
                        child: _dropdownFilter(
                          icon: Icons.restaurant,
                          value: provider.selectedCategory,
                          items: provider.categories,
                          onChanged: (v) => provider.setCategory(v!),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _dropdownFilter(
                          icon: Icons.location_city,
                          value: provider.selectedCity,
                          items: provider.cities,
                          onChanged: (v) => provider.setCity(v!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Sort & buka sekarang
                  Row(
                    children: [
                      Expanded(
                        child: _sortChip(
                          label: 'Rating',
                          icon: Icons.star,
                          selected: provider.sortOption == SortOption.rating,
                          onTap: () =>
                              provider.setSortOption(SortOption.rating),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _sortChip(
                          label: 'Terdekat',
                          icon: Icons.near_me,
                          selected: provider.sortOption == SortOption.nearest,
                          onTap: () =>
                              provider.setSortOption(SortOption.nearest),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _sortChip(
                          label: 'Nama',
                          icon: Icons.sort_by_alpha,
                          selected: provider.sortOption == SortOption.name,
                          onTap: () =>
                              provider.setSortOption(SortOption.name),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Toggle buka sekarang
                  Row(
                    children: [
                      Switch(
                        value: provider.onlyOpenNow,
                        activeColor: AppColors.primary,
                        onChanged: (v) => provider.toggleOpenNowFilter(v),
                      ),
                      const Text(
                        'Hanya tampilkan yang buka sekarang',
                        style: TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Hasil
            Expanded(
              child: results.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off,
                              size: 60, color: Colors.grey[300]),
                          const SizedBox(height: 12),
                          const Text(
                            'Restoran tidak ditemukan',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      itemCount: results.length,
                      itemBuilder: (context, index) {
                        return RestaurantCard(restaurant: results[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dropdownFilter({
    required IconData icon,
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down, size: 18),
          style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
          items: items
              .map((e) => DropdownMenuItem(
                    value: e,
                    child: Row(
                      children: [
                        Icon(icon, size: 14, color: AppColors.primary),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(e, overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    ),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _sortChip({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.primary : Colors.grey.withOpacity(0.2),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: 14, color: selected ? Colors.white : AppColors.textSecondary),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: selected ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
