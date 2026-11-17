import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/widgets/app_error_banner.dart';
import '../providers/sliders_provider.dart';
import 'slider_card.dart';
import 'slider_skeleton.dart';

class SliderCarousel extends StatefulWidget {
  final String? systemName;

  const SliderCarousel({super.key, this.systemName});

  @override
  State<SliderCarousel> createState() => _SliderCarouselState();
}

class _SliderCarouselState extends State<SliderCarousel> {
  @override
  void initState() {
    super.initState();
    if (widget.systemName != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<SlidersProvider>().loadSlider(widget.systemName!);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SlidersProvider>(
      builder: (context, provider, child) {
        final slides = provider.slider?.slides ?? [];
        final bool showLoading = provider.isLoading && slides.isEmpty;

        if (provider.error != null) {
          return AppErrorBanner(
            message: provider.error!,
            onRetry: () => provider.loadSlider(
              widget.systemName ?? provider.slider?.systemName ?? '',
              refresh: true,
            ),
          );
        }

        if (showLoading) {
          return SizedBox(
            height: 265,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: 3,
              itemBuilder: (context, index) => const SliderSkeleton(
                width: 260,
                isCarouselItem: true,
              ),
            ),
          );
        }

        if (slides.isEmpty) {
          if (provider.isLoading) return const SizedBox.shrink();
          
          return Container(
            height: 100,
            alignment: Alignment.center,
            child: const Text('No slides available', style: TextStyle(color: Colors.grey)),
          );
        }

        return Stack(
          children: [
            SizedBox(
              height: 265,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                physics: const BouncingScrollPhysics(),
                itemCount: slides.length,
                itemBuilder: (context, index) {
                  return SliderCard(
                    slide: slides[index],
                    width: 260,
                    isCarouselItem: true,
                  );
                },
              ),
            ),
            if (provider.isLoading)
              const Positioned(
                top: 0,
                right: 0,
                child: Padding(
                  padding: EdgeInsets.all(8.0),
                  child: SizedBox(
                    width: 15,
                    height: 15,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
