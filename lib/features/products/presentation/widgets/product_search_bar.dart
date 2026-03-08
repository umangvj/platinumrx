import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:platinumrx/core/theme/app_theme.dart';
import 'package:platinumrx/features/products/presentation/bloc/product_bloc.dart';

class ProductSearchBar extends StatefulWidget {
  const ProductSearchBar({super.key});

  @override
  State<ProductSearchBar> createState() => _ProductSearchBarState();
}

class _ProductSearchBarState extends State<ProductSearchBar> {
  final _controller = TextEditingController();
  Timer? _debounce;

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        context.read<ProductBloc>().add(ProductSearchChanged(value));
      }
    });
  }

  void _onClear() {
    _controller.clear();
    _debounce?.cancel();
    context.read<ProductBloc>().add(const ProductSearchChanged(''));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<ProductBloc, ProductState, String>(
      selector: (state) => state is ProductLoaded ? state.searchQuery : '',
      builder: (context, query) {
        return TextField(
          controller: _controller,
          onChanged: _onChanged,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: 'Search medicines, health products...',
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: AppColors.textHint,
              size: 20,
            ),
            suffixIcon: query.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded,
                        color: AppColors.textSecondary, size: 18),
                    onPressed: _onClear,
                    padding: EdgeInsets.zero,
                  )
                : null,
          ),
        );
      },
    );
  }
}
