import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/colors.dart';
import '../services/investment_service.dart';

class InvestmentDialog extends StatefulWidget {
  final String marketplaceItemId;
  final String cropName;
  final String farmerName;
  final double investmentGoal;
  final double currentInvestment;
  final double expectedROI;

  const InvestmentDialog({
    Key? key,
    required this.marketplaceItemId,
    required this.cropName,
    required this.farmerName,
    required this.investmentGoal,
    required this.currentInvestment,
    required this.expectedROI,
  }) : super(key: key);

  @override
  State<InvestmentDialog> createState() => _InvestmentDialogState();
}

class _InvestmentDialogState extends State<InvestmentDialog> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _tokenController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _amountController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  void _calculateTokens() {
    final amount = double.tryParse(_amountController.text) ?? 0;
    final tokens = (amount / 1000).round(); // 1 token = ₹1000
    _tokenController.text = tokens.toString();
  }

  void _calculateAmount() {
    final tokens = int.tryParse(_tokenController.text) ?? 0;
    final amount = tokens * 1000; // 1 token = ₹1000
    _amountController.text = amount.toString();
  }

  Future<void> _invest() async {
    final amount = double.tryParse(_amountController.text) ?? 0;
    final tokenCount = int.tryParse(_tokenController.text) ?? 0;

    if (amount <= 0 || tokenCount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid amount and token count'),
        ),
      );
      return;
    }

    if (amount + widget.currentInvestment > widget.investmentGoal) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Investment amount exceeds goal')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final investmentService = InvestmentService();

      // Get marketplace item details
      final marketplaceItem = await investmentService.getMarketplaceItemById(
        widget.marketplaceItemId,
      );
      final data = marketplaceItem.data() as Map<String, dynamic>;

      // Create investment
      await investmentService.createInvestment(
        cropId: data['cropId'],
        farmerId: data['farmerId'],
        amount: amount,
        tokenCount: tokenCount,
        expectedROI: widget.expectedROI,
      );

      // Update marketplace current investment
      await investmentService.updateMarketplaceInvestment(
        widget.marketplaceItemId,
        widget.currentInvestment + amount,
      );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Investment successful!')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Investment failed: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final remainingAmount = widget.investmentGoal - widget.currentInvestment;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.trending_up,
                    color: AppColors.primaryGreen,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Invest in ${widget.cropName}',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkGreen,
                        ),
                      ),
                      Text(
                        'by ${widget.farmerName}',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppColors.darkGreen.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(
                    Icons.close,
                    color: AppColors.darkGreen.withOpacity(0.5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Investment Details
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _buildDetailRow(
                    'Investment Goal',
                    '₹${widget.investmentGoal.toStringAsFixed(0)}',
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    'Current Investment',
                    '₹${widget.currentInvestment.toStringAsFixed(0)}',
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    'Remaining',
                    '₹${remainingAmount.toStringAsFixed(0)}',
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    'Expected ROI',
                    '${widget.expectedROI.toStringAsFixed(1)}%',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Investment Amount
            Text(
              'Investment Amount',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.darkGreen,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Amount (₹)',
                hintText: 'Enter investment amount',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: Icon(
                  Icons.currency_rupee,
                  color: AppColors.primaryGreen,
                ),
              ),
              onChanged: (_) => _calculateTokens(),
            ),
            const SizedBox(height: 16),

            // Token Count
            Text(
              'Token Count (1 token = ₹1000)',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.darkGreen,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _tokenController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Number of tokens',
                hintText: 'Enter token count',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: Icon(Icons.token, color: AppColors.primaryGreen),
              ),
              onChanged: (_) => _calculateAmount(),
            ),
            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: GoogleFonts.poppins(
                        color: AppColors.darkGreen.withOpacity(0.7),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _invest,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child:
                        _isLoading
                            ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                            : Text(
                              'Invest Now',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: AppColors.darkGreen.withOpacity(0.7),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.primaryGreen,
          ),
        ),
      ],
    );
  }
}
