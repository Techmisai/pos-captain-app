import '../data/dto/menu_item_dto.dart';
import '../features/settings/settings_state.dart';

class MenuPriceResolver {

  static int resolve(
    MenuItemDTO item, {
    required bool isParcel,
    required bool isPremiumTable,
  }) {

    /// PARCEL PRICE FIRST
    if (isParcel && AppSettings.parcelPriceInclusive) {
      final parcel = item.parcelPrice;
      if (parcel != null && parcel > 0) {
        return parcel;
      }
    }

    /// PREMIUM TABLE PRICE
    if (isPremiumTable && AppSettings.premiumPriceInclusive) {
      final premium = item.premiumPrice;
      if (premium != null && premium > 0) {
        return premium;
      }
    }

    /// DEFAULT MENU PRICE
    return item.price;
  }
}