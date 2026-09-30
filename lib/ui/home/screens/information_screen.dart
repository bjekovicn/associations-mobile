import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '/core/gen/assets.gen.dart';
import '/ui/shared/common_button.dart';
import '/core/extensions/extensions.dart';
import '/ui/shared/common_text_field.dart';
import '/ui/home/state/feedback_cubit.dart';
import '/ui/home/state/feedback_state.dart';

class InformationScreen extends StatefulWidget {
  const InformationScreen({super.key});

  @override
  State<InformationScreen> createState() => _InformationScreenState();
}

class _InformationScreenState extends State<InformationScreen> {
  final _controller = TextEditingController();

  String get _trimmedComment => _controller.text.trim();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final trimmedComment = _trimmedComment;
    if (trimmedComment.isEmpty) return;

    context.read<FeedbackCubit>().sendGeneralFeedback(trimmedComment);
  }

  void _onFeedbackResult(BuildContext context, FeedbackState state) {
    if (state.status == FeedbackStatus.success) {
      _controller.clear();
      context.sm.showSnackBar(
        SnackBar(
          content: Text(context.l10n.successfullySent),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.nav.pop();
    } else if (state.status == FeedbackStatus.failure) {
      context.sm.showSnackBar(
        SnackBar(
          content: Text(context.l10n.errorSendingFeedback),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<FeedbackCubit, FeedbackState>(
      listenWhen: (_, current) => current.kind == FeedbackKind.general,
      listener: _onFeedbackResult,
      child: SafeArea(
        child: Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            elevation: 0,
            scrolledUnderElevation: 0,
            backgroundColor: Colors.transparent,
            leading: IconButton(
              onPressed: context.nav.pop,
              icon: const Icon(Icons.close),
              color: const Color(0xff371F41),
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            ),
          ),
          backgroundColor: Color(0xffead39d),
          body: Container(
            height: double.infinity,
            width: double.infinity,
            decoration: BoxDecoration(
              image: DecorationImage(
                fit: BoxFit.cover,
                image: AssetImage(Assets.images.background.path),
              ),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const SizedBox(height: 40),
                  Text(
                    context.l10n.shareYourOpinion,
                    textAlign: TextAlign.center,
                    style: context.textTheme.headlineSmall!.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    context.l10n.yourVoiceMatters,
                    textAlign: TextAlign.start,
                    style: context.textTheme.titleMedium!.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.bestExperience,
                    textAlign: TextAlign.center,
                    style: context.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    context.l10n.whatCanYouSuggest,
                    textAlign: TextAlign.center,
                    style: context.textTheme.titleMedium!.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.suggestionsExamples,
                    textAlign: TextAlign.center,
                    style: context.textTheme.bodyMedium!,
                  ),
                  const SizedBox(height: 30),
                  CommonTextField(
                    controller: _controller,
                    hintText: context.l10n.feedbackHint,
                  ),
                  const SizedBox(height: 20),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _controller,
                    builder: (context, value, _) {
                      final isEmpty = value.text.trim().isEmpty;
                      return CommonButton(
                        onPressed: isEmpty ? null : _submit,
                        disabled: isEmpty,
                        type: ButtonType.secondary,
                        text: context.l10n.sendSuggestion,
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
