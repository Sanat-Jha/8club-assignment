import 'package:flutter/material.dart';
import '../models/experience.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ExperienceCard extends StatelessWidget {
	final Experience experience;
	final bool selected;
	final VoidCallback onTap;

	const ExperienceCard({
		Key? key,
		required this.experience,
		required this.selected,
		required this.onTap,
	}) : super(key: key);

	@override
	Widget build(BuildContext context) {
		return TweenAnimationBuilder<double>(
			duration: const Duration(milliseconds: 300),
			tween: Tween(begin: 0.0, end: selected ? 1.0 : 0.0),
			builder: (context, animation, child) {
				return GestureDetector(
					onTap: onTap,
					child: selected 
						? _buildExpandedCard(context)
						: _buildCompactCard(),
				);
			},
		);
	}

	Widget _buildCompactCard() {
		return AnimatedContainer(
			duration: const Duration(milliseconds: 300),
			decoration: BoxDecoration(
				border: Border.all(
					color: const Color(0xFF333333),
					width: 1,
				),
				borderRadius: BorderRadius.circular(16),
			),
			child: ClipRRect(
				borderRadius: BorderRadius.circular(14),
				child: Stack(
					children: [
						Positioned.fill(
							child: experience.imageUrl.isNotEmpty
								? CachedNetworkImage(
										imageUrl: experience.imageUrl,
										fit: BoxFit.cover,
										placeholder: (context, url) => Container(
											color: const Color(0xFF111111),
											child: const Center(
												child: CircularProgressIndicator(
													valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
													strokeWidth: 2,
												),
											),
										),
										errorWidget: (context, url, error) => Container(
											color: const Color(0xFF111111),
											child: const Center(
												child: Icon(Icons.broken_image, color: Colors.white54, size: 40),
											),
										),
									)
								: Container(
										color: const Color(0xFF111111),
										child: const Center(
											child: Icon(Icons.image_not_supported, color: Colors.white54, size: 40),
										),
									),
						),
						// Animated overlay for unselected state
						Positioned.fill(
							child: AnimatedOpacity(
								duration: const Duration(milliseconds: 300),
								opacity: 0.6,
								child: Container(
									decoration: BoxDecoration(
										color: Colors.black.withOpacity(0.5),
									),
								),
							),
						),
						// Name text at bottom with gradient overlay
						Positioned(
							left: 0,
							right: 0,
							bottom: 0,
							child: Container(
								decoration: BoxDecoration(
									gradient: LinearGradient(
										begin: Alignment.topCenter,
										end: Alignment.bottomCenter,
										colors: [
											Colors.transparent,
											Colors.black.withOpacity(0.8),
										],
									),
								),
								padding: const EdgeInsets.fromLTRB(12, 20, 12, 16),
								child: Text(
									experience.name,
									style: TextStyle(
										color: Colors.white,
										fontWeight: FontWeight.w600,
										fontSize: 14,
										letterSpacing: 0.3,
										shadows: [
											Shadow(
												color: Colors.black.withOpacity(0.8),
												offset: const Offset(0, 1),
												blurRadius: 3,
											),
										],
									),
									textAlign: TextAlign.center,
									maxLines: 2,
									overflow: TextOverflow.ellipsis,
								),
							),
						),
					],
				),
			),
		);
	}

	Widget _buildExpandedCard(BuildContext context) {
		return AnimatedContainer(
			duration: const Duration(milliseconds: 300),
			decoration: BoxDecoration(
				border: Border.all(
					color: Colors.white,
					width: 3,
				),
				borderRadius: BorderRadius.circular(16),
				boxShadow: [
					BoxShadow(
						color: Colors.white.withOpacity(0.2),
						blurRadius: 12,
						offset: const Offset(0, 4),
					),
				],
			),
			child: ClipRRect(
				borderRadius: BorderRadius.circular(13),
				child: Column(
					crossAxisAlignment: CrossAxisAlignment.start,
					children: [
						// Image section
						Expanded(
							flex: 3,
							child: Stack(
								children: [
									Positioned.fill(
										child: experience.imageUrl.isNotEmpty
											? CachedNetworkImage(
													imageUrl: experience.imageUrl,
													fit: BoxFit.cover,
													placeholder: (context, url) => Container(
														color: const Color(0xFF111111),
														child: const Center(
															child: CircularProgressIndicator(
																valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
																strokeWidth: 2,
															),
														),
													),
													errorWidget: (context, url, error) => Container(
														color: const Color(0xFF111111),
														child: const Center(
															child: Icon(Icons.broken_image, color: Colors.white54, size: 40),
														),
													),
												)
											: Container(
													color: const Color(0xFF111111),
													child: const Center(
														child: Icon(Icons.image_not_supported, color: Colors.white54, size: 40),
													),
												),
									),
									// Selection indicator
									Positioned(
										top: 8,
										right: 8,
										child: Container(
											width: 28,
											height: 28,
											decoration: const BoxDecoration(
												color: Colors.white,
												shape: BoxShape.circle,
											),
											child: const Icon(
												Icons.check_rounded,
												color: Colors.black,
												size: 18,
											),
										),
									),
									// Icon overlay if available
									if (experience.iconUrl.isNotEmpty)
										Positioned(
											top: 8,
											left: 8,
											child: Container(
												width: 32,
												height: 32,
												decoration: BoxDecoration(
													color: Colors.black.withOpacity(0.6),
													borderRadius: BorderRadius.circular(8),
												),
												child: CachedNetworkImage(
													imageUrl: experience.iconUrl,
													width: 24,
													height: 24,
													fit: BoxFit.contain,
													placeholder: (context, url) => const SizedBox(),
													errorWidget: (context, url, error) => const SizedBox(),
												),
											),
										),
								],
							),
						),
						// Details section
						Expanded(
							flex: 2,
							child: Container(
								width: double.infinity,
								padding: const EdgeInsets.all(12),
								decoration: const BoxDecoration(
									color: Color(0xFF1A1A1A),
								),
								child: Column(
									crossAxisAlignment: CrossAxisAlignment.start,
									mainAxisAlignment: MainAxisAlignment.spaceBetween,
									children: [
										Column(
											crossAxisAlignment: CrossAxisAlignment.start,
											children: [
												Text(
													experience.name,
													style: const TextStyle(
														color: Colors.white,
														fontWeight: FontWeight.w600,
														fontSize: 14,
														letterSpacing: 0.2,
													),
													maxLines: 1,
													overflow: TextOverflow.ellipsis,
												),
												if (experience.tagline.isNotEmpty)
													const SizedBox(height: 2),
												if (experience.tagline.isNotEmpty)
													Text(
														experience.tagline,
														style: const TextStyle(
															color: Color(0xFFBBBBBB),
															fontSize: 11,
															fontWeight: FontWeight.w400,
														),
														maxLines: 1,
														overflow: TextOverflow.ellipsis,
													),
											],
										),
										if (experience.description.isNotEmpty)
											Text(
												experience.description,
												style: const TextStyle(
													color: Color(0xFF999999),
													fontSize: 10,
													height: 1.2,
												),
												maxLines: 2,
												overflow: TextOverflow.ellipsis,
											),
									],
								),
							),
						),
					],
				),
			),
		);
	}
}
