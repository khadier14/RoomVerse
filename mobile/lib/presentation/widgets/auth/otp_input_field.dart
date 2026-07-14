import 'package:flutter/material.dart'
import 'package:roomverse_ai/core/theme/app_theme.dart'

class OtpInputField extends StatefulWidget {
  final TextEditingController controller
  final int length
  final void Function(String)? onCompleted
  final TextStyle? style
  final OtpFieldStyle? fieldStyle
  final bool autoFocus
  final bool obscureText

  const OtpInputField({
    super.key,
    required this.controller,
    this.length = 6,
    this.onCompleted,
    this.style,
    this.fieldStyle,
    this.autoFocus = true,
    this.obscureText = false,
  })

  @override
  State<OtpInputField> createState() => _OtpInputFieldState()
}

class _OtpInputFieldState extends State<OtpInputField> {
  late List<FocusNode> _focusNodes
  late List<TextEditingController> _controllers

  @override
  void initState() {
    super.initState()
    _focusNodes = List.generate(widget.length, (index) => FocusNode())
    _controllers = List.generate(widget.length, (index) => TextEditingController())
    
    widget.controller.addListener(_syncFromMainController)
    _syncFromMainController()
  }

  @override
  void dispose() {
    for (final node in _focusNodes) {
      node.dispose()
    }
    for (final controller in _controllers) {
      controller.dispose()
    }
    widget.controller.removeListener(_syncFromMainController)
    super.dispose()
  }

  void _syncFromMainController() {
    final text = widget.controller.text
    for (int i = 0; i < widget.length; i++) {
      final char = i < text.length ? text[i] : ''
      if (_controllers[i].text != char) {
        _controllers[i].text = char
      }
    }
  }

  void _onChanged(String value, int index) {
    if (value.length > 1) {
      _controllers[index].text = value.substring(0, 1)
    }
    
    final fullCode = _controllers.map((c) => c.text).join()
    widget.controller.text = fullCode
    
    if (value.isNotEmpty && index < widget.length - 1) {
      _focusNodes[index + 1].requestFocus()
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus()
    }
    
    if (fullCode.length == widget.length) {
      widget.onCompleted?.call(fullCode)
    }
  }

  void _onKeyEvent(KeyEvent event, int index) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.backspace && 
          _controllers[index].text.isEmpty && 
          index > 0) {
        _focusNodes[index - 1].requestFocus()
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context)
    final style = widget.fieldStyle ?? OtpFieldStyle()
    final textStyle = widget.style ?? theme.textTheme.headlineMedium?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: 8,
      color: theme.colorScheme.onSurface,
    )

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(widget.length, (index) {
        return Container(
          width: 52,
          height: 52,
          margin: const EdgeInsets.symmetric(horizontal: 6),
          child: KeyboardListener(
            focusNode: FocusNode(),
            onKeyEvent: (event) => _onKeyEvent(event, index),
            child: TextFormField(
              controller: _controllers[index],
              focusNode: _focusNodes[index],
              autofocus: index == 0 && widget.autoFocus,
              textAlign: TextAlign.center,
              style: textStyle,
              keyboardType: TextInputType.number,
              maxLength: 1,
              obscureText: widget.obscureText,
              obscuringCharacter: '●',
              enableInteractiveSelection: false,
              decoration: InputDecoration(
                counterText: '',
                filled: true,
                fillColor: style.filledColor,
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(style.borderRadius),
                  borderSide: BorderSide(
                    color: style.borderColor,
                    width: 1.5,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(style.borderRadius),
                  borderSide: BorderSide(
                    color: style.borderColor,
                    width: 1.5,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(style.borderRadius),
                  borderSide: BorderSide(
                    color: style.focusedBorderColor,
                    width: 2.5,
                  ),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(style.borderRadius),
                  borderSide: BorderSide(
                    color: style.errorBorderColor,
                    width: 2,
                  ),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(style.borderRadius),
                  borderSide: BorderSide(
                    color: style.errorBorderColor,
                    width: 2.5,
                  ),
                ),
              ),
              onChanged: (value) => _onChanged(value, index),
            ),
          ),
        )
      }),
    )
  }
}

class OtpFieldStyle {
  final Color borderColor
  final Color focusedBorderColor
  final Color errorBorderColor
  final Color filledColor
  final double borderRadius

  const OtpFieldStyle({
    this.borderColor = const Color(0xFFE2E8F0),
    this.focusedBorderColor = const Color(0xFF6366F1),
    this.errorBorderColor = const Color(0xFFEF4444),
    this.filledColor = const Color(0xFFF8FAFC),
    this.borderRadius = AppTheme.borderRadiusMedium,
  })
}