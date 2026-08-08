import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../providers/branch_provider.dart';
import '../../theme/dfx_responsive.dart';
import '../../theme/dfx_spacing.dart';
import '../../theme/jros_colors.dart';

// Backend-backed: GET /customer/branches. Was a single static text line.
class BranchLocatorScreen extends ConsumerWidget {
  const BranchLocatorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final branchesAsync = ref.watch(branchesProvider);

    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('Branch Locator',
            style: TextStyle(color: JROSColors.ink, fontSize: 16)),
        backgroundColor: JROSColors.cream,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: JROSColors.ink),
      ),
      body: branchesAsync.when(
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
                  err is ApiException ? err.message : 'Could not load branches.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: JROSColors.inkSoft, fontSize: 13),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () => ref.invalidate(branchesProvider),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (branches) {
          if (branches.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.storefront_outlined,
                        size: 48, color: JROSColors.inkSoft),
                    SizedBox(height: 12),
                    Text('No branches available yet.',
                        style: TextStyle(color: JROSColors.inkSoft, fontSize: 14)),
                  ],
                ),
              ),
            );
          }
          return ListView.separated(
            padding: EdgeInsets.symmetric(
                horizontal: DFXResponsive.horizontalPadding(context),
                vertical: DFXSpacing.md),
            itemCount: branches.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final b = branches[index];
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: JROSColors.paper,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: JROSColors.line),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(b.name,
                        style: const TextStyle(
                            color: JROSColors.ink,
                            fontWeight: FontWeight.bold,
                            fontSize: 15)),
                    const SizedBox(height: 6),
                    Text(b.address,
                        style: const TextStyle(color: JROSColors.inkSoft, fontSize: 13)),
                    if (b.phone.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(b.phone,
                          style: const TextStyle(color: JROSColors.inkSoft, fontSize: 13)),
                    ],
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
