import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_web_view/app_web_view_screen.dart';
import '../models/slider_model.dart';

class SliderDetailSheet extends StatefulWidget {
  final SlideModel slide;

  const SliderDetailSheet({super.key, required this.slide});

  @override
  State<SliderDetailSheet> createState() => _SliderDetailSheetState();
}

class _SliderDetailSheetState extends State<SliderDetailSheet> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9, // Máximo 90% de la pantalla
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle de la modal (Fijo arriba)
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            
            // Contenido con Scroll
            Flexible(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    if (_isLoading) _buildSkeleton() else _buildContent(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeleton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Imagen Skeleton (Proporción aproximada)
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1200.ms),
          const SizedBox(height: 24),
          // Título Skeleton
          Container(
            height: 28,
            width: 200,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(6),
            ),
          ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1200.ms),
          const SizedBox(height: 16),
          // Descripción Skeleton
          ...List.generate(4, (index) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              height: 14,
              width: index == 3 ? 150 : double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          )).animate(interval: 100.ms, onPlay: (c) => c.repeat()).shimmer(duration: 1200.ms),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final description = widget.slide.description.isNotEmpty
        ? widget.slide.description
        : widget.slide.summary;
    final hasHtmlContent = _containsHtml(description);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Imagen con altura controlada para dejar espacio al texto
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.network(
              widget.slide.imageUrl,
              width: double.infinity,
              height: 280, // Altura fija para equilibrio visual
              fit: BoxFit.cover, // Llena el espacio de forma estética
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  height: 280,
                  color: Colors.grey[100],
                  child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                );
              },
              errorBuilder: (context, error, stack) => const SizedBox(
                height: 280,
                child: Center(child: Text('No image available')),
              ),
            ),
          ),
        ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.98, 0.98)),

        const SizedBox(height: 20),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Título
              Text(
                widget.slide.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF162F48),
                  letterSpacing: -0.5,
                  height: 1.1,
                ),
              ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.1, end: 0),

              const SizedBox(height: 10),

              // Descripción (Si la descripción está vacía, usamos el summary como fallback)
              hasHtmlContent
                  ? Html(
                      data: description,
                      onLinkTap: (url, attributes, element) {
                        if (url != null) _openLink(url);
                      },
                      style: {
                        'html': Style(
                          margin: Margins.zero,
                          padding: HtmlPaddings.zero,
                        ),
                        'body': Style(
                          margin: Margins.zero,
                          padding: HtmlPaddings.zero,
                          fontSize: FontSize(16),
                          color: const Color(0xFF677B92),
                          lineHeight: const LineHeight(1.5),
                        ),
                        'p': Style(
                          margin: Margins.only(bottom: 12),
                          padding: HtmlPaddings.zero,
                          fontSize: FontSize(16),
                          color: const Color(0xFF677B92),
                          lineHeight: const LineHeight(1.5),
                        ),
                        'strong': Style(fontWeight: FontWeight.w700),
                        'a': Style(color: const Color(0xFF2E7DFF)),
                      },
                    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.05, end: 0)
                  : Text(
                      description,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF677B92),
                        height: 1.5,
                        fontWeight: FontWeight.w400,
                      ),
                    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.05, end: 0),
              if (widget.slide.url.trim().isNotEmpty) ...[
                const SizedBox(height: 20),
                AppButton(
                  label: 'Learn more',
                  onPressed: () => _openLink(widget.slide.url),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  bool _containsHtml(String value) {
    return value.contains('<') && value.contains('>');
  }

  Future<void> _openLink(String value) async {
    final base = Uri.tryParse(dotenv.env['API_ROUTE'] ?? '');
    final link = Uri.tryParse(value);
    final uri = link == null ? null : base?.resolveUri(link);
    if (uri == null || !uri.hasAuthority ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      showNativeSnackBar('This link is not available.', Colors.redAccent);
      return;
    }
    try {
      if (widget.slide.target == '_blank') {
        if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
          throw Exception('Unable to open news link');
        }
      } else {
        await AppWebViewScreen.navigateTo(
          context,
          url: uri.toString(),
          title: widget.slide.title,
        );
      }
    } on Exception catch (error) {
      debugPrint('Unable to open news link: $error');
      showNativeSnackBar('Unable to open this link.', Colors.redAccent);
    }
  }
}
