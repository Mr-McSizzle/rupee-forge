import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rupee_forge/providers/app_state.dart';
import 'package:rupee_forge/screens/perks/credit_loan_screen.dart';
import 'package:rupee_forge/services/api_service.dart';

class PerksScreen extends StatelessWidget {
  const PerksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        final score = appState.forgeScore;
        final String tier = _calculateTier(score);
        final Color tierColor = _getTierColor(tier);
        final String nextTier = _calculateNextTier(tier);
        final int nextTierScore = _calculateNextTierScore(tier);
        final double progress = score / nextTierScore;

        return Scaffold(
          backgroundColor: const Color(0xFF191022),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text("Perks & Rewards", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
            actions: [
              IconButton(icon: const Icon(Icons.info_outline, color: Colors.white), onPressed: () {}),
            ],
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildTierStatusCard(context, tier, color: tierColor, score: score, progress: progress, nextTier: nextTier, nextTierScore: nextTierScore),
                const SizedBox(height: 24),
                _buildStatsGrid(),
                const SizedBox(height: 24),
                _buildExclusiveRewards(context),
                const SizedBox(height: 24),
                _buildLockedRewardsSection(),
                const SizedBox(height: 100), 
              ],
            ),
          ),
        );
      },
    );
  }

  String _calculateTier(int score) {
    if (score >= 850) return "Platinum";
    if (score >= 700) return "Gold";
    if (score >= 500) return "Silver";
    return "Bronze";
  }

  String _calculateNextTier(String current) {
    if (current == "Platinum") return "Diamond";
    if (current == "Gold") return "Platinum";
    if (current == "Silver") return "Gold";
    return "Silver";
  }
  
  int _calculateNextTierScore(String current) {
    if (current == "Platinum") return 1500;
    if (current == "Gold") return 850;
    if (current == "Silver") return 700;
    return 500;
  }

  Color _getTierColor(String tier) {
    switch (tier) {
      case "Platinum":
        return const Color(0xFFE2E8F0);
      case "Gold":
        return const Color(0xFFFBBF24);
      case "Silver":
        return const Color(0xFF94A3B8);
      default:
        return const Color(0xFFB45309);
    }
  }

  Widget _buildTierStatusCard(BuildContext context, String tier, {required Color color, required int score, required double progress, required String nextTier, required int nextTierScore}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF7F0DF2), Color(0xFF610BD8), Color(0xFF3B0682)]),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: const Color(0xFF7F0DF2).withOpacity(0.3), blurRadius: 20, spreadRadius: -5)],
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(width: 80, height: 80, decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), shape: BoxShape.circle, border: Border.all(color: Colors.white.withOpacity(0.2), width: 2))),
              const Icon(Icons.diamond, size: 40, color: Colors.white),
              Positioned(
                bottom: -10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
                  child: Text("LEVEL 4", style: TextStyle(color: Colors.black.withOpacity(0.8), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
                ),
              )
            ],
          ),
          const SizedBox(height: 24),
          Text("$tier Member", style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text("You've unlocked exclusive purple tier benefits!", style: TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Progress to $nextTier Tier", style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
              Text("$score / $nextTierScore", style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            backgroundColor: Colors.black.withOpacity(0.3),
            color: Colors.white,
            minHeight: 10,
            borderRadius: BorderRadius.circular(5),
          ),
          const SizedBox(height: 8),
          Text("${nextTierScore - score} points needed for next reward", style: const TextStyle(color: Colors.white54, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildStatsGrid() {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF261834), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withOpacity(0.05))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: const Color(0xFF7F0DF2).withOpacity(0.1), shape: BoxShape.circle),
                  child: const Icon(Icons.savings, color: Color(0xFF7F0DF2), size: 20),
                ),
                const SizedBox(height: 12),
                const Text("₹2,450", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                const Text("Cashback Earned", style: TextStyle(color: Color(0xFFAD90CB), fontSize: 10, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF261834), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withOpacity(0.05))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: const Color(0xFF7F0DF2).withOpacity(0.1), shape: BoxShape.circle),
                  child: const Icon(Icons.redeem, color: Color(0xFF7F0DF2), size: 20),
                ),
                const SizedBox(height: 12),
                const Text("12", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                const Text("Vouchers Active", style: TextStyle(color: Color(0xFFAD90CB), fontSize: 10, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        )
      ],
    );
  }

  Widget _buildExclusiveRewards(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("Your Exclusive Rewards", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            TextButton(onPressed: () {}, child: const Text("View All", style: TextStyle(color: Color(0xFF7F0DF2), fontSize: 12, fontWeight: FontWeight.bold))),
          ],
        ),
        const SizedBox(height: 4),
        _buildRewardCard(context, "Airport Lounge Access", "Complimentary access to 25+ domestic lounges", Icons.flight_takeoff, [Colors.indigo.shade500, const Color(0xFF7F0DF2)]),
        const SizedBox(height: 12),
        _buildRewardCard(context, "Pre-Approved Credit", "Access instance liquidity up to ₹3,00,000", Icons.account_balance, [Colors.purple.shade500, Colors.pink.shade500], isCreditCard: true),
        const SizedBox(height: 12),
        _buildRewardCard(context, "30% Off Lifestyle", "Discount on selected luxury brands", Icons.shopping_bag, [Colors.green.shade400, Colors.teal.shade600]),
        const SizedBox(height: 12),
        _buildRewardCard(context, "Gourmet Dining", "Priority booking at top rated restaurants", Icons.restaurant, [Colors.orange.shade400, Colors.red.shade500]),
      ],
    );
  }

  Widget _buildRewardCard(BuildContext context, String title, String subtitle, IconData icon, List<Color> gradientColors, {bool isCreditCard = false}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFF261834), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withOpacity(0.05))),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(gradient: LinearGradient(colors: gradientColors, begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: Color(0xFFAD90CB), fontSize: 10), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              if (isCreditCard) {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const CreditLoanScreen()));
              } else {
                 final appState = Provider.of<AppState>(context, listen: false);
                 final res = await ApiService().calculateCashback(500, "Voucher Claim", true);
                 if (context.mounted) {
                   ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("\${res['message']} Added ₹\${res['cashback_amount']} to Wallet", style: const TextStyle(color: Colors.white)), backgroundColor: const Color(0xFF7F0DF2)));
                 }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7F0DF2).withOpacity(0.1), foregroundColor: const Color(0xFF7F0DF2), padding: const EdgeInsets.symmetric(horizontal: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
            child: const Text("Claim", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
          )
        ],
      ),
    );
  }

  Widget _buildLockedRewardsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Upcoming Diamond Benefits", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: const Color(0xFF261834).withOpacity(0.5), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withOpacity(0.1), style: BorderStyle.solid)), 
          child: Stack(
            children: [
              Opacity(
                opacity: 0.5,
                child: Row(
                   children: [
                     Container(
                       width: 48,
                       height: 48,
                       decoration: BoxDecoration(color: Colors.grey.shade700, borderRadius: BorderRadius.circular(12)),
                       child: const Icon(Icons.currency_rupee, color: Colors.white, size: 24),
                     ),
                     const SizedBox(width: 16),
                     const Expanded(
                       child: Column(
                         crossAxisAlignment: CrossAxisAlignment.start,
                         children: [
                           Text("0% Forex Markup", style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                           SizedBox(height: 4),
                           Text("Save on all international transactions", style: TextStyle(color: Color(0xFFAD90CB), fontSize: 10)),
                         ],
                       )
                     )
                   ]
                ),
              ),
              Positioned.fill(
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(color: Colors.black.withOpacity(0.8), borderRadius: BorderRadius.circular(20)),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.lock, color: Colors.white, size: 14),
                        SizedBox(width: 6),
                        Text("Unlocks at Diamond", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ]
                    )
                  )
                )
              )
            ],
          )
        )
      ],
    );
  }
}
