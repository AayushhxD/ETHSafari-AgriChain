// lib/screens/investor/transactions_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../theme/colors.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({Key? key}) : super(key: key);

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  String _selectedFilter = 'all';
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _isLoading = true;
  List<Map<String, dynamic>> _transactions = [];

  // Dummy data for testing (will be replaced with Firebase data)
  final List<Map<String, dynamic>> _dummyTransactions = [
    {
      'type': 'investment',
      'amount': 5000.00,
      'status': 'completed',
      'description': 'Investment in Solar Farm Project',
      'transactionId': 'TXN1234567890ABCDEF',
      'timestamp': Timestamp.fromDate(
        DateTime.now().subtract(const Duration(hours: 2)),
      ),
    },
    {
      'type': 'dividend',
      'amount': 250.50,
      'status': 'completed',
      'description': 'Quarterly Dividend Payment',
      'transactionId': 'TXN2345678901BCDEFG',
      'timestamp': Timestamp.fromDate(
        DateTime.now().subtract(const Duration(days: 1)),
      ),
    },
    {
      'type': 'investment',
      'amount': 10000.00,
      'status': 'pending',
      'description': 'Wind Energy Project Investment',
      'transactionId': 'TXN3456789012CDEFGH',
      'timestamp': Timestamp.fromDate(
        DateTime.now().subtract(const Duration(days: 3)),
      ),
    },
    {
      'type': 'withdrawal',
      'amount': 1500.00,
      'status': 'completed',
      'description': 'Withdrawal to Bank Account',
      'transactionId': 'TXN4567890123DEFGHI',
      'timestamp': Timestamp.fromDate(
        DateTime.now().subtract(const Duration(days: 5)),
      ),
    },
    {
      'type': 'dividend',
      'amount': 180.25,
      'status': 'completed',
      'description': 'Monthly Returns Distribution',
      'transactionId': 'TXN5678901234EFGHIJ',
      'timestamp': Timestamp.fromDate(
        DateTime.now().subtract(const Duration(days: 7)),
      ),
    },
    {
      'type': 'investment',
      'amount': 7500.00,
      'status': 'failed',
      'description': 'Hydro Power Project',
      'transactionId': 'TXN6789012345FGHIJK',
      'timestamp': Timestamp.fromDate(
        DateTime.now().subtract(const Duration(days: 10)),
      ),
    },
    {
      'type': 'dividend',
      'amount': 320.75,
      'status': 'completed',
      'description': 'Profit Share - Green Energy',
      'transactionId': 'TXN7890123456GHIJKL',
      'timestamp': Timestamp.fromDate(
        DateTime.now().subtract(const Duration(days: 14)),
      ),
    },
    {
      'type': 'investment',
      'amount': 15000.00,
      'status': 'completed',
      'description': 'Geothermal Plant Investment',
      'transactionId': 'TXN8901234567HIJKLM',
      'timestamp': Timestamp.fromDate(
        DateTime.now().subtract(const Duration(days: 20)),
      ),
    },
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    try {
      final User? user = _auth.currentUser;

      if (user != null) {
        // Try to load from Firebase first
        final QuerySnapshot snapshot =
            await _firestore
                .collection('transactions')
                .where('userId', isEqualTo: user.uid)
                .orderBy('timestamp', descending: true)
                .get();

        if (snapshot.docs.isNotEmpty) {
          setState(() {
            _transactions =
                snapshot.docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  data['id'] = doc.id;
                  return data;
                }).toList();
            _isLoading = false;
          });
        } else {
          // Use dummy data if no Firebase data
          setState(() {
            _transactions = _dummyTransactions;
            _isLoading = false;
          });
        }
      } else {
        // Use dummy data if no user
        setState(() {
          _transactions = _dummyTransactions;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading transactions: $e');
      // Fallback to dummy data on error
      setState(() {
        _transactions = _dummyTransactions;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.beige,
      body:
          _isLoading
              ? Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.primaryGreen,
                  ),
                ),
              )
              : CustomScrollView(
                slivers: [
                  _buildSliverAppBar(),
                  SliverToBoxAdapter(child: _buildFilterChips()),
                  _buildTransactionsList(),
                ],
              ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 250,
      collapsedHeight: 56,
      floating: false,
      pinned: true,
      stretch: true,
      backgroundColor: AppColors.primaryGreen,
      leading: Padding(
        padding: const EdgeInsets.only(left: 8),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: Colors.white,
              size: 20,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      flexibleSpace: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double top = constraints.biggest.height;
          final double collapsedHeight =
              MediaQuery.of(context).padding.top + kToolbarHeight;
          final double expandedHeight = 250;
          final double scrollProgress = ((expandedHeight - top) /
                  (expandedHeight - collapsedHeight))
              .clamp(0.0, 1.0);

          return FlexibleSpaceBar(
            titlePadding: EdgeInsets.zero,
            centerTitle: true,
            title: Opacity(
              opacity: scrollProgress,
              child: Container(
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top,
                  bottom: 16,
                ),
                alignment: Alignment.center,
                child: Text(
                  'Transactions',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            background: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primaryGreen, AppColors.darkGreen],
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.only(
                    top: 60,
                    left: 24,
                    right: 24,
                    bottom: 30,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      FadeTransition(
                        opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                          CurvedAnimation(
                            parent: _controller,
                            curve: const Interval(
                              0.0,
                              0.5,
                              curve: Curves.easeOut,
                            ),
                          ),
                        ),
                        child: Text(
                          'Transaction',
                          style: GoogleFonts.poppins(
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            height: 1.1,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),
                      FadeTransition(
                        opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                          CurvedAnimation(
                            parent: _controller,
                            curve: const Interval(
                              0.0,
                              0.5,
                              curve: Curves.easeOut,
                            ),
                          ),
                        ),
                        child: Text(
                          'History',
                          style: GoogleFonts.poppins(
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                            color: Colors.white.withOpacity(0.7),
                            height: 1.1,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(-0.5, 0),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: _controller,
                            curve: const Interval(
                              0.3,
                              0.8,
                              curve: Curves.easeOut,
                            ),
                          ),
                        ),
                        child: Text(
                          'Track all transactions',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            color: Colors.white.withOpacity(0.85),
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = [
      {'label': 'All', 'value': 'all', 'icon': Icons.grid_view_rounded},
      {
        'label': 'Investments',
        'value': 'investment',
        'icon': Icons.trending_up,
      },
      {
        'label': 'Dividends',
        'value': 'dividend',
        'icon': Icons.account_balance_wallet,
      },
      {
        'label': 'Withdrawals',
        'value': 'withdrawal',
        'icon': Icons.call_received,
      },
    ];

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 20),
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = _selectedFilter == filter['value'];

          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            margin: const EdgeInsets.only(right: 12),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  setState(() {
                    _selectedFilter = filter['value'] as String;
                  });
                },
                borderRadius: BorderRadius.circular(25),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    gradient:
                        isSelected
                            ? LinearGradient(
                              colors: [
                                AppColors.primaryGreen,
                                AppColors.darkGreen,
                              ],
                            )
                            : null,
                    color: isSelected ? null : Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow:
                        isSelected
                            ? [
                              BoxShadow(
                                color: AppColors.primaryGreen.withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ]
                            : [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        filter['icon'] as IconData,
                        size: 18,
                        color: isSelected ? Colors.white : AppColors.darkGreen,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        filter['label'] as String,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w500,
                          color:
                              isSelected ? Colors.white : AppColors.darkGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTransactionsList() {
    // Filter transactions based on selected filter
    final filteredTransactions =
        _selectedFilter == 'all'
            ? _transactions
            : _transactions
                .where((doc) => doc['type'] == _selectedFilter)
                .toList();

    if (filteredTransactions.isEmpty) {
      return SliverFillRemaining(child: _buildEmptyState());
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.3, 0),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(
                parent: _controller,
                curve: Interval(
                  0.1 + (index * 0.05).clamp(0.0, 0.5),
                  0.3 + (index * 0.05).clamp(0.0, 0.7),
                  curve: Curves.easeOut,
                ),
              ),
            ),
            child: FadeTransition(
              opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(
                  parent: _controller,
                  curve: Interval(
                    0.1 + (index * 0.05).clamp(0.0, 0.5),
                    0.4 + (index * 0.05).clamp(0.0, 0.8),
                    curve: Curves.easeOut,
                  ),
                ),
              ),
              child: _buildTransactionCard(filteredTransactions[index], index),
            ),
          );
        }, childCount: filteredTransactions.length),
      ),
    );
  }

  Widget _buildTransactionCard(Map<String, dynamic> data, int index) {
    final type = data['type'] ?? 'investment';
    final amount = data['amount'] ?? 0.0;
    final status = data['status'] ?? 'completed';
    final timestamp = data['timestamp'] as Timestamp?;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            _showTransactionDetails(data);
          },
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white, Colors.white.withOpacity(0.95)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Hero(
                    tag: 'transaction_icon_$index',
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            _getTransactionColor(type).withOpacity(0.15),
                            _getTransactionColor(type).withOpacity(0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _getTransactionColor(type).withOpacity(0.2),
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        _getTransactionIcon(type),
                        color: _getTransactionColor(type),
                        size: 28,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          data['description'] ?? 'Transaction',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkGreen,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time_rounded,
                              size: 14,
                              color: Colors.grey[500],
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                _formatDate(timestamp),
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: Colors.grey[600],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 12),
                            _buildStatusBadge(status),
                          ],
                        ),
                        if (data['transactionId'] != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            'ID: ${data['transactionId'].substring(0, 12)}...',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: Colors.grey[400],
                              letterSpacing: 0.5,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors:
                            type == 'investment'
                                ? [Colors.red.shade400, Colors.red.shade600]
                                : [
                                  Colors.green.shade400,
                                  Colors.green.shade600,
                                ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: (type == 'investment'
                                  ? Colors.red
                                  : Colors.green)
                              .withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      '${type == 'investment' ? '-' : '+'}\$${amount.toStringAsFixed(2)}',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _getStatusColor(status).withOpacity(0.15),
            _getStatusColor(status).withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: _getStatusColor(status).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: _getStatusColor(status),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            status.substring(0, 4).toUpperCase(),
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: _getStatusColor(status),
              letterSpacing: 0.5,
            ),
            maxLines: 1,
            overflow: TextOverflow.clip,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryGreen.withOpacity(0.1),
                  AppColors.primaryGreen.withOpacity(0.05),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.receipt_long_rounded,
              size: 80,
              color: AppColors.primaryGreen.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No transactions yet',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Your transaction history will appear here once you start investing',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey[600],
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showTransactionDetails(Map<String, dynamic> data) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder:
          (context) => Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 24,
              bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 50,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Transaction Details',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildDetailRow('Description', data['description'] ?? 'N/A'),
                  _buildDetailRow(
                    'Amount',
                    '\$${data['amount']?.toStringAsFixed(2) ?? '0.00'}',
                  ),
                  _buildDetailRow('Type', data['type'] ?? 'N/A'),
                  _buildDetailRow('Status', data['status'] ?? 'N/A'),
                  _buildDetailRow(
                    'Transaction ID',
                    data['transactionId'] ?? 'N/A',
                  ),
                  _buildDetailRow(
                    'Date',
                    _formatDate(data['timestamp'] as Timestamp?),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.darkGreen,
              ),
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getTransactionIcon(String type) {
    switch (type) {
      case 'investment':
        return Icons.trending_up_rounded;
      case 'dividend':
        return Icons.account_balance_wallet_rounded;
      case 'withdrawal':
        return Icons.call_received_rounded;
      default:
        return Icons.swap_horiz_rounded;
    }
  }

  Color _getTransactionColor(String type) {
    switch (type) {
      case 'investment':
        return Colors.red.shade600;
      case 'dividend':
        return Colors.green.shade600;
      case 'withdrawal':
        return Colors.blue.shade600;
      default:
        return AppColors.primaryGreen;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green.shade600;
      case 'pending':
        return Colors.orange.shade600;
      case 'failed':
        return Colors.red.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  String _formatDate(Timestamp? timestamp) {
    if (timestamp == null) return 'N/A';
    final date = timestamp.toDate();
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today, ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    }
  }
}
