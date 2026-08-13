import 'package:flutter/material.dart';
import '../theme/kings_theme.dart';

class DashboardScreen extends StatelessWidget {
  final Map<String, dynamic> user;
  final String token;

  const DashboardScreen({
    Key? key,
    required this.user,
    required this.token,
  }) : super(key: key);

  void _showPropertyDetailsModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: KingsTheme.borderGray,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        "King's Excellency",
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.extrabold, color: KingsTheme.textDark),
                      ),
                      Text("Owned Apartment Specifications", style: TextStyle(fontSize: 12, color: KingsTheme.textMuted)),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  'public/kings_excellency.jpg',
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 180,
                    color: KingsTheme.primaryRed.withOpacity(0.1),
                    child: const Icon(Icons.apartment, size: 60, color: KingsTheme.primaryRed),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              _buildDetailRow("Apartment Type", "5 Room Luxury Apartment", isHighlight: true),
              _buildDetailRow("Total Covered Area", "1,450 Sq. Ft."),
              _buildDetailRow("Unit Number", "Flat # B-402 (4th Floor)"),
              _buildDetailRow("Owner Name", user['full_name'] ?? "King's Customer"),
              _buildDetailRow("Registered CNIC", user['cnic'] ?? "42101-1234567-1"),
              _buildDetailRow("Allotment Status", "Keys Delivered & Occupied", isSuccess: true),
              _buildDetailRow("Payment Ledger", "100% Paid (No Dues Clear)", isSuccess: true),

              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Close Details"),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isHighlight = false, bool isSuccess = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: KingsTheme.textMuted, fontSize: 13.5, fontWeight: FontWeight.w600)),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isHighlight
                  ? KingsTheme.primaryRed
                  : (isSuccess ? Colors.green.shade700 : KingsTheme.textDark),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KingsTheme.bgWhite,
      appBar: AppBar(
        backgroundColor: KingsTheme.primaryRed,
        elevation: 0,
        title: Row(
          children: [
            Image.asset('assets/logo.png', width: 36, height: 36),
            const SizedBox(width: 10),
            const Text(
              "KINGS BUILDERS",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // User Header Profile Box (Cleaned: No CRM ID, No Hostinger Line)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [KingsTheme.primaryRed, KingsTheme.darkRed],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: KingsTheme.accentGold,
                    child: Text(
                      (user['full_name'] ?? 'K')[0].toUpperCase(),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: KingsTheme.darkRed,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user['full_name'] ?? "King's Customer",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "CNIC: ${user['cnic'] ?? 'N/A'}",
                        style: const TextStyle(color: KingsTheme.lightGold, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Owned Property Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "My Owned Property",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: KingsTheme.textDark),
                  ),
                  const SizedBox(height: 14),

                  // OWNED PROPERTY CARD
                  GestureDetector(
                    onTap: () => _showPropertyDetailsModal(context),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                        border: Border.all(color: KingsTheme.borderGray),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(24),
                              topRight: Radius.circular(24),
                            ),
                            child: Stack(
                              children: [
                                Image.asset(
                                  'public/kings_excellency.jpg',
                                  height: 190,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    height: 190,
                                    color: KingsTheme.primaryRed.withOpacity(0.1),
                                    child: const Icon(Icons.apartment, size: 60, color: KingsTheme.primaryRed),
                                  ),
                                ),
                                Positioned(
                                  top: 14,
                                  left: 14,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: KingsTheme.primaryRed,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: const [
                                        Icon(Icons.check_circle, color: Colors.white, size: 14),
                                        SizedBox(width: 4),
                                        Text(
                                          "Owned Property",
                                          style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(18.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "King's Excellency",
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: KingsTheme.textDark),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: const [
                                    Icon(Icons.location_on, color: KingsTheme.primaryRed, size: 16),
                                    SizedBox(width: 4),
                                    Text(
                                      "Gulistan-e-Johar, Block 14, Karachi",
                                      style: TextStyle(fontSize: 13, color: KingsTheme.textMuted),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: KingsTheme.bgWhite,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                                    children: [
                                      Column(
                                        children: const [
                                          Text("5 Room", style: TextStyle(fontWeight: FontWeight.extrabold, fontSize: 14, color: KingsTheme.primaryRed)),
                                          Text("Layout", style: TextStyle(fontSize: 11, color: KingsTheme.textMuted)),
                                        ],
                                      ),
                                      Container(height: 24, width: 1, color: KingsTheme.borderGray),
                                      Column(
                                        children: const [
                                          Text("1,450 Sq. Ft.", style: TextStyle(fontWeight: FontWeight.extrabold, fontSize: 14, color: KingsTheme.primaryRed)),
                                          Text("Covered Area", style: TextStyle(fontSize: 11, color: KingsTheme.textMuted)),
                                        ],
                                      ),
                                      Container(height: 24, width: 1, color: KingsTheme.borderGray),
                                      Column(
                                        children: const [
                                          Text("Allotted", style: TextStyle(fontWeight: FontWeight.extrabold, fontSize: 14, color: Colors.green)),
                                          Text("Unit Status", style: TextStyle(fontSize: 11, color: KingsTheme.textMuted)),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
