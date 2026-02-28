import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rupee_forge/providers/app_state.dart';
import 'package:rupee_forge/screens/widgets/remittance_view.dart';
import 'package:rupee_forge/screens/perks/credit_loan_screen.dart';

class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        final totalBalance = appState.upiBalance + appState.erupeeBalance;
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0F0518), Color(0xFF1A0B2E), Color(0xFF05020A)],
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 48, bottom: 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(),
                const SizedBox(height: 24),
                _buildTotalBalanceCard(context, totalBalance),
                const SizedBox(height: 24),
                _buildQuickActions(context),
                const SizedBox(height: 24),
                const RemittanceViewWidget(), 
                const SizedBox(height: 24),
                _buildPreApprovedCreditOffer(context),
                const SizedBox(height: 24),
                _buildSmartRulesAlert(context),
                const SizedBox(height: 24),
                _buildForgeScoreCard(context, appState.forgeScore),
                const SizedBox(height: 24),
                _buildAiInsightsWidget(context),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF8B5CF6).withOpacity(0.5), width: 1.5),
                image: const DecorationImage(image: NetworkImage("https://via.placeholder.com/150"), fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text("RupeeForge", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.5)),
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: const Color(0xFF8B5CF6).withOpacity(0.1), borderRadius: BorderRadius.circular(4), border: Border.all(color: const Color(0xFF8B5CF6).withOpacity(0.2))),
                      child: const Text("PRO", style: TextStyle(fontSize: 10, color: Color(0xFF8B5CF6), fontWeight: FontWeight.bold)),
                    )
                  ],
                ),
                Text("gm, Priya", style: TextStyle(fontSize: 12, color: const Color(0xFF8B5CF6).withOpacity(0.6), fontWeight: FontWeight.w500)),
              ],
            )
          ],
        ),
        Row(
          children: [
            IconButton(icon: const Icon(Icons.cloud_off, color: Colors.white54), onPressed: () {}),
            IconButton(icon: const Icon(Icons.notifications, color: Colors.white70), onPressed: () {}),
          ],
        )
      ],
    );
  }

  Widget _buildTotalBalanceCard(BuildContext context, double totalBalance) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Colors.white.withOpacity(0.08), const Color(0xFF8B5CF6).withOpacity(0.05)]),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        boxShadow: [BoxShadow(color: const Color(0xFF3B0682).withOpacity(0.2), blurRadius: 40, spreadRadius: -10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Total Available", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: const Color(0xFF8B5CF6).withOpacity(0.9), letterSpacing: 2)),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text("₹${totalBalance.truncate()}", style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -1)),
              Text(".${(totalBalance * 100).truncate() % 100 == 0 ? "00" : (totalBalance * 100).truncate() % 100}", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: Colors.white.withOpacity(0.4))),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.add, color: Color(0xFF8B5CF6), size: 16),
                label: const Text("Add Money"),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.white.withOpacity(0.05), foregroundColor: Colors.white, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.white.withOpacity(0.1)))),
              ),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.picture_as_pdf, color: Color(0xFF8B5CF6), size: 14),
                label: const Text("Audit PDF"),
                style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF8B5CF6), side: BorderSide(color: const Color(0xFF8B5CF6).withOpacity(0.2)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), backgroundColor: const Color(0xFF8B5CF6).withOpacity(0.1), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8)),
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildActionItem(Icons.payments, "Pay"),
          const SizedBox(width: 16),
          _buildActionItem(Icons.account_balance_wallet, "Mint"),
          const SizedBox(width: 16),
          _buildActionItem(Icons.add_card, "Top-up"),
          const SizedBox(width: 16),
          _buildActionItem(Icons.send, "Send"),
          const SizedBox(width: 16),
          _buildActionItem(Icons.history, "History"),
        ],
      ),
    );
  }

  Widget _buildActionItem(IconData icon, String label) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(color: const Color(0xFF150A25), shape: BoxShape.circle, border: Border.all(color: Colors.white.withOpacity(0.05))),
          child: Icon(icon, color: const Color(0xFF8B5CF6), size: 24),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white54, letterSpacing: 0.5)),
      ],
    );
  }

  Widget _buildPreApprovedCreditOffer(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Colors.deepPurple.shade900.withOpacity(0.6), Colors.black]),
        border: Border.all(color: const Color(0xFF8B5CF6).withOpacity(0.3)),
        boxShadow: [BoxShadow(color: Colors.purple.shade900.withOpacity(0.3), blurRadius: 40)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.bolt, color: Color(0xFF8B5CF6)),
                  SizedBox(width: 8),
                  Text("HERO CREDIT OFFER", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 2)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(color: Colors.greenAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.greenAccent.withOpacity(0.2))),
                child: const Text("10.2% APR", style: TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.bold)),
              )
            ],
          ),
          const SizedBox(height: 24),
          const Text("₹3,00,000", style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white)),
          const SizedBox(height: 8),
          const Text("Available Instantly", style: TextStyle(fontSize: 14, color: Colors.white54, fontWeight: FontWeight.w500)),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const CreditLoanScreen()));
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF8B5CF6), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              child: const Text("CLAIM NOW", style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSmartRulesAlert(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F0518).withOpacity(0.7),
        border: const Border(left: BorderSide(color: Color(0xFF8B5CF6), width: 4)),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10)],
      ),
      child: const Row(
        children: [
          Icon(Icons.account_balance_wallet, color: Color(0xFF8B5CF6)),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Incoming funds detected", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                Text("Enable education/health lock?", style: TextStyle(color: Colors.white54, fontSize: 10)),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: Colors.white54, size: 20)
        ],
      ),
    );
  }

  Widget _buildForgeScoreCard(BuildContext context, int score) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF0F0518).withOpacity(0.4),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
        boxShadow: [BoxShadow(color: const Color(0xFF8B5CF6).withOpacity(0.1), blurRadius: 40)],
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.workspace_premium, color: Color(0xFF8B5CF6), size: 18),
                  SizedBox(width: 8),
                  Text("FORGE SCORE", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white54, letterSpacing: 2)),
                ],
              ),
              Icon(Icons.info_outline, color: Colors.white30, size: 18),
            ],
          ),
          const SizedBox(height: 32),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 200,
                height: 200,
                child: CircularProgressIndicator(
                  value: score / 900,
                  strokeWidth: 12,
                  backgroundColor: Colors.white.withOpacity(0.05),
                  color: const Color(0xFF8B5CF6),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(score.toString(), style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: Colors.white, shadows: [Shadow(color: Color(0xFF8B5CF6), blurRadius: 20)])),
                  const SizedBox(height: 4),
                  const Text("EXCELLENT", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF8B5CF6), letterSpacing: 2)),
                ],
              )
            ],
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("REPAYMENT", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white54)),
                        Text("98%", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: 0.98, backgroundColor: Colors.white.withOpacity(0.05), color: const Color(0xFF8B5CF6), minHeight: 6, borderRadius: BorderRadius.circular(4)),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                     const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("RULES USAGE", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white54)),
                        Text("85%", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: 0.85, backgroundColor: Colors.white.withOpacity(0.05), color: Colors.pinkAccent, minHeight: 6, borderRadius: BorderRadius.circular(4)),
                  ],
                ),
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _buildAiInsightsWidget(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.psychology, color: Color(0xFF8B5CF6), size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Gemini AI Pattern", style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                RichText(
                  text: const TextSpan(
                    style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.5),
                    children: [
                      TextSpan(text: "Your recurring fuel expenses have stabilized. Consider locking a "),
                      TextSpan(text: "Fuel Limit Rule", style: const TextStyle(color: Color(0xFF8B5CF6), fontWeight: FontWeight.bold)),
                      TextSpan(text: " to earn +50 Forge points."),
                    ]
                  )
                )
              ],
            ),
          )
        ],
      )
    );
  }
}
