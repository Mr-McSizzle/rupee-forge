import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:rupee_forge/services/api_service.dart';

class MerchantDashboardScreen extends StatefulWidget {
  const MerchantDashboardScreen({super.key});

  @override
  State<MerchantDashboardScreen> createState() => _MerchantDashboardScreenState();
}

class _MerchantDashboardScreenState extends State<MerchantDashboardScreen> {
  Map<String, dynamic>? _analyticsData;

  @override
  void initState() {
    super.initState();
    _fetchAnalytics();
  }

  Future<void> _fetchAnalytics() async {
    final data = await ApiService().getMerchantAnalytics();
    if (mounted) {
       setState(() {
          _analyticsData = data;
       });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
       padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
       child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
             _buildOverviewMetrics(context),
             const SizedBox(height: 24),
             _buildTrafficHeatmap(context),
             const SizedBox(height: 24),
             _buildAiInsightCard(),
             const SizedBox(height: 24),
             _buildInvoiceFinancingWidget(context),
             const SizedBox(height: 24),
             _buildLedgerTable(context),
             const SizedBox(height: 100), // Bottom nav padding
          ],
       )
    );
  }

  Widget _buildOverviewMetrics(BuildContext context) {
     return Column(
       children: [
         Container(
           padding: const EdgeInsets.all(24),
           decoration: BoxDecoration(
             gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [const Color(0xFF7F0DF2).withOpacity(0.15), Colors.transparent]),
             color: const Color(0xFF2A1B3D).withOpacity(0.4),
             borderRadius: BorderRadius.circular(24),
             border: Border.all(color: const Color(0xFF7F0DF2).withOpacity(0.2)),
             boxShadow: [BoxShadow(color: const Color(0xFF7F0DF2).withOpacity(0.3), blurRadius: 15)],
           ),
           child: Row(
             mainAxisAlignment: MainAxisAlignment.spaceBetween,
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               Expanded(
                 child: Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     const Text("Total Inflow Volume", style: TextStyle(color: Color(0xFFE0C4FD), fontSize: 14, fontWeight: FontWeight.w500)),
                     const SizedBox(height: 8),
                     InkWell(
                       onTap: () {},
                       child: Container(
                         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                         decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white.withOpacity(0.1))),
                         child: Row(
                           mainAxisSize: MainAxisSize.min,
                           children: [
                             Icon(Icons.picture_as_pdf, color: Colors.red.shade400, size: 16),
                             const SizedBox(width: 6),
                             const Text("GST LEDGER EXPORT", style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
                           ],
                         ),
                       ),
                     ),
                     const SizedBox(height: 12),
                     Text("₹\${_analyticsData?['total_inflow'] ?? '4.2M'}", style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold, letterSpacing: -1)),
                     const SizedBox(height: 8),
                     Container(
                       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                       decoration: BoxDecoration(color: const Color(0xFF0BDA73).withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                       child: Row(
                         mainAxisSize: MainAxisSize.min,
                         children: [
                           const Icon(Icons.trending_up, color: Color(0xFF0BDA73), size: 16),
                           const SizedBox(width: 4),
                           Text("\${_analyticsData?['trend'] ?? '+12.4%'} this week", style: const TextStyle(color: Color(0xFF0BDA73), fontSize: 12, fontWeight: FontWeight.bold)),
                         ],
                       )
                     )
                   ],
                 )
               ),
               Container(
                 width: 48,
                 height: 48,
                 decoration: BoxDecoration(color: const Color(0xFF7F0DF2).withOpacity(0.2), borderRadius: BorderRadius.circular(24), border: Border.all(color: const Color(0xFF7F0DF2).withOpacity(0.3))),
                 child: const Icon(Icons.account_balance_wallet, color: Color(0xFF7F0DF2)),
               )
             ],
           )
         ),
         const SizedBox(height: 16),
         Row(
           children: [
             Expanded(
               child: Container(
                 padding: const EdgeInsets.all(20),
                 decoration: BoxDecoration(color: const Color(0xFF2A1B3D).withOpacity(0.4), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF7F0DF2).withOpacity(0.2))),
                 child: Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Container(
                       width: 32,
                       height: 32,
                       decoration: BoxDecoration(color: Colors.blue.shade500.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                       child: Icon(Icons.credit_card, color: Colors.blue.shade400, size: 20),
                     ),
                     const SizedBox(height: 12),
                     const Text("Active Credits", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500)),
                     const SizedBox(height: 4),
                     Text("₹\${_analyticsData?['active_credits'] ?? '1.8M'}", style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                   ]
                 )
               )
             ),
             const SizedBox(width: 16),
             Expanded(
               child: Container(
                 padding: const EdgeInsets.all(20),
                 decoration: BoxDecoration(color: const Color(0xFF2A1B3D).withOpacity(0.4), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF7F0DF2).withOpacity(0.2))),
                 child: Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Container(
                       width: 32,
                       height: 32,
                       decoration: BoxDecoration(color: Colors.orange.shade500.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                       child: Icon(Icons.swap_horiz, color: Colors.orange.shade400, size: 20),
                     ),
                     const SizedBox(height: 12),
                     const Text("Transactions", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500)),
                     const SizedBox(height: 4),
                     Text("\${_analyticsData?['transactions'] ?? '1,245'}", style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                   ]
                 )
               )
             )
           ],
         )
       ],
     );
  }

  Widget _buildTrafficHeatmap(BuildContext context) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(width: 4, height: 20, decoration: BoxDecoration(color: const Color(0xFF7F0DF2), borderRadius: BorderRadius.circular(2))),
                  const SizedBox(width: 8),
                  const Text("Holographic Heatmap", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              TextButton(onPressed: () {}, child: const Text("View Report", style: TextStyle(color: Color(0xFF7F0DF2), fontSize: 12))),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF2A1B3D).withOpacity(0.6),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF7F0DF2).withOpacity(0.2)),
              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)]
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Peak Volume", style: TextStyle(color: Colors.grey, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text("₹\${_analyticsData?['peak_volume'] ?? '850k'}", style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                      ]
                    ),
                    Row(
                      children: [
                        Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: const Color(0xFF7F0DF2), borderRadius: BorderRadius.circular(4), boxShadow: [BoxShadow(color: const Color(0xFF7F0DF2).withOpacity(0.5), blurRadius: 10)]), child: const Text("24H", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))),
                        const SizedBox(width: 8),
                        Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(4)), child: const Text("7D", style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold))),
                      ]
                    )
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                   height: 150,
                   child: BarChart(
                      BarChartData(
                         maxY: 100,
                         barGroups: [
                            _makeBarData(0, 30, const Color(0xFF7F0DF2).withOpacity(0.4)),   
                            _makeBarData(1, 45, const Color(0xFF7F0DF2).withOpacity(0.4)),  
                            _makeBarData(2, 25, const Color(0xFF7F0DF2).withOpacity(0.4)),
                            _makeBarData(3, 85, const Color(0xFF7F0DF2)),   // peak
                            _makeBarData(4, 60, const Color(0xFF7F0DF2).withOpacity(0.4)),  
                            _makeBarData(5, 40, const Color(0xFF7F0DF2).withOpacity(0.4)),   
                         ],
                         titlesData: FlTitlesData(
                            show: true,
                            bottomTitles: AxisTitles(
                               sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (val, meta) {
                                     const hours = ['00', '04', '08', '12', '16', '20'];
                                     if (val.toInt() >= 0 && val.toInt() < hours.length) {
                                        bool isPeak = hours[val.toInt()] == '12';
                                        return Padding(padding: const EdgeInsets.only(top: 8), child: Text(hours[val.toInt()], style: TextStyle(fontSize: 10, color: isPeak ? Colors.white : Colors.grey, fontWeight: isPeak ? FontWeight.bold : FontWeight.normal, fontFamily: 'monospace')));
                                     }
                                     return const Text('');
                                  }
                               )
                            ),
                            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                         ),
                         gridData: const FlGridData(show: false),
                         borderData: FlBorderData(show: false),
                      )
                   )
                ),
              ],
            ),
          )
        ],
      );
  }

  BarChartGroupData _makeBarData(int x, double y, Color color) {
     return BarChartGroupData(
        x: x,
        barRods: [BarChartRodData(toY: y, color: color, width: 30, borderRadius: const BorderRadius.only(topLeft: Radius.circular(2), topRight: Radius.circular(2)))]
     );
  }

  Widget _buildAiInsightCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF7F0DF2).withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF7F0DF2).withOpacity(0.4)),
        boxShadow: [BoxShadow(color: const Color(0xFF7F0DF2).withOpacity(0.3), blurRadius: 15)],
      ),
      child: Row(
        children: [
          const Icon(Icons.psychology, color: Color(0xFF7F0DF2)),
          const SizedBox(width: 12),
          Expanded(
            child: RichText(
              text: const TextSpan(
                style: TextStyle(color: Colors.white, fontSize: 14),
                children: [
                  TextSpan(text: "AI Insight: ", style: TextStyle(color: Color(0xFFE0C4FD), fontWeight: FontWeight.bold)),
                  TextSpan(text: "e-Rupee users repeat 65% — suggest nudges"),
                ]
              )
            )
          )
        ],
      ),
    );
  }

  Widget _buildInvoiceFinancingWidget(BuildContext context) {
     return Container(
         decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(colors: [Colors.orange.shade800, Colors.deepOrange.shade600])
         ),
         padding: const EdgeInsets.all(24),
         child: Row(
            children: [
               Expanded(
                  child: Column(
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                        const Text("Advance Offer", style: TextStyle(color: Colors.white70)),
                        const SizedBox(height: 8),
                        const Text("₹1,20,000 Next-Day", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text("Backed by ₹1.5L in Verifiable CBDC Invoices", style: TextStyle(color: Colors.amber.shade200, fontSize: 12)),
                     ],
                  )
               ),
               ElevatedButton(
                  onPressed: () {}, 
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.deepOrange.shade900, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  child: const Text("Liquidate", style: TextStyle(fontWeight: FontWeight.bold))
               )
            ],
         )
     );
  }

  Widget _buildLedgerTable(BuildContext context) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 4, height: 20, decoration: BoxDecoration(color: Colors.teal.shade400, borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 8),
              const Text("Recent e-Rupee Inflows", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          _buildLedgerItem(Icons.arrow_downward, Colors.teal, "Wholesale Supplier Pay...", "Programmable Condition: Stock", "+₹24,500", "Just now"),
          const SizedBox(height: 12),
          _buildLedgerItem(Icons.storefront, Colors.purple, "Local Merchant Credit", "Programmable Condition: Geo-fence", "+₹12,000", "2h ago"),
          const SizedBox(height: 12),
          _buildLedgerItem(Icons.qr_code_2, Colors.blue, "Counter Settlement", "Direct Transfer", "+₹8,250", "5h ago"),
        ],
      );
  }

  Widget _buildLedgerItem(IconData icon, MaterialColor color, String title, String subtitle, String amount, String time) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2A1B3D).withOpacity(0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.transparent),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: color.shade400.withOpacity(0.2), shape: BoxShape.circle, border: Border.all(color: color.shade500.withOpacity(0.3))),
            child: Icon(icon, color: color.shade400, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(amount, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(time, style: const TextStyle(color: Colors.grey, fontSize: 10)),
            ],
          )
        ],
      ),
    );
  }
}
