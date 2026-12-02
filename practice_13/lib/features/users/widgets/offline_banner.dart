import 'package:flutter/material.dart';

class OfflineBanner extends StatelessWidget {
 const OfflineBanner({super.key, required this.onRetry});
 final VoidCallback? onRetry;
 @override Widget build(BuildContext context) => MaterialBanner(
                      content: const Text('Saved data · no connection'),
                      actions: [
                        TextButton(
                          onPressed: onRetry,
                          child: const Text('Retry'),
                        ),
                      ],
                    );
}
