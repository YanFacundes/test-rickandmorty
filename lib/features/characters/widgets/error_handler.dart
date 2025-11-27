import 'package:flutter/material.dart';
import 'package:rickandmortyapi/features/characters/presentation/cubit/cubit_character.dart';
import 'package:rickandmortyapi/features/characters/presentation/pages/page_favorites.dart';

class ErrorHandler {
  static void showErrorSnackBar(
    BuildContext context,
    CharaterErrorState errorState,
  ) {
    final messenger = ScaffoldMessenger.of(context);
    
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              _getErrorIcon(errorState.errorType),
              color: Colors.white,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                "Erro de conexão",
                style: TextStyle(fontSize: 14),
              ),
            ),
          ],
        ),
        backgroundColor: _getErrorColor(errorState.errorType),
        duration: Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        action: errorState.hasOfflineData
            ? SnackBarAction(
                label: 'Ver Favoritos',
                textColor: Colors.white,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => PageFavorites(),
                    ),
                  );
                },
              )
            : null,
      ),
    );
  }

  static IconData _getErrorIcon(ErrorType type) {
    switch (type) {
      case ErrorType.network:
        return Icons.wifi_off;
      case ErrorType.storage:
        return Icons.storage;
      case ErrorType.noData:
        return Icons.inbox;
      default:
        return Icons.error_outline;
    }
  }

  static Color _getErrorColor(ErrorType type) {
    switch (type) {
      case ErrorType.network:
        return Colors.orange.shade700;
      case ErrorType.storage:
        return Colors.red.shade700;
      case ErrorType.noData:
        return Colors.blue.shade700;
      default:
        return Colors.red.shade800;
    }
  }
}