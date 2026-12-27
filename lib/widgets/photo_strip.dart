import 'package:flutter/material.dart';

class PhotoStrip extends StatelessWidget {
  final String? selectedPhoto;
  final ValueChanged<String> onPhotoSelected;

  const PhotoStrip({
    super.key,
    required this.selectedPhoto,
    required this.onPhotoSelected,
  });

  static const List<String> photos = [
    "assets/photos/dish1.jpg",
    "assets/photos/dish2.jpg",
    "assets/photos/dish3.jpg",
    "assets/photos/dish_big.jpg",
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 110,

      child: ListView.separated(
        scrollDirection: Axis.horizontal,

        itemCount: photos.length,

        separatorBuilder: (context, index) {
          return const SizedBox(width: 12);
        },

        itemBuilder: (context, index) {
          final photo = photos[index];
          final isSelected = selectedPhoto == photo;

          return GestureDetector(
            onTap: () {
              onPhotoSelected(photo);
            },

            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),

              width: 105,
              padding: const EdgeInsets.all(4),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),

                border: Border.all(
                  color: isSelected
                      ? const Color(0xFFD94005)
                      : Colors.grey.shade300,

                  width: isSelected ? 3 : 1,
                ),
              ),

              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(13),

                      child: Image.asset(
                        photo,
                        fit: BoxFit.cover,

                        errorBuilder: (context, error, stackTrace) {
                          return const Center(
                            child: Icon(
                              Icons.broken_image_outlined,
                              color: Colors.grey,
                              size: 35,
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // Selected image indicator
                  if (isSelected)
                    Positioned(
                      top: 5,
                      right: 5,

                      child: Container(
                        padding: const EdgeInsets.all(3),

                        decoration: const BoxDecoration(
                          color: Color(0xFFD94005),
                          shape: BoxShape.circle,
                        ),

                        child: const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 17,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
