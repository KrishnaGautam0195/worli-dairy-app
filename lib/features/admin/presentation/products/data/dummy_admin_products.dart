import '../models/admin_product_model.dart';

/// Illustrative dummy products for the Admin Product Management static UI phase.
class DummyAdminProducts {
  const DummyAdminProducts._();

  static const List<AdminProductModel> initialProducts = [
    AdminProductModel(
      id: 'prod_cow_milk_500',
      name: 'Cow Milk',
      description:
          'Farm-fresh A2 pasteurized cow milk delivered chilled every morning.',
      category: 'Milk',
      unit: '500 ml',
      priceInr: 30,
      imagePreset: AdminProductImagePreset.milkBottle,
      isActive: true,
      lastUpdated: 'Today, 06:30 AM',
    ),
    AdminProductModel(
      id: 'prod_buffalo_milk_500',
      name: 'Buffalo Milk',
      description:
          'Rich and creamy pure buffalo milk ideal for tea, curd, and desserts.',
      category: 'Milk',
      unit: '500 ml',
      priceInr: 35,
      imagePreset: AdminProductImagePreset.buffaloMilk,
      isActive: true,
      lastUpdated: 'Today, 06:15 AM',
    ),
    AdminProductModel(
      id: 'prod_full_cream_1l',
      name: 'Full Cream Milk',
      description:
          'Full-cream standardized milk with rich malai layer and high nutrition.',
      category: 'Milk',
      unit: '1 L',
      priceInr: 68,
      imagePreset: AdminProductImagePreset.milkBottle,
      isActive: true,
      lastUpdated: 'Yesterday, 07:40 PM',
    ),
    AdminProductModel(
      id: 'prod_toned_milk_1l',
      name: 'Toned Milk',
      description:
          'Low-fat everyday toned milk suited for light daily family consumption.',
      category: 'Milk',
      unit: '1 L',
      priceInr: 56,
      imagePreset: AdminProductImagePreset.buffaloMilk,
      isActive: false,
      lastUpdated: 'Yesterday, 03:20 PM',
    ),
    AdminProductModel(
      id: 'prod_fresh_curd_500',
      name: 'Fresh Curd',
      description:
          'Thick, homestyle cultured curd set in hygienic temperature-controlled cups.',
      category: 'Curd & Yogurt',
      unit: '500 g',
      priceInr: 40,
      imagePreset: AdminProductImagePreset.curdBowl,
      isActive: true,
      lastUpdated: '2 days ago',
    ),
    AdminProductModel(
      id: 'prod_paneer_200',
      name: 'Paneer',
      description:
          'Soft, fresh malai paneer blocks made daily without preservatives.',
      category: 'Paneer',
      unit: '200 g',
      priceInr: 85,
      imagePreset: AdminProductImagePreset.paneerBlock,
      isActive: true,
      lastUpdated: '2 days ago',
    ),
    AdminProductModel(
      id: 'prod_buttermilk_500',
      name: 'Buttermilk',
      description:
          'Lightly spiced traditional chaas prepared from churned fresh curd.',
      category: 'Buttermilk',
      unit: '500 ml',
      priceInr: 25,
      imagePreset: AdminProductImagePreset.buttermilkGlass,
      isActive: false,
      lastUpdated: '3 days ago',
    ),
    AdminProductModel(
      id: 'prod_ghee_500',
      name: 'Ghee',
      description:
          'Slow-simmered bilona aromatic pure ghee crafted in small batches.',
      category: 'Ghee',
      unit: '500 ml',
      priceInr: 320,
      imagePreset: AdminProductImagePreset.gheeJar,
      isActive: true,
      lastUpdated: '4 days ago',
    ),
  ];
}
