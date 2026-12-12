import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/ai_constants.dart';
import '../../view_models/chat_view_model.dart';
import '../theme/app_visual_tokens.dart';
import '../widgets/spatial_glass.dart';
import 'widgets/chat_bubble.dart';

class ChatView extends GetView<ChatViewModel> {
  const ChatView({super.key});

  void _showImageSourceSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Take a photo'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  controller.pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choose from gallery'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  controller.pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppSpatialTokens.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('AI Test Chatbot'),
            Obx(() {
              final model = controller.activeModel.value;
              final failover = controller.isFailoverActive.value;
              return Text(
                '${failover ? AiConstants.failoverModelLabel : AiConstants.selectedModelLabel}: $model',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: failover ? tokens.gold : tokens.textSecondary,
                ),
              );
            }),
          ],
        ),
        actions: [
          Obx(() {
            final selectedModel = controller.selectedModel.value;
            return PopupMenuButton<String>(
              tooltip: 'Choose AI model',
              icon: const Icon(Icons.memory_outlined),
              enabled:
                  !controller.isLoading.value &&
                  !controller.isHistoryLoading.value,
              onSelected: controller.selectModel,
              itemBuilder: (context) => controller.availableModels.map((
                modelName,
              ) {
                final isSelected = modelName == selectedModel;
                return PopupMenuItem<String>(
                  value: modelName,
                  child: Row(
                    children: [
                      Icon(
                        isSelected ? Icons.check_circle : Icons.circle_outlined,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(modelName),
                    ],
                  ),
                );
              }).toList(),
            );
          }),
          IconButton(
            onPressed: controller.clearChat,
            tooltip: 'Clear chat',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SpatialBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SelectionArea(
                  child: Obx(() {
                    if (controller.isHistoryLoading.value) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (controller.messages.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.section),
                          child: Text(
                            'Send text, attach an image, or record voice to test Firebase AI Logic.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: tokens.textSecondary,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      controller: controller.scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.lg,
                      ),
                      itemCount: controller.messages.length,
                      itemBuilder: (context, index) {
                        final message = controller.messages[index];
                        return ChatBubble(
                          key: ValueKey(message.id),
                          message: message,
                          streamingMessageId: controller.streamingMessageId,
                          streamingText: controller.streamingText,
                        );
                      },
                    );
                  }),
                ),
              ),
              Obx(() {
                if (!controller.isLoading.value) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        controller.isVoiceRequest.value
                            ? 'Processing voice message...'
                            : controller.isImageRequest.value
                            ? 'Analyzing image...'
                            : 'Streaming response...',
                        style: TextStyle(color: tokens.textSecondary),
                      ),
                    ],
                  ),
                );
              }),
              Obx(() {
                if (!controller.isRecording.value) {
                  return const SizedBox.shrink();
                }
                return Container(
                  width: double.infinity,
                  color: tokens.error.withValues(alpha: 0.16),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.mic, size: 18, color: tokens.error),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'Recording voice... Tap stop to send.',
                        style: TextStyle(
                          color: tokens.error,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              Obx(() {
                final imageBytes = controller.selectedImageBytes.value;
                if (imageBytes == null) {
                  return const SizedBox.shrink();
                }
                return Container(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.memory(
                          imageBytes,
                          height: 76,
                          width: 76,
                          fit: BoxFit.cover,
                          cacheWidth: 160,
                        ),
                      ),
                      Positioned(
                        top: -8,
                        right: -8,
                        child: IconButton.filled(
                          onPressed: controller.clearSelectedImage,
                          icon: const Icon(Icons.close, size: 16),
                          constraints: const BoxConstraints.tightFor(
                            width: 24,
                            height: 24,
                          ),
                          padding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                child: GlassSurface(
                  useBlur: true,
                  borderRadius: AppRadii.glass,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      Obx(() {
                        final disabled =
                            controller.isLoading.value ||
                            controller.isRecording.value;
                        return IconButton(
                          onPressed: disabled
                              ? null
                              : () => _showImageSourceSheet(context),
                          tooltip: 'Attach image',
                          icon: const Icon(Icons.add_photo_alternate_outlined),
                        );
                      }),
                      Expanded(
                        child: TextField(
                          controller: controller.textController,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => controller.sendMessage(),
                          decoration: const InputDecoration(
                            hintText: 'Ask, attach image, or speak...',
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Obx(() {
                        final recording = controller.isRecording.value;
                        return IconButton(
                          onPressed: controller.isLoading.value
                              ? null
                              : controller.toggleRecording,
                          tooltip: recording
                              ? 'Stop & send voice'
                              : 'Record voice',
                          color: recording ? tokens.error : null,
                          icon: Icon(recording ? Icons.stop_circle : Icons.mic),
                        );
                      }),
                      Obx(() {
                        final disabled =
                            controller.isLoading.value ||
                            controller.isRecording.value;
                        return IconButton.filled(
                          onPressed: disabled ? null : controller.sendMessage,
                          icon: const Icon(Icons.send),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
