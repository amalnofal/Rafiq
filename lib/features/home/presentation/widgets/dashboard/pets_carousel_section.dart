import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/features/pets/data/models/pet_model.dart';
import 'package:rafiq/features/home/presentation/widgets/dashboard/pet_carousel_card.dart';

class PetsCarouselSection extends StatefulWidget {
  final List<PetModel> pets;
  final Function(int) onPageChanged;

  const PetsCarouselSection({
    super.key,
    required this.pets,
    required this.onPageChanged,
  });

  @override
  State<PetsCarouselSection> createState() => _PetsCarouselSectionState();
}

class _PetsCarouselSectionState extends State<PetsCarouselSection> {
  late final PageController _controller;

  // Only the arrows listen to the page, so a swipe does not rebuild the cards.
  final ValueNotifier<int> _currentIndex = ValueNotifier<int>(0);

  // The last page reported to the parent.
  int _reportedIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: 1.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    _currentIndex.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentIndex.value < widget.pets.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _prevPage() {
    if (_currentIndex.value > 0) {
      _controller.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  // The parent rebuilds the whole dashboard when the pet changes, so it is
  // told only when the swipe has settled, not in the middle of the animation.
  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0 || notification is! ScrollEndNotification) {
      return false;
    }
    final page = _controller.page?.round();
    if (page != null && page != _reportedIndex) {
      _reportedIndex = page;
      widget.onPageChanged(page);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final textDirection = Directionality.of(context);

    return SizedBox(
      height: 220.h,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: PageView.builder(
              controller: _controller,
              itemCount: widget.pets.length,
              // Build the next page early, so it is ready when it slides in.
              allowImplicitScrolling: true,
              onPageChanged: (index) => _currentIndex.value = index,
              itemBuilder: (context, index) {
                return RepaintBoundary(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppDimensions.paddingS,
                    ),
                    child: PetCarouselCard(
                      pet: widget.pets[index],
                      currentIndex: index,
                      totalPets: widget.pets.length,
                    ),
                  ),
                );
              },
            ),
          ),

          if (widget.pets.length > 1)
            ValueListenableBuilder<int>(
              valueListenable: _currentIndex,
              builder: (context, index, _) => Stack(
                children: [
                  Positioned.directional(
                    textDirection: textDirection,
                    end: 8.w,
                    top: 90.h,
                    child: _ArrowButton(
                      icon: Icons.arrow_forward_ios_rounded,
                      onTap: _nextPage,
                      isEnabled: index < widget.pets.length - 1,
                    ),
                  ),
                  Positioned.directional(
                    textDirection: textDirection,
                    start: 8.w,
                    top: 90.h,
                    child: _ArrowButton(
                      icon: Icons.arrow_back_ios_rounded,
                      onTap: _prevPage,
                      isEnabled: index > 0,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ArrowButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isEnabled;

  const _ArrowButton({
    required this.icon,
    required this.onTap,
    required this.isEnabled,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: isEnabled ? 1.0 : 0.0, // Hide the arrow when there is no pet after it
      duration: const Duration(milliseconds: 200),
      child: Container(
        width: 36.w,
        height: 36.w,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: IconButton(
          padding: EdgeInsets.zero,
          icon: Icon(
            icon,
            size: 16.sp,
            color: Theme.of(context).colorScheme.onSurface,
            textDirection: Directionality.of(context),
          ),
          onPressed: isEnabled ? onTap : null,
        ),
      ),
    );
  }
}
