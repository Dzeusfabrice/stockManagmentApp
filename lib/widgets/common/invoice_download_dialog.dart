import 'package:basilo_store/config/theme.dart';
import 'package:flutter/material.dart';

class InvoiceDownloadDialog extends StatefulWidget {
  final Future<bool> downloadFuture;
  final String invoiceFileName;
  final VoidCallback onComplete;
  final VoidCallback? onError;

  const InvoiceDownloadDialog({
    super.key,
    required this.downloadFuture,
    required this.invoiceFileName,
    required this.onComplete,
    this.onError,
  });

  @override
  State<InvoiceDownloadDialog> createState() => _InvoiceDownloadDialogState();

  static Future<bool?> show({
    required BuildContext context,
    required Future<bool> downloadFuture,
    required String invoiceFileName,
    required VoidCallback onComplete,
    VoidCallback? onError,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => InvoiceDownloadDialog(
            downloadFuture: downloadFuture,
            invoiceFileName: invoiceFileName,
            onComplete: onComplete,
            onError: onError,
          ),
    );
  }
}

class _InvoiceDownloadDialogState extends State<InvoiceDownloadDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _rotationAnimation;
  bool _isDownloading = true;
  bool _isSuccess = false;
  String _statusMessage = 'Téléchargement en cours...';

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    _rotationAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.linear),
    );

    _startDownload();
  }

  Future<void> _startDownload() async {
    try {
      final success = await widget.downloadFuture;
      if (mounted) {
        setState(() {
          _isDownloading = false;
          _isSuccess = success;
          _statusMessage =
              success
                  ? 'Facture téléchargée avec succès'
                  : 'Erreur lors du téléchargement';
        });

        if (success) {
          _animationController.stop();
          await Future.delayed(const Duration(milliseconds: 500));
          if (mounted) {
            Navigator.of(context).pop(true);
            widget.onComplete();
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isDownloading = false;
          _isSuccess = false;
          _statusMessage = 'Une erreur s\'est produite';
        });
        widget.onError?.call();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animated loader or success icon
            SizedBox(
              width: 80,
              height: 80,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Rotating circle background
                  if (_isDownloading)
                    AnimatedBuilder(
                      animation: _rotationAnimation,
                      builder: (context, child) {
                        return Transform.rotate(
                          angle: _rotationAnimation.value * 2 * 3.14159,
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Theme.of(
                                  context,
                                ).primaryColor.withOpacity(0.2),
                                width: 3,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  // Inner rotating circle
                  if (_isDownloading)
                    AnimatedBuilder(
                      animation: _rotationAnimation,
                      builder: (context, child) {
                        return Transform.rotate(
                          angle: _rotationAnimation.value * 2 * 3.14159,
                          child: Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(40),
                              border: Border(
                                top: BorderSide(
                                  color: Theme.of(context).primaryColor,
                                  width: 4,
                                ),
                                right: BorderSide(
                                  color: Theme.of(
                                    context,
                                  ).primaryColor.withOpacity(0.3),
                                  width: 4,
                                ),
                                bottom: BorderSide(
                                  color: Theme.of(
                                    context,
                                  ).primaryColor.withOpacity(0.1),
                                  width: 4,
                                ),
                                left: BorderSide(
                                  color: Theme.of(
                                    context,
                                  ).primaryColor.withOpacity(0.1),
                                  width: 4,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  // Success icon
                  if (!_isDownloading && _isSuccess)
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF10B981).withOpacity(0.1),
                      ),
                      child: const Icon(
                        Icons.check_circle_rounded,
                        color: Color(0xFF10B981),
                        size: 50,
                      ),
                    ),
                  // Error icon
                  if (!_isDownloading && !_isSuccess)
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFEF4444).withOpacity(0.1),
                      ),
                      child: const Icon(
                        Icons.error_outline_rounded,
                        color: Color(0xFFEF4444),
                        size: 50,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Status message
            Text(
              _statusMessage,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            // File name
            Text(
              widget.invoiceFileName,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).hintColor,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (!_isDownloading) ...[
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(_isSuccess);
                    if (!_isSuccess) {
                      widget.onError?.call();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    backgroundColor:
                        _isSuccess
                            ? const Color(0xFF10B981)
                            : Theme.of(context).primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    _isSuccess ? 'Fermer' : 'Réessayer',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
