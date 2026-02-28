import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:rupee_forge/screens/insights/audit_pdf_generator.dart';
import 'package:rupee_forge/screens/widgets/cfo_chatbot_bubble.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF191022),
      body: Stack(
        children: [
           SingleChildScrollView(
             padding: const EdgeInsets.only(bottom: 100.0),
             child: Column(
               crossAxisAlignment: CrossAxisAlignment.stretch,
               children: [
                  _buildHeader(context),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 16),
                        const Text("Spending Analysis", style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.5)),
                        const SizedBox(height: 16),
                        _buildAuditPdfBtn(context),
                        const SizedBox(height: 24),
                        _buildTotalSpendRow(),
                        const SizedBox(height: 24),
                        _buildWeeklyLineChart(context),
                        const SizedBox(height: 32),
                        _buildProgrammableLimitsRow(context),
                        const SizedBox(height: 32),
                        const Text("Security Alerts", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                        const SizedBox(height: 16),
                        _buildAnomalyFlags(context),
                        const SizedBox(height: 32),
                      ],
                    ),
                  )
               ],
             ),
           ),
           
           const Positioned(
              right: 16,
              bottom: 16,
              child: CfoChatbotBubble()
           )
        ],
      )
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 48, left: 16, right: 16, bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F5F8).withOpacity(0.0), 
        border: Border(bottom: BorderSide(color: const Color(0xFF7F0DF2).withOpacity(0.1)))
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
          const Text("AI Insights", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          IconButton(icon: const Icon(Icons.calendar_today, color: Colors.white), onPressed: () {}),
        ],
      ),
    );
  }

  Widget _buildAuditPdfBtn(BuildContext context) {
    return InkWell(
      onTap: () {
         AuditPdfGenerator.generateAndSharePdf();
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF7F0DF2).withOpacity(0.1),
          border: Border.all(color: const Color(0xFF7F0DF2).withOpacity(0.2)),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
             Row(
               children: [
                 Icon(Icons.picture_as_pdf, color: Color(0xFF7F0DF2)),
                 SizedBox(width: 12),
                 Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Text("Generate Audit PDF", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                     Text("Includes GST & tax reconciliation notes", style: TextStyle(color: Colors.white54, fontSize: 10, fontStyle: FontStyle.italic)),
                   ],
                 )
               ],
             ),
             Icon(Icons.chevron_right, color: Color(0xFF7F0DF2))
          ],
        ),
      ),
    );
  }

  Widget _buildTotalSpendRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Total Spend (e₹)", style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Text("₹12,450", style: TextStyle(color: Color(0xFFE0C4FD), fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: -1)),
          ],
        ),
        const SizedBox(width: 12),
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(color: Colors.green.shade500.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.trending_up, color: Colors.green.shade400, size: 14),
              const SizedBox(width: 4),
              Text("+12%", style: TextStyle(color: Colors.green.shade400, fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildWeeklyLineChart(BuildContext context) {
      return Container(
         height: 300,
         padding: const EdgeInsets.all(20),
         decoration: BoxDecoration(
           color: const Color(0xFF261834),
           borderRadius: BorderRadius.circular(20),
           border: Border.all(color: const Color(0xFF7F0DF2).withOpacity(0.1)),
         ),
         child: Column(
           children: [
             Row(
               mainAxisAlignment: MainAxisAlignment.spaceBetween,
               children: [
                 const Text("Weekly Activity", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                 Container(
                   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                   decoration: BoxDecoration(color: const Color(0xFF7F0DF2).withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
                   child: const Text("Filter", style: TextStyle(color: Color(0xFF7F0DF2), fontSize: 10, fontWeight: FontWeight.bold)),
                 )
               ],
             ),
             const SizedBox(height: 24),
             Expanded(
               child: LineChart(
                 LineChartData(
                    gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: 3000, getDrawingHorizontalLine: (val) => FlLine(color: Colors.white.withOpacity(0.05), strokeWidth: 1, dashArray: [4, 4])),
                    titlesData: FlTitlesData(
                       show: true,
                       rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                       topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                       leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                       bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                             showTitles: true,
                             reservedSize: 30,
                             interval: 1,
                             getTitlesWidget: (value, meta) {
                                const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                                if (value.toInt() >= 0 && value.toInt() < days.length) {
                                   return Text(days[value.toInt()], style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.w500));
                                }
                                return const Text('');
                             }
                          )
                       )
                    ),
                    borderData: FlBorderData(show: false),
                    minX: 0, maxX: 6, minY: 0, maxY: 10000,
                    lineBarsData: [
                       LineChartBarData(
                          spots: const [
                             FlSpot(0, 1500),
                             FlSpot(1, 4200),
                             FlSpot(2, 800),
                             FlSpot(3, 3100),
                             FlSpot(4, 9500),
                             FlSpot(5, 2000),
                             FlSpot(6, 1100),
                          ],
                          isCurved: true,
                          color: const Color(0xFF9F4DFF),
                          barWidth: 3,
                          isStrokeCapRound: true,
                          dotData: FlDotData(show: true, getDotPainter: (spot, percent, barData, index) {
                            return FlDotCirclePainter(radius: 4, color: const Color(0xFF261834), strokeWidth: 2, strokeColor: const Color(0xFF7F0DF2));
                          }),
                          belowBarData: BarAreaData(
                             show: true,
                             gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFF7F0DF2).withOpacity(0.4), const Color(0xFF7F0DF2).withOpacity(0.0)])
                          )
                       )
                    ]
                 )
               )
             )
           ],
         )
      );
  }

  Widget _buildProgrammableLimitsRow(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("Programmable Limits", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            TextButton(onPressed: () {}, child: const Text("See All", style: TextStyle(color: Color(0xFF7F0DF2), fontWeight: FontWeight.w500, fontSize: 12))),
          ],
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
               _buildLimitCardLocked(Icons.trending_down, "Volatility Down", "Credit Perk Unlocked!"),
               const SizedBox(width: 16),
               _buildLimitCardProg(Icons.restaurant, Colors.orange, "Food & Dining", "₹4,200", 0.70),
               const SizedBox(width: 16),
               _buildLimitCardProg(Icons.directions_car, Colors.blue, "Travel", "₹1,850", 0.45),
               const SizedBox(width: 16),
               _buildLimitCardProg(Icons.shopping_bag, Colors.purple, "Shopping", "₹6,400", 0.85),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildLimitCardLocked(IconData icon, String title, String subtitle) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF261834),
        border: Border.all(color: const Color(0xFF7F0DF2).withOpacity(0.3)),
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(colors: [const Color(0xFF7F0DF2).withOpacity(0.2), const Color(0xFF7F0DF2).withOpacity(0.05)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: 40, height: 40, decoration: BoxDecoration(color: const Color(0xFF7F0DF2).withOpacity(0.2), shape: BoxShape.circle), child: Icon(icon, color: const Color(0xFF7F0DF2))),
          const SizedBox(height: 12),
          Text(title, style: TextStyle(color: Colors.purple.shade300, fontSize: 14, fontWeight: FontWeight.bold)),
          Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 11)),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(color: const Color(0xFF7F0DF2), borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: const Color(0xFF7F0DF2).withOpacity(0.2), blurRadius: 10)]),
            alignment: Alignment.center,
            child: const Text("Unlock 0.5% cut", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  Widget _buildLimitCardProg(IconData icon, MaterialColor color, String title, String amount, double prog) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF261834),
        border: Border.all(color: const Color(0xFF7F0DF2).withOpacity(0.1)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: 40, height: 40, decoration: BoxDecoration(color: color.shade500.withOpacity(0.2), shape: BoxShape.circle), child: Icon(icon, color: color.shade500)),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(color: Colors.white54, fontSize: 14, fontWeight: FontWeight.w500)),
          Text(amount, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          LinearProgressIndicator(value: prog, backgroundColor: Colors.white.withOpacity(0.1), color: color.shade500, minHeight: 6, borderRadius: BorderRadius.circular(3)),
          const SizedBox(height: 8),
          Align(alignment: Alignment.centerRight, child: Text("${(prog*100).truncate()}% used", style: const TextStyle(color: Colors.white54, fontSize: 10))),
        ],
      ),
    );
  }

  Widget _buildAnomalyFlags(BuildContext context) {
      return Column(
         children: [
            _anomalyCard(context, "Anomaly Detected", "Unusual transaction volume detected on Saturday at 2:30 AM. This deviates from your programmed e-Rupee rules.", Icons.warning, Colors.redAccent),
         ],
      );
  }

  Widget _anomalyCard(BuildContext context, String title, String body, IconData icon, Color color) {
     return Container(
        decoration: BoxDecoration(
          color: const Color(0xFF261834),
          border: Border.all(color: Colors.red.shade500.withOpacity(0.3)),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
           padding: const EdgeInsets.all(20),
           child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 Row(
                   children: [
                     Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.red.shade500, borderRadius: BorderRadius.circular(4)), child: const Row(children: [Icon(Icons.warning, color: Colors.white, size: 14), SizedBox(width: 4), Text("High Priority", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))])),
                   ],
                 ),
                 const SizedBox(height: 16),
                 Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                 const SizedBox(height: 4),
                 Text(body, style: const TextStyle(color: Colors.white54, fontSize: 14, height: 1.5)),
                 const SizedBox(height: 16),
                 Row(
                   children: [
                     Expanded(child: ElevatedButton(onPressed: (){}, style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade500, foregroundColor: Colors.white), child: const Text("Block"))),
                     const SizedBox(width: 12),
                     Expanded(child: OutlinedButton(onPressed: (){}, style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: BorderSide(color: Colors.white.withOpacity(0.2))), child: const Text("Review"))),
                   ],
                 )
              ],
           )
        ),
     );
  }
}
