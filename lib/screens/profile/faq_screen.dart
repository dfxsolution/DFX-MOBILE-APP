import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../providers/support_provider.dart';
import '../../theme/dfx_responsive.dart';
import '../../theme/dfx_spacing.dart';
import '../../theme/jros_colors.dart';

// ============================================================================
// FAQ SCREEN — backend-backed
// ============================================================================
// GET /customer/support/faqs — was a hardcoded 5-question list; now shows
// real tenant-configured FAQs.
class FaqScreen extends ConsumerWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final faqsAsync = ref.watch(faqsProvider);

    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('Frequently Asked Questions',
            style: TextStyle(color: JROSColors.ink, fontSize: 16)),
        backgroundColor: JROSColors.cream,
        iconTheme: const IconThemeData(color: JROSColors.ink),
        elevation: 0.5,
      ),
      body: faqsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: JROSColors.danger, size: 36),
                const SizedBox(height: 12),
                Text(
                  err is ApiException ? err.message : 'Could not load FAQs.',
                  style: const TextStyle(color: JROSColors.inkSoft, fontSize: 13),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () => ref.invalidate(faqsProvider),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (faqs) {
          if (faqs.isEmpty) {
            return const Center(
              child: Text('No FAQs available yet.',
                  style: TextStyle(color: JROSColors.inkSoft, fontSize: 14)),
            );
          }
          return ListView.builder(
            padding: EdgeInsets.symmetric(
                horizontal: DFXResponsive.horizontalPadding(context),
                vertical: DFXSpacing.md),
            itemCount: faqs.length,
            itemBuilder: (context, index) {
              final faq = faqs[index];
              return Card(
                color: JROSColors.paper,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: JROSColors.line)),
                margin: const EdgeInsets.only(bottom: 12.0),
                child: ExpansionTile(
                  title: Text(faq.question,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 13, color: JROSColors.ink)),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 16.0),
                      child: Text(faq.answer,
                          style: const TextStyle(
                              color: JROSColors.inkSoft, fontSize: 12.5, height: 1.4)),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
