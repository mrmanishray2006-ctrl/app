import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_qr_billing/core/config/theme.dart';
import 'package:smart_qr_billing/core/widgets/app_button.dart';

/// PDF export screen to generate and download QR code PDFs.
class PdfExportScreen extends ConsumerStatefulWidget {
  const PdfExportScreen({super.key});

  @override
  ConsumerState<PdfExportScreen> createState() => _PdfExportScreenState();
}

class _PdfExportScreenState extends ConsumerState<PdfExportScreen> {
  bool _exportAll = true;
  final Set<int> _selectedProducts = {};
  bool _isExporting = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Export QR PDF'),
      ),
      body: Column(
        children: [
          // Export mode selector
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _exportAll = true),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        gradient:
                            _exportAll ? AppTheme.primaryGradient : null,
                        color: _exportAll ? null : AppTheme.darkSurface,
                        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                        border: _exportAll
                            ? null
                            : Border.all(color: AppTheme.darkBorder),
                      ),
                      child: Center(
                        child: Text(
                          'All Products',
                          style: TextStyle(
                            color:
                                _exportAll ? Colors.white : AppTheme.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _exportAll = false),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        gradient:
                            !_exportAll ? AppTheme.primaryGradient : null,
                        color: !_exportAll ? null : AppTheme.darkSurface,
                        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                        border: !_exportAll
                            ? null
                            : Border.all(color: AppTheme.darkBorder),
                      ),
                      child: Center(
                        child: Text(
                          'Select Products',
                          style: TextStyle(
                            color: !_exportAll
                                ? Colors.white
                                : AppTheme.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (!_exportAll)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                '${_selectedProducts.length} products selected',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.primaryIndigo,
                    ),
              ),
            ),

          // Product selection list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: 10,
              itemBuilder: (context, index) {
                final isSelected = _selectedProducts.contains(index);
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: isSelected && !_exportAll
                        ? AppTheme.primaryIndigo.withOpacity(0.1)
                        : AppTheme.darkCard,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    border: Border.all(
                      color: isSelected && !_exportAll
                          ? AppTheme.primaryIndigo
                          : AppTheme.darkBorder,
                    ),
                  ),
                  child: CheckboxListTile(
                    value: _exportAll || isSelected,
                    onChanged: _exportAll
                        ? null
                        : (v) {
                            setState(() {
                              if (v == true) {
                                _selectedProducts.add(index);
                              } else {
                                _selectedProducts.remove(index);
                              }
                            });
                          },
                    title: Text('Product ${index + 1}'),
                    subtitle: Text('SKU: PRD-${1000 + index}'),
                    activeColor: AppTheme.primaryIndigo,
                    secondary: const Icon(Icons.qr_code_2,
                        color: AppTheme.primaryIndigo),
                  ),
                );
              },
            ),
          ),

          // Export button
          Padding(
            padding: const EdgeInsets.all(16),
            child: AppButton(
              label: _isExporting ? 'Generating PDF...' : 'Generate & Download PDF',
              icon: Icons.picture_as_pdf_outlined,
              isLoading: _isExporting,
              onPressed: (_exportAll || _selectedProducts.isNotEmpty)
                  ? () async {
                      setState(() => _isExporting = true);
                      // TODO: Connect to PDF generation
                      await Future.delayed(const Duration(seconds: 2));
                      setState(() => _isExporting = false);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('PDF generated successfully!'),
                            backgroundColor: AppTheme.accentEmerald,
                          ),
                        );
                      }
                    }
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
