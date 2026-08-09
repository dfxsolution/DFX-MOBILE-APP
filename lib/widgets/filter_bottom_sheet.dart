import 'package:flutter/material.dart';

import '../theme/jros_colors.dart';

// ============================================================================
// ADVANCED FILTER BOTTOM SHEET (NEW ADDITION)
// ============================================================================

class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({super.key});

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  // Filter States
  final List<String> _selectedMetals = [];
  final List<String> _selectedPurities = [];
  final List<String> _selectedGenders = [];
  final List<String> _selectedOccasions = [];
  final List<String> _selectedCollections = [];

  bool _inStockOnly = false;

  RangeValues _priceRange = const RangeValues(5000, 500000);
  RangeValues _weightRange = const RangeValues(1, 100);

  // Constants
  final List<String> _metals = ['Gold', 'Silver', 'Diamond', 'Platinum'];
  final List<String> _purities = ['24K', '22K', '18K', '14K', '999', '925'];
  final List<String> _genders = ['Women', 'Men', 'Kids', 'Unisex'];
  final List<String> _occasions = [
    'Wedding',
    'Festive',
    'Daily Wear',
    'Office'
  ];
  final List<String> _collections = [
    'Antique',
    'Temple',
    'Modern',
    'Kundan',
    'Polki'
  ];

  void _resetFilters() {
    setState(() {
      _selectedMetals.clear();
      _selectedPurities.clear();
      _selectedGenders.clear();
      _selectedOccasions.clear();
      _selectedCollections.clear();
      _inStockOnly = false;
      _priceRange = const RangeValues(5000, 500000);
      _weightRange = const RangeValues(1, 100);
    });
  }

  void _applyFilters() {
    // In a real app, you would pass these filters back or trigger a state update
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Applying filters...'),
        backgroundColor: JROSColors.ink,
      ),
    );
    Navigator.pop(context);
  }

  String _formatCurrency(double amount) {
    if (amount >= 100000) {
      return '₹${(amount / 100000).toStringAsFixed(1)}L';
    }
    return '₹${(amount / 1000).toStringAsFixed(0)}k';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: JROSColors.cream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // 1. Header (Drag Handle & Title)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: const BoxDecoration(
              color: JROSColors.paper,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              border: Border(bottom: BorderSide(color: JROSColors.line)),
            ),
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: JROSColors.line,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Filter Products',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: JROSColors.ink)),
                    IconButton(
                      tooltip: 'Close',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(Icons.close_rounded,
                          color: JROSColors.inkSoft),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 2. Scrollable Filter Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Metal'),
                  _buildChipGroup(_metals, _selectedMetals),
                  const SizedBox(height: 28),
                  _buildSectionTitle('Purity'),
                  _buildChipGroup(_purities, _selectedPurities),
                  const SizedBox(height: 28),
                  _buildSectionTitle('Price Range'),
                  _buildPriceSlider(),
                  const SizedBox(height: 28),
                  _buildSectionTitle('Weight Range (Grams)'),
                  _buildWeightSlider(),
                  const SizedBox(height: 28),
                  _buildSectionTitle('Gender'),
                  _buildChipGroup(_genders, _selectedGenders),
                  const SizedBox(height: 28),
                  _buildSectionTitle('Occasion'),
                  _buildChipGroup(_occasions, _selectedOccasions),
                  const SizedBox(height: 28),
                  _buildSectionTitle('Collection'),
                  _buildChipGroup(_collections, _selectedCollections),
                  const SizedBox(height: 28),
                  _buildSectionTitle('Availability'),
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    decoration: BoxDecoration(
                      color: JROSColors.paper,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: JROSColors.line),
                    ),
                    child: SwitchListTile(
                      title: const Text('In Stock Only',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: JROSColors.ink)),
                      subtitle: const Text('Hide made-to-order items',
                          style: TextStyle(
                              fontSize: 12, color: JROSColors.inkSoft)),
                      value: _inStockOnly,
                      activeColor: JROSColors.gold,
                      onChanged: (val) => setState(() => _inStockOnly = val),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),

          // 3. Bottom Action Bar
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            decoration: BoxDecoration(
              color: JROSColors.paper,
              border: const Border(top: BorderSide(color: JROSColors.line)),
              boxShadow: [
                BoxShadow(
                  color: JROSColors.ink.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                )
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: JROSColors.ink,
                      side:
                          const BorderSide(color: JROSColors.line, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: _resetFilters,
                    child: const Text('Reset',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: JROSColors.gold,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: _applyFilters,
                    child: const Text('Apply Filters',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- HELPER METHODS ---

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: JROSColors.ink,
        ),
      ),
    );
  }

  Widget _buildChipGroup(List<String> options, List<String> selectedList) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: options.map((option) {
        final isSelected = selectedList.contains(option);
        return InkWell(
          onTap: () {
            setState(() {
              if (isSelected) {
                selectedList.remove(option);
              } else {
                selectedList.add(option);
              }
            });
          },
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? JROSColors.goldDim : JROSColors.paper,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? JROSColors.gold : JROSColors.line,
                width: isSelected ? 1.5 : 1.0,
              ),
            ),
            child: Text(
              option,
              style: TextStyle(
                color: isSelected ? JROSColors.gold : JROSColors.inkSoft,
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPriceSlider() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(_formatCurrency(_priceRange.start),
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: JROSColors.gold)),
            Text(_formatCurrency(_priceRange.end),
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: JROSColors.gold)),
          ],
        ),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: JROSColors.gold,
            inactiveTrackColor: JROSColors.line,
            thumbColor: JROSColors.paper,
            overlayColor: JROSColors.gold.withValues(alpha: 0.2),
            valueIndicatorColor: JROSColors.ink,
            trackHeight: 4.0,
            rangeThumbShape: const RoundRangeSliderThumbShape(elevation: 4),
          ),
          child: RangeSlider(
            values: _priceRange,
            min: 1000,
            max: 1000000,
            divisions: 100,
            labels: RangeLabels(
              _formatCurrency(_priceRange.start),
              _formatCurrency(_priceRange.end),
            ),
            onChanged: (RangeValues values) {
              setState(() {
                _priceRange = values;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildWeightSlider() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${_weightRange.start.toStringAsFixed(1)} g',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: JROSColors.gold)),
            Text(
                _weightRange.end >= 250
                    ? '250+ g'
                    : '${_weightRange.end.toStringAsFixed(1)} g',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: JROSColors.gold)),
          ],
        ),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: JROSColors.gold,
            inactiveTrackColor: JROSColors.line,
            thumbColor: JROSColors.paper,
            overlayColor: JROSColors.gold.withValues(alpha: 0.2),
            valueIndicatorColor: JROSColors.ink,
            trackHeight: 4.0,
            rangeThumbShape: const RoundRangeSliderThumbShape(elevation: 4),
          ),
          child: RangeSlider(
            values: _weightRange,
            min: 1,
            max: 250,
            divisions: 249,
            labels: RangeLabels(
              '${_weightRange.start.toStringAsFixed(1)} g',
              '${_weightRange.end.toStringAsFixed(1)} g',
            ),
            onChanged: (RangeValues values) {
              setState(() {
                _weightRange = values;
              });
            },
          ),
        ),
      ],
    );
  }
}
