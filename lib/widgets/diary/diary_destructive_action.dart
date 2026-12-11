import 'package:mi_ascolto/app_locale.dart';
import 'package:flutter/material.dart';

const diaryDestructiveColor = Color(0xFFA6292D);

Future<bool> confirmDiaryDestructiveAction(
  BuildContext context, {
  required String title,
  required String message,
  required String actionLabel,
}) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(context.tr('Annulla')),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          style: TextButton.styleFrom(foregroundColor: diaryDestructiveColor),
          child: Text(actionLabel),
        ),
      ],
    ),
  );
  return answer == true;
}
