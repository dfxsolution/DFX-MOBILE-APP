import 'package:flutter/material.dart';

import '../../data/scheme_store.dart';
import '../../theme/jros_colors.dart';
import '../payments/payment_summary_screen.dart';
import 'digital_passbook_screen.dart';
import 'scheme_details_screen.dart';

// ============================================================================
// REDESIGNED SCHEMES PAGE (MY SCHEMES, EXPLORE, COMPLETED)
// ============================================================================
class SchemesListScreen extends StatefulWidget {
  const SchemesListScreen({super.key});

  @override
  State<SchemesListScreen> createState() => _SchemesListScreenState();
}

class _SchemesListScreenState extends State<SchemesListScreen> {
  String selectedFilter = 'All';
  String searchQuery = '';

  final List<String> categories = [
    'All',
    'Monthly',
    'Flexible',
    'Festival',
    'Wedding'
  ];

  @override
  Widget build(BuildContext context) {
    final filteredExploreSchemes = SchemeStore.exploreSchemes.where((s) {
      final matchesCategory =
          selectedFilter == 'All' || s.category == selectedFilter;
      final matchesSearch =
          s.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
              s.description.toLowerCase().contains(searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: JROSColors.cream,
        appBar: AppBar(
          backgroundColor: JROSColors.cream,
          elevation: 0.5,
          title: const Text('Savings Schemes',
              style: TextStyle(color: JROSColors.ink, fontSize: 16)),
          bottom: const TabBar(
            labelColor: JROSColors.gold,
            unselectedLabelColor: JROSColors.inkSoft,
            indicatorColor: JROSColors.gold,
            tabs: [
              Tab(text: 'My Schemes'),
              Tab(text: 'Explore'),
              Tab(text: 'Completed'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // 1. My Schemes Tab
            SchemeStore.activeSchemes.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('💎', style: TextStyle(fontSize: 48)),
                          const SizedBox(height: 16),
                          const Text(
                            "You haven't joined any scheme yet.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: JROSColors.ink,
                                fontSize: 16,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: JROSColors.gold,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 12),
                            ),
                            onPressed: () {
                              DefaultTabController.of(context).animateTo(1);
                            },
                            child: const Text('Explore Schemes',
                                style: TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: SchemeStore.activeSchemes.length,
                    itemBuilder: (context, index) {
                      final scheme = SchemeStore.activeSchemes[index];
                      return Card(
                        color: JROSColors.paper,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: const BorderSide(color: JROSColors.line)),
                        margin: const EdgeInsets.only(bottom: 16.0),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(scheme.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                            color: JROSColors.ink)),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: JROSColors.successBg,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(scheme.status,
                                        style: const TextStyle(
                                            color: JROSColors.success,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text('Gold Saved',
                                          style: TextStyle(
                                              color: JROSColors.inkSoft,
                                              fontSize: 11)),
                                      const SizedBox(height: 2),
                                      Text(scheme.goldSaved,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              color: JROSColors.gold)),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      const Text('Installments',
                                          style: TextStyle(
                                              color: JROSColors.inkSoft,
                                              fontSize: 11)),
                                      const SizedBox(height: 2),
                                      Text(
                                          '${scheme.completedInstallments} / ${scheme.totalInstallments}',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              color: JROSColors.ink)),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              LinearProgressIndicator(
                                value: scheme.progress,
                                backgroundColor: JROSColors.line,
                                color: JROSColors.gold,
                                minHeight: 6,
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Monthly: ${scheme.monthlyAmount}',
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: JROSColors.inkSoft)),
                                  Text('Next Due: ${scheme.nextDueDate}',
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: JROSColors.warning,
                                          fontWeight: FontWeight.bold)),
                                ],
                              ),
                              const Divider(color: JROSColors.line, height: 24),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: JROSColors.gold,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10)),
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 10),
                                      ),
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                PaymentSummaryScreen(
                                              schemeName: scheme.name,
                                              schemeId: scheme.id,
                                              installmentNumber: 'Next Due',
                                              monthlyAmount:
                                                  scheme.monthlyAmount,
                                              currentGoldRate: '₹9,820 /g',
                                              gst: '₹0',
                                              lateFee: '₹0',
                                              totalPayable:
                                                  scheme.monthlyAmount,
                                            ),
                                          ),
                                        ).then((_) => setState(() {}));
                                      },
                                      child: const Text('Pay Installment',
                                          style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: JROSColors.ink,
                                        side: const BorderSide(
                                            color: JROSColors.line),
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10)),
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 10),
                                      ),
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  SchemeDetailsScreen(
                                                      schemeName: scheme.name)),
                                        );
                                      },
                                      child: const Text('View Details',
                                          style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

            // 2. Explore Tab
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: JROSColors.paper,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: JROSColors.line, width: 1.5),
                    ),
                    child: TextField(
                      onChanged: (val) => setState(() => searchQuery = val),
                      decoration: const InputDecoration(
                        hintText: 'Search savings schemes...',
                        border: InputBorder.none,
                        icon: Icon(Icons.search,
                            color: JROSColors.inkSoft, size: 20),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 38,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final cat = categories[index];
                        final isSelected = selectedFilter == cat;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(cat),
                            selected: isSelected,
                            selectedColor: JROSColors.goldDim,
                            backgroundColor: JROSColors.paper,
                            labelStyle: TextStyle(
                              color:
                                  isSelected ? JROSColors.gold : JROSColors.ink,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(
                                  color: isSelected
                                      ? JROSColors.gold
                                      : JROSColors.line),
                            ),
                            onSelected: (bool selected) {
                              setState(() => selectedFilter = cat);
                            },
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: filteredExploreSchemes.isEmpty
                        ? const Center(
                            child: Text('No schemes available.',
                                style: TextStyle(
                                    color: JROSColors.inkSoft,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500)),
                          )
                        : ListView.builder(
                            itemCount: filteredExploreSchemes.length,
                            itemBuilder: (context, index) {
                              final scheme = filteredExploreSchemes[index];
                              return Card(
                                color: JROSColors.paper,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    side: const BorderSide(
                                        color: JROSColors.line)),
                                margin: const EdgeInsets.only(bottom: 16.0),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(scheme.name,
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 15,
                                                    color: JROSColors.ink)),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: JROSColors.goldDim,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(scheme.badge,
                                                style: const TextStyle(
                                                    color: JROSColors.gold,
                                                    fontSize: 11,
                                                    fontWeight:
                                                        FontWeight.bold)),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(scheme.description,
                                          style: const TextStyle(
                                              color: JROSColors.inkSoft,
                                              fontSize: 12,
                                              height: 1.3)),
                                      const SizedBox(height: 12),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                              'Min: ${scheme.minMonthlyAmount}',
                                              style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold)),
                                          Text('Duration: ${scheme.duration}',
                                              style: const TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.grey)),
                                          Text('Bonus: ${scheme.bonus}',
                                              style: const TextStyle(
                                                  fontSize: 11,
                                                  color: JROSColors.success,
                                                  fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                                      const Divider(
                                          color: JROSColors.line, height: 20),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                              'Gold Rate: ${scheme.currentGoldRate}',
                                              style: const TextStyle(
                                                  fontSize: 11,
                                                  color: JROSColors.inkSoft)),
                                          Row(
                                            children: [
                                              OutlinedButton(
                                                style: OutlinedButton.styleFrom(
                                                  foregroundColor:
                                                      JROSColors.ink,
                                                  side: const BorderSide(
                                                      color: JROSColors.line),
                                                  shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8)),
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 12,
                                                      vertical: 6),
                                                ),
                                                onPressed: () {
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                        builder: (context) =>
                                                            SchemeDetailsScreen(
                                                                schemeName:
                                                                    scheme
                                                                        .name)),
                                                  );
                                                },
                                                child: const Text(
                                                    'View Details',
                                                    style: TextStyle(
                                                        fontSize: 11)),
                                              ),
                                              const SizedBox(width: 8),
                                              ElevatedButton(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor:
                                                      JROSColors.gold,
                                                  foregroundColor: Colors.white,
                                                  elevation: 0,
                                                  shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8)),
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 16,
                                                      vertical: 6),
                                                ),
                                                onPressed: () {
                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(
                                                    SnackBar(
                                                        content: Text(
                                                            'Enrolling in ${scheme.name}...'),
                                                        backgroundColor:
                                                            JROSColors.success),
                                                  );
                                                },
                                                child: const Text('Join',
                                                    style: TextStyle(
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.bold)),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),

            // 3. Completed Tab
            SchemeStore.completedSchemes.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('🏆', style: TextStyle(fontSize: 48)),
                          const SizedBox(height: 16),
                          const Text(
                            'No completed schemes yet.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: JROSColors.ink,
                                fontSize: 16,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: JROSColors.gold,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 12),
                            ),
                            onPressed: () {
                              DefaultTabController.of(context).animateTo(1);
                            },
                            child: const Text('Explore Schemes',
                                style: TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: SchemeStore.completedSchemes.length,
                    itemBuilder: (context, index) {
                      final item = SchemeStore.completedSchemes[index];
                      return Card(
                        color: JROSColors.paper,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: const BorderSide(color: JROSColors.line)),
                        margin: const EdgeInsets.only(bottom: 16.0),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(item.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                            color: JROSColors.ink)),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: JROSColors.successBg,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(item.status,
                                        style: const TextStyle(
                                            color: JROSColors.success,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text('Total Gold Saved',
                                          style: TextStyle(
                                              color: JROSColors.inkSoft,
                                              fontSize: 11)),
                                      const SizedBox(height: 2),
                                      Text(item.totalGoldSaved,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              color: JROSColors.gold)),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      const Text('Total Paid',
                                          style: TextStyle(
                                              color: JROSColors.inkSoft,
                                              fontSize: 11)),
                                      const SizedBox(height: 2),
                                      Text(item.totalAmountPaid,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              color: JROSColors.ink)),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text('Redeemed on: ${item.redeemedDate}',
                                  style: const TextStyle(
                                      fontSize: 11, color: Colors.grey)),
                              const Divider(color: JROSColors.line, height: 20),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: JROSColors.ink,
                                        side: const BorderSide(
                                            color: JROSColors.line),
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10)),
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 10),
                                      ),
                                      onPressed: () {
                                        Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (context) =>
                                                    const DigitalPassbookScreen()));
                                      },
                                      child: const Text('View Passbook',
                                          style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: JROSColors.gold,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10)),
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 10),
                                      ),
                                      onPressed: () {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(const SnackBar(
                                                content: Text(
                                                    'Downloading redemption receipt PDF...')));
                                      },
                                      child: const Text('Download Receipt',
                                          style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
