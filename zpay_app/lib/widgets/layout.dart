import 'package:flutter/material.dart';

class ZPayScaffold extends StatelessWidget {
  const ZPayScaffold({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(padding: const EdgeInsets.fromLTRB(22, 20, 22, 22), child: child),
      ),
    );
  }
}

class ZPayScrollPage extends StatelessWidget {
  const ZPayScrollPage({
    super.key,
    this.title,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(18, 16, 18, 22),
    this.actions,
    this.onRefresh,
  });

  final String? title;
  final Widget child;
  final EdgeInsets padding;
  final List<Widget>? actions;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final body = SingleChildScrollView(
      padding: padding,
      physics: const AlwaysScrollableScrollPhysics(),
      child: child,
    );

    return Scaffold(
      appBar: title == null ? null : AppBar(title: Text(title!), actions: actions),
      body: SafeArea(
        child: onRefresh == null ? body : RefreshIndicator(onRefresh: onRefresh!, child: body),
      ),
    );
  }
}

class FormPage extends StatelessWidget {
  const FormPage({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.leadingIcon,
    this.formKey,
  });

  final String title;
  final String? subtitle;
  final IconData? leadingIcon;
  final List<Widget> children;
  final GlobalKey<FormState>? formKey;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (leadingIcon != null) ...[
          Center(
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(leadingIcon, color: Theme.of(context).colorScheme.primary, size: 34),
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (subtitle != null) ...[
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF64748B), height: 1.45, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 22),
        ],
        ...children,
      ],
    );

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
          child: formKey == null ? content : Form(key: formKey, child: content),
        ),
      ),
    );
  }
}
