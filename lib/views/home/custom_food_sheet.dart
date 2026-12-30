import 'package:flutter/material.dart';
import '../../models/food_item.dart';
import '../../theme/app_theme.dart';

class CustomFoodSheet extends StatefulWidget {
  final Future<void> Function(FoodItem food) onSave;

  const CustomFoodSheet({super.key, required this.onSave});

  @override
  State<CustomFoodSheet> createState() => _CustomFoodSheetState();
}

class _CustomFoodSheetState extends State<CustomFoodSheet> {
  final _nameCtrl = TextEditingController();
  final _calCtrl = TextEditingController();
  final _protCtrl = TextEditingController();
  final _fatCtrl = TextEditingController();
  final _carbCtrl = TextEditingController();

  FoodOrigin _origin = FoodOrigin.landPlant;
  FoodCategory _category = FoodCategory.protein;
  bool _allowed = true;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _calCtrl.dispose();
    _protCtrl.dispose();
    _fatCtrl.dispose();
    _carbCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _nameCtrl.text.trim();
    final cal = double.tryParse(_calCtrl.text.replaceAll(',', '.')) ?? -1;
    final prot = double.tryParse(_protCtrl.text.replaceAll(',', '.')) ?? 0;
    final fat = double.tryParse(_fatCtrl.text.replaceAll(',', '.')) ?? 0;
    final carb = double.tryParse(_carbCtrl.text.replaceAll(',', '.')) ?? 0;

    if (name.isEmpty || cal < 0) {
      setState(() {
        _error = 'Masukkan nama makanan dan jumlah kalori per 100g yang valid.';
      });
      return;
    }

    final food = FoodItem(
      id: 'custom_${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      origin: _origin,
      categories: [_category],
      isAllowedForDiet: _allowed,
      dietNote: _allowed
          ? 'Makanan buatan pengguna (diperbolehkan untuk diet).'
          : 'Ditandai pengguna sebagai makanan pantangan / dibatasi.',
      supportedMethods: CookingMethod.values,
      isCustom: true,
      per100g: NutritionInfo(
        calories: cal,
        proteinG: prot < 0 ? 0 : prot,
        fatG: fat < 0 ? 0 : fat,
        carbsG: carb < 0 ? 0 : carb,
        fiberG: 0,
        micros: const Micronutrients(),
      ),
    );

    await widget.onSave(food);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        22,
        16,
        22,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.borderHairline,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Tambah Makanan Sendiri',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            const Text(
              'Isi nilai gizi per 100 gram bahan makanan.',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Makanan (misal: Ikan Nila)',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<FoodCategory>(
                    initialValue: _category,
                    decoration: const InputDecoration(labelText: 'Kategori'),
                    items: FoodCategory.values
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(c.label, overflow: TextOverflow.ellipsis),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _category = v);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<FoodOrigin>(
                    initialValue: _origin,
                    decoration: const InputDecoration(labelText: 'Asal'),
                    items: FoodOrigin.values
                        .map(
                          (o) => DropdownMenuItem(
                            value: o,
                            child: Text(o.label, overflow: TextOverflow.ellipsis),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _origin = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _calCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Kalori (kkal)',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _protCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Protein (g)',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _fatCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Lemak (g)',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _carbCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Karbo (g)',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: AppTheme.primaryOrange,
              title: const Text(
                'Boleh dimakan saat diet',
                style: TextStyle(fontSize: 14),
              ),
              value: _allowed,
              onChanged: (v) => setState(() => _allowed = v),
            ),
            if (_error != null) ...[
              Text(
                _error!,
                style: const TextStyle(color: AppTheme.dangerRed, fontSize: 13),
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _submit,
              child: const Text('Simpan Makanan'),
            ),
          ],
        ),
      ),
    );
  }
}
