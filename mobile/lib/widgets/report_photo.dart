import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../services/auth_service.dart';

class ReportPhoto extends StatelessWidget {
  final int reportId;
  final String? photoUrl;
  final double height;

  const ReportPhoto({
    super.key,
    required this.reportId,
    required this.photoUrl,
    this.height = 190,
  });

  @override
  Widget build(BuildContext context) {
    if (photoUrl == null || photoUrl!.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    final token = AuthService.accessToken;
    if (token == null || token.isEmpty) {
      return _message('Log in to view this report photo.');
    }

    final imageUri = Uri.parse(
      '${ApiConfig.baseUrl}/reports/$reportId/photo',
    ).replace(queryParameters: {'v': photoUrl});

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        imageUri.toString(),
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        headers: {'Authorization': 'Bearer $token'},
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;

          return SizedBox(
            height: height,
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return _message('Could not load this report photo.');
        },
      ),
    );
  }

  Widget _message(String message) {
    return Container(
      height: 64,
      width: double.infinity,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF263449),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(12),
      child: Text(
        message,
        style: const TextStyle(color: Colors.white60, fontSize: 12),
        textAlign: TextAlign.center,
      ),
    );
  }
}
