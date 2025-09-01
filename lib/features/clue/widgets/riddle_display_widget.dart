// lib/features/clue/widgets/riddle_display_widget.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

import '../../../data/models/clue.dart';
import '../../../data/models/hunt.dart'; // New import for GeofenceTrigger

class RiddleDisplayWidget extends StatelessWidget {
  final Clue clue;
  final TextEditingController answerController;
  final String? errorMessage;
  final Function({String? userAnswer, bool? isPatternCorrect}) onCheckAnswer;
  final VoidCallback onStartGpsNavigation;
  final VoidCallback onStartPathDirectionNavigation;
  final Function(int) onMakeDecision;
  final Set<String> triggeredGeofenceIds; // New
  final List<GeofenceTrigger> allGeofenceTriggers; // New

  const RiddleDisplayWidget({
    super.key,
    required this.clue,
    required this.answerController,
    this.errorMessage,
    required this.onCheckAnswer,
    required this.onStartGpsNavigation,
    required this.onStartPathDirectionNavigation,
    required this.onMakeDecision,
    required this.triggeredGeofenceIds, // New
    required this.allGeofenceTriggers, // New
  });

  @override
  Widget build(BuildContext context) {
    debugPrint('RiddleDisplayWidget: Clue RiddleType: ${clue.riddleType}');
    switch (clue.riddleType) {
      case RiddleType.pathDirection:
        return _buildPathDirectionPrompt(context);
      case RiddleType.gps:
        return _buildGpsRiddlePrompt(context);
      case RiddleType.gpsTrigger:
        return _buildGpsTriggerPrompt(context);
      case RiddleType.multipleChoice:
        return _buildTextualRiddleWidget(context, isMultipleChoice: true);
      case RiddleType.decision:
        return _buildDecisionRiddleWidget(context);
      
      case RiddleType.text:
      default:
        return _buildTextualRiddleWidget(context, isMultipleChoice: false);
    }
  }

  Widget _buildGpsTriggerPrompt(BuildContext context) {
    return Column(
      children: [
        if (clue.question != null && clue.question!.isNotEmpty)
          MarkdownBody(
            data: clue.question!,
            styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
              p: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
              textAlign: WrapAlignment.center,
            ),
          ),
        const SizedBox(height: 24),
        const Icon(Icons.location_searching, size: 80, color: Colors.amber),
        const SizedBox(height: 16),
        Text(
          "BEGIB DICH ZUM ZIELORT, UM FORTZUFAHREN",
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.amber,
                fontFamily: 'SpecialElite',
              ),
        ),
      ],
    );
  }

  Widget _buildPathDirectionPrompt(BuildContext context) {
    return Column(
      children: [
        MarkdownBody(
          data: clue.question!,
          styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
            p: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            textAlign: WrapAlignment.center,
          ),
        ),
        const SizedBox(height: 24),
        GestureDetector(
          onTap: onStartPathDirectionNavigation,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.amber.withOpacity(0.2),
              border: Border.all(color: Colors.amber, width: 2),
            ),
            child: const Icon(Icons.explore_outlined, color: Colors.amber, size: 60),
          ),
        ),
      ],
    );
  }

  Widget _buildDecisionRiddleWidget(BuildContext context) {
    return Column(
      children: [
        MarkdownBody(
          data: clue.question!,
          styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
            p: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            textAlign: WrapAlignment.center,
          ),
        ),
        const SizedBox(height: 24),
        ...List.generate(clue.options?.length ?? 0, (index) {
          final optionText = clue.options![index];
          if (optionText.trim().isEmpty) {
            return const SizedBox.shrink();
          }
          return Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(vertical: 4.0),
            child: ElevatedButton(
              onPressed: () => onMakeDecision(index),
              child: Text(optionText, style: const TextStyle(fontSize: 16)),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildGpsRiddlePrompt(BuildContext context) {
    return Column(
      children: [
        MarkdownBody(
          data: clue.question!,
          styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
            p: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            textAlign: WrapAlignment.center,
          ),
        ),
        const SizedBox(height: 24),
        GestureDetector(
          onTap: onStartGpsNavigation,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.amber.withOpacity(0.2),
              border: Border.all(color: Colors.amber, width: 2),
            ),
            child: const Icon(Icons.gps_fixed, color: Colors.amber, size: 60),
          ),
        ),
      ],
    );
  }

  Widget _buildTextualRiddleWidget(BuildContext context, {required bool isMultipleChoice}) {
    return Column(
      children: [
        MarkdownBody(
          data: clue.question!,
          styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
            p: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            textAlign: WrapAlignment.center,
          ),
        ),
        const SizedBox(height: 16),
        isMultipleChoice
            ? _buildMultipleChoiceOptions()
            : _buildTextAnswerField(),
        if (errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: Text(errorMessage!, style: const TextStyle(color: Colors.redAccent, fontSize: 16)),
          ),
        _buildGeofenceHints(),
      ],
    );
  }

  Widget _buildGeofenceHints() {
    final triggeredGeofences = allGeofenceTriggers
        .where((trigger) => triggeredGeofenceIds.contains(trigger.id))
        .toList();

    if (triggeredGeofences.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ausgelöste Geofences:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white70),
          ),
          const SizedBox(height: 8),
          ...triggeredGeofences.map((trigger) => Padding(
            padding: const EdgeInsets.only(bottom: 4.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(_getMediaIcon(trigger.mediaType ?? ''), size: 18, color: Colors.amber),
                const SizedBox(width: 8),
                Expanded(child: Text('${trigger.mediaType ?? 'Info'}: ${trigger.message}', style: const TextStyle(fontSize: 14, color: Colors.white70))),
              ],
            ),
          )),
        ],
      ),
    );
  }

  IconData _getMediaIcon(String mediaType) {
    switch (mediaType) {
      case 'image':
        return Icons.image;
      case 'video':
        return Icons.videocam;
      case 'audio':
        return Icons.audiotrack;
      default:
        return Icons.info_outline;
    }
  }

  Widget _buildMultipleChoiceOptions() {
    final validOptions = (clue.options ?? []).where((option) => option.isNotEmpty).toList();

    return Column(
      children: validOptions.map((option) {
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 4.0),
          child: ElevatedButton(
            onPressed: () => onCheckAnswer(userAnswer: option),
            child: Text(option, style: const TextStyle(fontSize: 16)),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTextAnswerField() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: answerController,
            keyboardType: TextInputType.text,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(hintText: 'Antwort...'),
            onSubmitted: (_) => onCheckAnswer(),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
            ],
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filled(
          style: IconButton.styleFrom(backgroundColor: Colors.amber),
          icon: const Icon(Icons.send, color: Colors.black),
          onPressed: () => onCheckAnswer(),
        ),
      ],
    );
  }
}
