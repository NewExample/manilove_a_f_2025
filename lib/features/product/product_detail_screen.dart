// lib/features/product/product_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../home/home_repository.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final _pageCtrl = PageController();
  int _page = 0;

  late bool isFavorite;
  late int qty;             // для букетов
  late int rosesCount;      // для роз
  final List<int> _roseOptions = const [1, 3, 5, 9, 11, 15, 17, 19];

  bool get _isRose {
    final c = widget.product.category.toLowerCase();
    return c.contains('роза') || c.contains('розы');
  }

  @override
  void initState() {
    super.initState();
    isFavorite = widget.product.isFavorite;
    qty = 1;
    rosesCount = 1;
  }

  double get _currentPrice {
    if (_isRose) return widget.product.price * rosesCount;
    return widget.product.price * qty;
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final images = p.images.isEmpty ? <String>[] : p.images;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3EF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F3EF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF134D60)),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text('Подробнее',
            style: TextStyle(color: Color(0xFF134D60), fontSize: 18)),
        actions: [
          IconButton(
            onPressed: () {},
            icon: SvgPicture.asset(
              'assets/icons/basket.svg',
              width: 22,
              height: 22,
              colorFilter:
                  const ColorFilter.mode(Color(0xFF134D60), BlendMode.srcIn),
            ),
          )
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 260,
            width: double.infinity,
            child: Stack(
              children: [
                PageView.builder(
                  controller: _pageCtrl,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemCount: images.isEmpty ? 1 : images.length,
                  itemBuilder: (_, i) {
                    final src = images.isEmpty ? '' : images[i];
                    return src.isNotEmpty
                        ? Image.asset(src, fit: BoxFit.cover, width: double.infinity)
                        : Container(
                            color: const Color(0xFFE5E7EB),
                            child: const Center(
                              child:
                                  Icon(Icons.image_not_supported, color: Colors.grey),
                            ),
                          );
                  },
                ),
                Positioned(
                  bottom: 10,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      (images.isEmpty ? 1 : images.length),
                      (i) => Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: i == _page
                              ? const Color(0xFF134D60)
                              : const Color(0xFF134D60).withValues(alpha: .3),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.title,
                    style: const TextStyle(
                        fontSize: 20,
                        color: Color(0xFF134D60),
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    p.category,
                    style: const TextStyle(
                        fontSize: 14, color: Color(0xFF9BB6C6)),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Состав',
                    style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF134D60),
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    p.description.isNotEmpty ? p.description : p.category,
                    style: const TextStyle(
                        fontSize: 14, color: Color(0xFF568196)),
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1, color: Color(0x1A134D60)),
                  const SizedBox(height: 16),

                  // Размер
                  const Text(
                    'Размер',
                    style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF134D60),
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  _isRose ? _RoseSizeHint() : _BouquetSizeHint(size: p.size),

                  const SizedBox(height: 16),

                  // Количество
                  const Text(
                    'Количество',
                    style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF134D60),
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  _isRose ? _RoseChips(
                    options: _roseOptions,
                    selected: rosesCount,
                    onChanged: (v) => setState(() => rosesCount = v),
                  )
                  : _QtyStepper(
                    qty: qty,
                    onDec: () => setState(() => qty = qty > 1 ? qty - 1 : 1),
                    onInc: () => setState(() => qty += 1),
                  ),

                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),

          // Нижняя панель
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              decoration: const BoxDecoration(color: Colors.white),
              child: Row(
                children: [
                  Text(
                    '${_currentPrice.toInt()}₽',
                    style: const TextStyle(
                      fontSize: 18,
                      color: Color(0xFF134D60),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () => setState(() => isFavorite = !isFavorite),
                    child: SvgPicture.asset(
                      isFavorite
                          ? 'assets/icons/favorite.svg'
                          : 'assets/icons/unfavorite.svg',
                      width: 22,
                      height: 22,
                      colorFilter: const ColorFilter.mode(
                          Color(0xFFFF8920), BlendMode.srcIn),
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () {
                        // TODO: добавить в корзину с количеством/розами
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Товар добавлен в корзину')),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF8920),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                      ),
                      child: const Text(
                        'В корзину',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BouquetSizeHint extends StatelessWidget {
  final Map<String, dynamic> size;
  const _BouquetSizeHint({required this.size});

  @override
  Widget build(BuildContext context) {
    final h = (size['height'] as num?)?.toDouble();
    final w = (size['width'] as num?)?.toDouble();
    return Row(
      children: [
        SvgPicture.asset(
          'assets/icons/bouquet_size.svg',
          width: 40,
          height: 40,
          colorFilter: const ColorFilter.mode(Color(0xFF568196), BlendMode.srcIn),
        ),
        const SizedBox(width: 12),
        if (h != null)
          Text('${h.toStringAsFixed(h.truncateToDouble()==h ? 0 : 1)} см',
              style: const TextStyle(color: Color(0xFF134D60))),
        if (w != null) ...[
          const SizedBox(width: 14),
          Text('${w.toStringAsFixed(w.truncateToDouble()==w ? 0 : 1)} см',
              style: const TextStyle(color: Color(0xFF134D60))),
        ],
      ],
    );
  }
}

class _RoseSizeHint extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SvgPicture.asset(
          'assets/icons/rose_size.svg',
          width: 28,
          height: 28,
          colorFilter: const ColorFilter.mode(Color(0xFF568196), BlendMode.srcIn),
        ),
        const SizedBox(width: 8),
        const Text('60 см', style: TextStyle(color: Color(0xFF134D60))),
      ],
    );
  }
}

class _QtyStepper extends StatelessWidget {
  final int qty;
  final VoidCallback onDec;
  final VoidCallback onInc;
  const _QtyStepper({required this.qty, required this.onDec, required this.onInc});

  @override
  Widget build(BuildContext context) {
    Widget box(Widget child) => Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFFE6EDF1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(child: child),
    );

    return Row(
      children: [
        GestureDetector(onTap: onDec, child: box(const Icon(Icons.remove, color: Color(0xFF134D60)))),
        const SizedBox(width: 12),
        Text('$qty', style: const TextStyle(fontSize: 18, color: Color(0xFF134D60))),
        const SizedBox(width: 12),
        GestureDetector(onTap: onInc, child: box(const Icon(Icons.add, color: Color(0xFF134D60)))),
      ],
    );
  }
}

class _RoseChips extends StatelessWidget {
  final List<int> options;
  final int selected;
  final ValueChanged<int> onChanged;
  const _RoseChips({required this.options, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: options.map((v) {
        final sel = v == selected;
        return GestureDetector(
          onTap: () => onChanged(v),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: sel ? const Color(0xFFFF8920) : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFFF8920), width: 2),
            ),
            child: Text(
              '$v',
              style: TextStyle(
                color: sel ? Colors.white : const Color(0xFFFF8920),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}