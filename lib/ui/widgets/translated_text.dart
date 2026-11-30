import 'package:flutter/material.dart';

import '../../content_translation.dart';

class TranslatedText extends StatelessWidget {
  const TranslatedText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.textAlign,
    this.builder,
    this.placeholder = const SizedBox.shrink(),
  });
  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextAlign? textAlign;
  final Widget Function(String translation)? builder;
  final Widget placeholder;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: contentTranslation.active,
    builder: (context, active, _) => active
        ? _Translation(
            text: text,
            builder:
                builder ??
                (translation) => Text(
                  translation,
                  style: style,
                  maxLines: maxLines,
                  overflow: maxLines == null ? null : TextOverflow.ellipsis,
                  textAlign: textAlign,
                ),
            placeholder: placeholder,
          )
        : placeholder,
  );
}

class _Translation extends StatefulWidget {
  const _Translation({
    required this.text,
    required this.builder,
    required this.placeholder,
  });
  final String text;
  final Widget Function(String translation) builder;
  final Widget placeholder;

  @override
  State<_Translation> createState() => _TranslationState();
}

class _TranslationState extends State<_Translation> {
  String? _result;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(_Translation old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) _load();
  }

  void _load() {
    final text = widget.text;
    _result = contentTranslation.cached(text);
    if (_result != null) return;
    contentTranslation.translate(text).then((result) {
      if (mounted && widget.text == text && result != null) {
        setState(() => _result = result);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return result == null ? widget.placeholder : widget.builder(result);
  }
}
