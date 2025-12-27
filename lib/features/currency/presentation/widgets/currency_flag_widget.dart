import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../core/constants/api_constants.dart';

class CurrencyFlagWidget extends StatelessWidget {
  final String countryCode;
  final double size;

  const CurrencyFlagWidget({
    super.key,
    required this.countryCode,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    final flagUrl = '${ApiConstants.flagBaseUrl}/${countryCode.toLowerCase()}.png';
    
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: CachedNetworkImage(
        imageUrl: flagUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (context, url) => Container(
          width: size,
          height: size,
          color: Colors.grey[300],
          child: const Center(
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
        errorWidget: (context, url, error) => Container(
          width: size,
          height: size,
          color: Colors.grey[300],
          child: const Icon(Icons.flag, size: 20),
        ),
      ),
    );
  }
}


