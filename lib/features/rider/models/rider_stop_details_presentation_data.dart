import 'rider_route_presentation_item.dart';

/// View mode for inspecting normal vs missing-information placeholders locally.
enum RiderStopDetailsViewMode {
  complete('Sample Details'),
  missingInfo('Missing Info Preview');

  const RiderStopDetailsViewMode(this.label);

  final String label;
}

/// Ordered product line item displayed inside Stop Details.
class RiderStopOrderProductItem {
  const RiderStopOrderProductItem({
    required this.productName,
    required this.variant,
    required this.requiredQuantity,
    required this.totalUnitsLabel,
  });

  final String productName;
  final String variant;
  final int requiredQuantity;
  final String totalUnitsLabel;
}

/// Rich static presentation data for Rider Module 5 (Stop Details).
class RiderStopDetailsPresentationData {
  const RiderStopDetailsPresentationData({
    required this.stopNumber,
    required this.status,
    required this.customerName,
    required this.phonePlaceholder,
    required this.deliveryAddress,
    this.latitude,
    this.longitude,
    required this.deliveryInstruction,
    required this.products,
    required this.scheduledDate,
    required this.deliveryTimeWindow,
    required this.totalProductQuantity,
    required this.additionalNotes,
  });

  final int stopNumber;
  final RiderStopStatus status;
  final String customerName;
  final String phonePlaceholder;
  final String deliveryAddress;
  final double? latitude;
  final double? longitude;
  final String? deliveryInstruction;
  final List<RiderStopOrderProductItem> products;
  final String scheduledDate;
  final String deliveryTimeWindow;
  final String totalProductQuantity;
  final String? additionalNotes;

  /// Maps a Today's Route stop into rich static Stop Details dummy data.
  factory RiderStopDetailsPresentationData.fromRouteStop(
    RiderStopPresentationItem stop,
  ) {
    switch (stop.stopNumber) {
      case 2:
        return RiderStopDetailsPresentationData(
          stopNumber: stop.stopNumber,
          status: stop.status,
          customerName: stop.customerNamePlaceholder,
          phonePlaceholder: '+91 98192 33018 (Placeholder)',
          deliveryAddress: stop.addressPlaceholder,
          latitude: stop.latitude ?? 26.9154,
          longitude: stop.longitude ?? 75.8117,
          deliveryInstruction: stop.deliveryInstruction,
          products: const [
            RiderStopOrderProductItem(
              productName: 'Buffalo Milk',
              variant: '1 litre bottle',
              requiredQuantity: 1,
              totalUnitsLabel: '1 bottle',
            ),
            RiderStopOrderProductItem(
              productName: 'Buttermilk',
              variant: '250 ml pack',
              requiredQuantity: 2,
              totalUnitsLabel: '2 packs',
            ),
          ],
          scheduledDate: '08 Dec 2026',
          deliveryTimeWindow: '05:30 AM – 07:00 AM',
          totalProductQuantity: '3 units',
          additionalNotes: 'Security guard informed for early-morning entry.',
        );
      case 3:
        return RiderStopDetailsPresentationData(
          stopNumber: stop.stopNumber,
          status: stop.status,
          customerName: stop.customerNamePlaceholder,
          phonePlaceholder: '+91 97694 55109 (Placeholder)',
          deliveryAddress: stop.addressPlaceholder,
          latitude: stop.latitude ?? 18.5236,
          longitude: stop.longitude ?? 73.8412,
          deliveryInstruction: stop.deliveryInstruction,
          products: const [
            RiderStopOrderProductItem(
              productName: 'Toned Milk',
              variant: '500 ml pack',
              requiredQuantity: 2,
              totalUnitsLabel: '2 packs',
            ),
            RiderStopOrderProductItem(
              productName: 'Curd',
              variant: '400 g cup',
              requiredQuantity: 2,
              totalUnitsLabel: '2 cups',
            ),
          ],
          scheduledDate: '08 Dec 2026',
          deliveryTimeWindow: '05:30 AM – 07:00 AM',
          totalProductQuantity: '4 units',
          additionalNotes: 'Collect empty glass bottles if placed outside.',
        );
      case 4:
        return RiderStopDetailsPresentationData(
          stopNumber: stop.stopNumber,
          status: stop.status,
          customerName: stop.customerNamePlaceholder,
          phonePlaceholder: '+91 98250 11842 (Placeholder)',
          deliveryAddress: stop.addressPlaceholder,
          latitude: stop.latitude ?? 23.0285,
          longitude: stop.longitude ?? 72.5594,
          deliveryInstruction: stop.deliveryInstruction,
          products: const [
            RiderStopOrderProductItem(
              productName: 'Cow Milk',
              variant: '1 litre bottle',
              requiredQuantity: 2,
              totalUnitsLabel: '2 bottles',
            ),
          ],
          scheduledDate: '08 Dec 2026',
          deliveryTimeWindow: '05:30 AM – 07:00 AM',
          totalProductQuantity: '2 units',
          additionalNotes:
              'Deliver at society security counter if gate closed.',
        );
      case 1:
      default:
        return RiderStopDetailsPresentationData(
          stopNumber: stop.stopNumber,
          status: stop.status,
          customerName: stop.customerNamePlaceholder,
          phonePlaceholder: '+91 98201 44120 (Placeholder)',
          deliveryAddress: stop.addressPlaceholder,
          latitude: stop.latitude ?? 19.0169,
          longitude: stop.longitude ?? 72.8156,
          deliveryInstruction: stop.deliveryInstruction,
          products: const [
            RiderStopOrderProductItem(
              productName: 'Cow Milk',
              variant: '500 ml bottle',
              requiredQuantity: 2,
              totalUnitsLabel: '2 bottles',
            ),
            RiderStopOrderProductItem(
              productName: 'Curd',
              variant: '500 g tub',
              requiredQuantity: 1,
              totalUnitsLabel: '1 tub',
            ),
            RiderStopOrderProductItem(
              productName: 'Buttermilk',
              variant: '250 ml pack',
              requiredQuantity: 2,
              totalUnitsLabel: '2 packs',
            ),
          ],
          scheduledDate: '08 Dec 2026',
          deliveryTimeWindow: '05:30 AM – 07:00 AM',
          totalProductQuantity: '5 units',
          additionalNotes: 'Call before delivery if the main gate is closed.',
        );
    }
  }

  RiderStopDetailsPresentationData copyWithStatus(RiderStopStatus nextStatus) {
    return RiderStopDetailsPresentationData(
      stopNumber: stopNumber,
      status: nextStatus,
      customerName: customerName,
      phonePlaceholder: phonePlaceholder,
      deliveryAddress: deliveryAddress,
      latitude: latitude,
      longitude: longitude,
      deliveryInstruction: deliveryInstruction,
      products: products,
      scheduledDate: scheduledDate,
      deliveryTimeWindow: deliveryTimeWindow,
      totalProductQuantity: totalProductQuantity,
      additionalNotes: additionalNotes,
    );
  }

  /// Presentation preview showing sensible fallbacks when fields are absent.
  RiderStopDetailsPresentationData asMissingPlaceholder() {
    return RiderStopDetailsPresentationData(
      stopNumber: stopNumber,
      status: status,
      customerName: 'Customer name unavailable',
      phonePlaceholder: 'Phone number not available',
      deliveryAddress: 'Delivery address placeholder not available',
      latitude: null,
      longitude: null,
      deliveryInstruction: null,
      products: products,
      scheduledDate: scheduledDate,
      deliveryTimeWindow: deliveryTimeWindow,
      totalProductQuantity: totalProductQuantity,
      additionalNotes: null,
    );
  }
}
