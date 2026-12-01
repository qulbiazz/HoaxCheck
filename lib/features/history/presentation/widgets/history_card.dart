import 'package:flutter/material.dart';
import '../../../../../app/theme.dart';
import '../../../detection/presentation/pages/analysis_detail_page.dart';

class HistoryCard extends StatelessWidget {
  final String? id;
  final bool isHoax;
  final String confidence;
  final String time;
  final String text;
  final String analysisType;
  final String source;
  final VoidCallback? onDelete;

  const HistoryCard({
    super.key,
    this.id,
    required this.isHoax,
    required this.confidence,
    required this.time,
    required this.text,
    required this.analysisType,
    required this.source,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color statusColor = isHoax ? AppColors.danger : AppColors.primary;
    final IconData statusIcon = isHoax ? Icons.warning_amber_rounded : Icons.check_circle;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppDarkColors.surface : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x08000000), blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              final parsedConfidence =
                  int.tryParse(confidence.replaceAll('%', '').trim()) ?? 85;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AnalysisDetailPage(
                    text: text,
                    classification: analysisType.isNotEmpty
                        ? analysisType
                        : (isHoax ? "Terindikasi Hoaks" : "Informasi Valid"),
                    confidence: parsedConfidence,
                    isHoax: isHoax,
                    indicators: isHoax
                        ? const [
                            "Karakteristik teks berita tidak terverifikasi",
                            "Pola pesan berantai terdeteksi",
                          ]
                        : const [
                            "Struktur teks informatif dan objektif",
                            "Tidak terdeteksi unsur fabrikasi informasi",
                          ],
                  ),
                ),
              );
            },
            child: Container(
              decoration: BoxDecoration(border: Border(left: BorderSide(color: statusColor, width: 4))),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(statusIcon, color: statusColor, size: 12),
                                  const SizedBox(width: 4),
                                  Text(isHoax ? "Terindikasi Hoaks" : "Valid", style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF1E3A5F) : const Color(0xFFE0E7FF),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                "$confidence Keyakinan",
                                style: TextStyle(
                                  color: isDark ? const Color(0xFF93C5FD) : const Color(0xFF3730A3),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(time, style: const TextStyle(color: AppColors.neutral, fontSize: 10)),
                          if (onDelete != null) ...[
                            const SizedBox(width: 6),
                            InkWell(
                              onTap: onDelete,
                              borderRadius: BorderRadius.circular(12),
                              child: const Padding(
                                padding: EdgeInsets.all(2),
                                child: Icon(
                                  Icons.delete_outline,
                                  size: 15,
                                  color: Color(0xFF94A3B8),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    text, 
                    style: TextStyle(
                      color: isDark ? AppDarkColors.textPrimary : AppColors.inverted, 
                      fontSize: 13, 
                      height: 1.4, 
                      fontWeight: FontWeight.w500,
                    ), 
                    maxLines: 2, 
                    overflow: TextOverflow.ellipsis
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Icon(isHoax ? Icons.troubleshoot : Icons.verified_user_outlined, size: 12, color: statusColor),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                analysisType, 
                                style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 6), 
                              child: Text("•", style: TextStyle(color: AppColors.neutral, fontSize: 10))
                            ),
                            Flexible(
                              child: Text(
                                source, 
                                style: const TextStyle(color: AppColors.neutral, fontSize: 10),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.chevron_right, size: 16, color: AppColors.neutral),
                    ],
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}