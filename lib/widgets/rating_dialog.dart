import 'package:flutter/material.dart';
import '../database/db_helper.dart';

/// Dialog/Sheet untuk memberikan rating & ulasan (1-5 bintang) kepada Pekerja
class RatingDialog extends StatefulWidget {
  final String taskId;
  final String taskTitle;
  final String workerName;
  final String workerPhone;
  final VoidCallback? onRatingSubmitted;

  const RatingDialog({
    super.key,
    required this.taskId,
    required this.taskTitle,
    required this.workerName,
    required this.workerPhone,
    this.onRatingSubmitted,
  });

  /// Helper static method untuk mudah memunculkan dialog rating
  static Future<void> show(
    BuildContext context, {
    required String taskId,
    required String taskTitle,
    required String workerName,
    required String workerPhone,
    VoidCallback? onRatingSubmitted,
  }) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => RatingDialog(
        taskId: taskId,
        taskTitle: taskTitle,
        workerName: workerName,
        workerPhone: workerPhone,
        onRatingSubmitted: onRatingSubmitted,
      ),
    );
  }

  @override
  State<RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends State<RatingDialog> {
  int _rating = 5;
  final TextEditingController _commentCtrl = TextEditingController();
  bool _isSubmitting = false;

  static const Color _orange = Color(0xFFEA580C);

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitRating() async {
    if (_rating < 1) return;

    setState(() => _isSubmitting = true);

    try {
      final normPhone = DbHelper.normalizePhone(widget.workerPhone);
      await DbHelper().saveRating(
        workerPhone: normPhone.isNotEmpty ? normPhone : widget.workerPhone,
        rating: _rating,
        taskId: widget.taskId,
        comment: _commentCtrl.text.trim(),
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.star_rounded, color: Colors.amber),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Terima kasih! Rating $_rating bintang telah terkirim untuk ${widget.workerName}.',
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFF16A34A),
            duration: const Duration(seconds: 3),
          ),
        );
        widget.onRatingSubmitted?.call();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan rating: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 8,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.stars_rounded,
                  color: Color(0xFFD97706),
                  size: 44,
                ),
              ),
              const SizedBox(height: 16),

              // Title
              const Text(
                'Pekerjaan Selesai!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Pekerjaan "${widget.taskTitle}" telah diselesaikan oleh ${widget.workerName}.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 20),

              const Divider(),
              const SizedBox(height: 12),

              const Text(
                'Beri Penilaian untuk Pekerja',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF334155),
                ),
              ),
              const SizedBox(height: 12),

              // 5 Star Picker
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  final starIndex = index + 1;
                  final isSelected = starIndex <= _rating;
                  return IconButton(
                    onPressed: () {
                      setState(() => _rating = starIndex);
                    },
                    iconSize: 36,
                    splashRadius: 24,
                    icon: Icon(
                      isSelected
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: isSelected ? Colors.amber : Colors.grey.shade300,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 4),

              // Rating label text
              Text(
                _getRatingLabel(_rating),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Color(0xFFD97706),
                ),
              ),
              const SizedBox(height: 16),

              // Comment TextField
              TextField(
                controller: _commentCtrl,
                maxLines: 3,
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Tulis ulasan/pesan untuk pekerja (opsional)...',
                  hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  contentPadding: const EdgeInsets.all(12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                      ),
                      child: const Text(
                        'Nanti',
                        style: TextStyle(
                          color: Color(0xFF64748B),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _isSubmitting ? null : _submitRating,
                      icon: _isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send_rounded, size: 18),
                      label: Text(
                        _isSubmitting ? 'Mengirim...' : 'Kirim Rating',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _orange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getRatingLabel(int rating) {
    switch (rating) {
      case 1:
        return 'Sangat Buruk (1/5)';
      case 2:
        return 'Kurang Memuaskan (2/5)';
      case 3:
        return 'Cukup Baik (3/5)';
      case 4:
        return 'Sangat Baik (4/5)';
      case 5:
        return 'Sangat Memuaskan! (5/5)';
      default:
        return '';
    }
  }
}
